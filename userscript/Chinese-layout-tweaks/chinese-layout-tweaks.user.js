// ==UserScript==
// @name         Chinese layout tweaks
// @name:zh-CN   中文排版调整
// @name:zh-TW   中文排版調整
// @namespace    https://github.com/swifterslb/chinese-layout-tweaks
// @version      1.11
// @description  Justify, indent, space paragraphs and convert quotes in Chinese body text on any site
// @description:zh-CN  在任意网站上对中文正文进行对齐、缩进、段间距调整和引号转换
// @description:zh-TW  在任意網站上對中文正文進行對齊、縮排、段落間距調整和引號轉換
// @author       Bin Liu
// @license      MIT
// @homepageURL  https://github.com/swifterslb/chinese-layout-tweaks
// @supportURL   https://github.com/swifterslb/chinese-layout-tweaks/issues
// @match        *://*/*
// @noframes
// @grant        GM_getValue
// @grant        GM_setValue
// @grant        GM_registerMenuCommand
// @run-at       document-idle
// @downloadURL https://update.greasyfork.org/scripts/612606/Chinese%20layout%20tweaks.user.js
// @updateURL https://update.greasyfork.org/scripts/612606/Chinese%20layout%20tweaks.meta.js
// ==/UserScript==

(function () {
  'use strict';

  /* ---------- i18n: zh-Hans / zh-Hant / en ---------- */

  const I18N = {
    'zh-Hans': {
      lang: '界面语言',
      justify: '对齐方式',
      indent: '首行缩进',
      spacing: '段间距',
      quotes: '引号',
      keep: '保持原样',
      justifyOn: '两端对齐',
      left: '左对齐',
      none: '无',
      c1: '一格',
      c2: '两格',
      noSpace: '无间距',
      s1: '1 em',
      corner: '直角引号（「...」『...』）',
      curly: '弯引号（“...”‘...’）'
    },
    'zh-Hant': {
      lang: '介面語言',
      justify: '對齊方式',
      indent: '首行縮排',
      spacing: '段落間距',
      quotes: '引號',
      keep: '保持原樣',
      justifyOn: '兩端對齊',
      left: '左對齊',
      none: '無',
      c1: '一格',
      c2: '兩格',
      noSpace: '無間距',
      s1: '1 em',
      corner: '直角引號（「...」『...』）',
      curly: '彎引號（“...”‘...’）'
    },
    en: {
      lang: 'Language',
      justify: 'Justify',
      indent: 'Paragraph indent',
      spacing: 'Paragraph spacing',
      quotes: 'Quotes',
      keep: 'Leave as is',
      justifyOn: 'Justify',
      left: 'Left-aligned',
      none: 'None',
      c1: '1 char',
      c2: '2 chars',
      noSpace: 'No spacing',
      s1: '1 em',
      corner: 'Corner brackets (「...」『...』)',
      curly: 'Curly quotes (“...”‘...’)'
    }
  };

  /* ---------- Settings ---------- */

  const DEFAULTS = {
    lang: 'zh-Hans',
    justify: 'keep',
    indent: 'keep',
    spacing: 'keep',
    quotes: 'keep'
  };
  const KEYS = {
    lang: 'langMode2',
    justify: 'justifyMode2',
    indent: 'indentMode2',
    spacing: 'spacingMode2',
    quotes: 'quoteMode2'
  };

  const settings = {};
  let T = I18N[DEFAULTS.lang];

  function getOptions() {
    return {
      lang: [
        ['zh-Hans', '简体中文'],
        ['zh-Hant', '繁體中文'],
        ['en', 'English']
      ],
      justify: [
        ['keep', T.keep],
        ['justify', T.justifyOn],
        ['left', T.left]
      ],
      indent: [
        ['keep', T.keep],
        ['none', T.none],
        ['1', T.c1],
        ['2', T.c2]
      ],
      spacing: [
        ['keep', T.keep],
        ['none', T.noSpace],
        ['1', T.s1]
      ],
      quotes: [
        ['keep', T.keep],
        ['corner', T.corner],
        ['curly', T.curly]
      ]
    };
  }

  function updateLang() {
    T = I18N[settings.lang] || I18N[DEFAULTS.lang];
  }

  for (const name of Object.keys(DEFAULTS)) {
    const saved = GM_getValue(KEYS[name], DEFAULTS[name]);
    settings[name] = getOptions()[name].some((o) => o[0] === saved)
      ? saved
      : DEFAULTS[name];
  }
  updateLang();

  const MARK = 'clt-p';
  const EXCLUDE =
    'nav, header, footer, aside, form, button, pre, code, textarea, ' +
    'figure, figcaption, [role="navigation"], [contenteditable="true"]';
  const HEADING_EXCLUDE =
    'nav, footer, aside, form, button, pre, code, textarea, ' +
    '[role="navigation"], [contenteditable="true"]';
  const BLOCK_CHILD =
    'p, div, section, article, ul, ol, table, blockquote, h1, h2, h3, h4, h5, h6, figure';

  const HAN = /[\u4e00-\u9fff]/g;
  const originals = new WeakMap();
  const marked = new Set();
  const headings = new Set();
  let observer = null;
  let timer = null;
  let working = false;
  let menuRegistered = false;

  /* ---------- Paragraph detection ---------- */

  function hanCount(s) {
    const m = s.match(HAN);
    return m ? m.length : 0;
  }

  function isLeafBlock(el) {
    return el.tagName === 'P' || !el.querySelector(BLOCK_CHILD);
  }

  function isCentered(el) {
    return getComputedStyle(el).textAlign === 'center';
  }

  function qualifies(el, strict) {
    if (el.closest(EXCLUDE) || !isLeafBlock(el)) return false;
    const text = el.textContent.trim();
    if (!text || text.length > 5000) return false;
    const han = hanCount(text);
    if (strict) {
      const min = el.tagName === 'P' || el.tagName === 'BLOCKQUOTE' ? 15 : 40;
      if (han < min || han / text.length < 0.5) return false;
    } else if (han < 1) {
      return false;
    }
    return !isCentered(el);
  }

  function scan() {
    const candidates = document.body.querySelectorAll('p, div, section, blockquote');
    const parents = new Set();

    for (const el of candidates) {
      if (el.classList.contains(MARK)) continue;
      if (qualifies(el, true)) {
        el.classList.add(MARK);
        marked.add(el);
        if (el.parentElement) parents.add(el.parentElement);
      }
    }

    for (const parent of parents) {
      for (const child of parent.children) {
        if (
          (child.tagName === 'P' || child.tagName === 'DIV') &&
          !child.classList.contains(MARK) &&
          qualifies(child, false)
        ) {
          child.classList.add(MARK);
          marked.add(child);
        }
      }
    }
  }

  function scanHeadings() {
    const els = document.body.querySelectorAll('h1, h2, h3, h4, h5, h6');
    for (const el of els) {
      if (headings.has(el) || el.closest(HEADING_EXCLUDE)) continue;
      if (hanCount(el.textContent) >= 1) headings.add(el);
    }
  }

  /* ---------- Styling (paragraphs only) ---------- */

  function applyStyle() {
    let style = document.getElementById('clt-style');
    if (!style) {
      style = document.createElement('style');
      style.id = 'clt-style';
      document.head.appendChild(style);
    }
    const decl = [];

    if (settings.justify === 'justify') {
      decl.push('text-align: justify !important');
      decl.push('text-justify: auto');
      decl.push('overflow-wrap: break-word');
    } else if (settings.justify === 'left') {
      decl.push('text-align: left !important');
    }

    if (settings.indent === 'none') decl.push('text-indent: 0 !important');
    else if (settings.indent === '1' || settings.indent === '2') {
      decl.push(`text-indent: ${settings.indent}em !important`);
    }

    if (settings.spacing === 'none') {
      decl.push('margin-top: 0 !important');
      decl.push('margin-bottom: 0 !important');
    } else if (settings.spacing === '1') {
      decl.push('margin-top: 0 !important');
      decl.push('margin-bottom: 1em !important');
    }

    style.textContent = decl.length ? `.${MARK} { ${decl.join('; ')}; }` : '';
  }

  /* ---------- Text transforms ---------- */

  const QUOTE_SETS = {
    corner: { d: ['\u300C', '\u300D'], s: ['\u300E', '\u300F'] },
    curly: { d: ['\u201C', '\u201D'], s: ['\u2018', '\u2019'] }
  };

  function processBlock(block, isHeading) {
    const walker = document.createTreeWalker(block, NodeFilter.SHOW_TEXT);
    const nodes = [];
    while (walker.nextNode()) nodes.push(walker.currentNode);

    const qs = QUOTE_SETS[settings.quotes];
    let opening = true;
    let first = true;

    for (const node of nodes) {
      if (!originals.has(node)) originals.set(node, node.nodeValue);
      let text = originals.get(node);

      if (!isHeading && first && text.trim() !== '') {
        if (settings.indent !== 'keep') text = text.replace(/^[\s\u3000\u00a0]+/, '');
        first = false;
      }

      if (qs) {
        text = text.replace(/"/g, () => {
          const q = opening ? qs.d[0] : qs.d[1];
          opening = !opening;
          return q;
        });
        text = text
          .replace(/[\u201C\u300C]/g, qs.d[0])
          .replace(/[\u201D\u300D]/g, qs.d[1])
          .replace(/[\u2018\u300E]/g, qs.s[0])
          .replace(/[\u2019\u300F]/g, qs.s[1]);
      }
      if (node.nodeValue !== text) node.nodeValue = text;
    }
  }

  function processAll() {
    for (const block of marked) {
      if (!block.isConnected) {
        marked.delete(block);
        continue;
      }
      processBlock(block, false);
    }
    for (const h of headings) {
      if (!h.isConnected) {
        headings.delete(h);
        continue;
      }
      processBlock(h, true);
    }
  }

  /* ---------- Orchestration ---------- */

  function run() {
    working = true;
    if (observer) observer.disconnect();

    scan();
    scanHeadings();
    if (marked.size > 0 || headings.size > 0) {
      applyStyle();
      processAll();
      if (!menuRegistered) {
        menuRegistered = true;
        registerMenu();
      }
    }

    working = false;
    if (observer) observer.observe(document.body, { childList: true, subtree: true });
  }

  function schedule() {
    clearTimeout(timer);
    timer = setTimeout(run, 400);
  }

  function startObserver() {
    observer = new MutationObserver(() => {
      if (!working) schedule();
    });
    observer.observe(document.body, { childList: true, subtree: true });
  }

  function reprocess() {
    working = true;
    if (observer) observer.disconnect();
    processAll();
    if (observer) observer.observe(document.body, { childList: true, subtree: true });
    working = false;
  }

  /* ---------- Tampermonkey menu ---------- */

  function labelOf(name) {
    const opt = getOptions()[name].find((o) => o[0] === settings[name]);
    return opt ? opt[1] : '';
  }

  function cycle(name) {
    const list = getOptions()[name];
    const i = list.findIndex((o) => o[0] === settings[name]);
    settings[name] = list[(i + 1) % list.length][0];
    GM_setValue(KEYS[name], settings[name]);
    if (name === 'lang') updateLang();
    applyStyle();
    if (name === 'indent' || name === 'quotes') reprocess();
    registerMenu();
  }

  function registerMenu() {
    for (const name of ['justify', 'indent', 'spacing', 'quotes', 'lang']) {
      GM_registerMenuCommand(
        `${T[name]}: ${labelOf(name)}`,
        () => cycle(name),
        { id: `clt-${name}`, autoClose: false }
      );
    }
  }

  run();
  startObserver();
})();
