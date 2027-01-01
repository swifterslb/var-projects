# 中文排版调整 | Chinese layout tweaks

**[中文](#中文) ｜ [English](#english)**

一个让任意网站上的中文正文更易读的油猴脚本。

A userscript that makes Chinese body text easier to read on any website.

---

# 中文

**目录：** [简介](#简介) ｜ [功能](#功能) ｜ [安装](#安装) ｜ [使用方法](#使用方法) ｜ [工作原理](#工作原理) ｜ [常见问题](#常见问题) ｜ [开发与贡献](#开发与贡献) ｜ [许可证](#许可证)

## 简介

市面上虽有很多阅读模式插件可用于改善中文排版，但很多用户并不想那么麻烦。这个脚本短小精悍，不改变网页框架，只调整文字本身。不针对某个特定网站，而是逐段检测页面里的中文内容，在任意网站上统一调整排版。所有选项都在脚本菜单里，点一下即可切换，不会在页面上增加任何按钮。

## 功能

| 功能 | 选项 | 默认 |
|---|---|---|
| 对齐方式 | 保持原样 / 两端对齐 / 左对齐 | 保持原样 |
| 首行缩进 | 保持原样 / 无 / 一格 / 两格 | 保持原样 |
| 段间距 | 保持原样 / 无间距 / 1 em | 保持原样 |
| 引号 | 保持原样 / 直角引号 `「」『』` / 弯引号 `“”‘’` | 保持原样 |
| 界面语言 | 简体中文 / 繁體中文 / English | 简体中文 |

- 对齐、缩进、段间距只作用于正文段落，不影响标题。
- 引号转换同时作用于正文段落和 `h1`–`h6` 标题。
- 选择会被保存，所有网站共用。
- 只处理中文内容，非中文页面不会被改动，也不会出现菜单项。

## 安装

1. 安装用户脚本管理器，例如 [Tampermonkey](https://www.tampermonkey.net/) 或 [Violentmonkey](https://violentmonkey.github.io/)。
2. 任选一种方式安装脚本：
   - 点击 [Greasy Fork 发布页](https://greasyfork.org/en/scripts/612606-chinese-layout-tweaks) 的安装按钮。
   - 打开仓库中的 [`chinese-layout-tweaks.user.js`](chinese-layout-tweaks.user.js)，点击 **Raw**，脚本管理器会弹出安装页。
   - 在脚本管理器中新建脚本，把仓库中的 [`chinese-layout-tweaks.user.js`](chinese-layout-tweaks.user.js) 文件内容复制进去并保存。
3. 打开任意中文网页，点击浏览器工具栏里的脚本管理器图标。

## 使用方法

以 Tampermonkey 为例：在图标的菜单中展开“中文排版调整”，会看到菜单项。每点击一次，该项就切换到下一个选项，菜单文字会同步显示当前值。选项会立即生效，不需要刷新页面。切回“保持原样”会恢复原来的文字样式。

## 工作原理

- **按内容识别正文：** 脚本不依赖 `<article>` 或某个站点的 class，而是查找以中文为主、长度足够的段落，再把同一容器里较短的段落一并纳入。居中的块、图片说明、导航、页眉页脚、侧栏和代码块会被跳过。
- **去除手动缩进：** 许多中文网站在段首手写全角空格（`　　`）或 `&nbsp;`。设置了缩进后，脚本会先去掉它们，避免和 CSS 缩进叠加。
- **引号配对：** 直引号 `"` 在每个段落内按顺序配对，一个多余的引号不会影响其他段落。
- **动态内容：** 通过 `MutationObserver` 监听页面变化，懒加载的内容也会被处理。

## 常见问题

**打开页面后没有出现菜单项？**
菜单项只在页面里检测到中文内容后才注册。如果页面内容是延迟加载的，请稍等片刻或刷新页面。

**某个网站的段落没有被识别，或者侧栏被误改了？**
请提交 Issue，附上该段落所在元素的 HTML 标签、class 和上一级容器的 class。

**段间距选项没有明显效果？**
有些网站用 `<br><br>` 或内边距来分段，而不是外边距，这种情况下段间距选项的效果有限。

**首行缩进只有第一行缩进，是不是有问题？**
如果一个 `div` 里用 `<br>` 分行来表示多个段落，`text-indent` 只会作用于整块的第一行。

## 开发与贡献

整个脚本是单文件 `chinese-layout-tweaks.user.js`，没有外部依赖。

欢迎提交 Issue 反馈识别不准的网站或提议想要加的新功能。我无意将本脚本发展成全面改写页面样式的插件，专注于基本功能就好。

## 许可证

[MIT](LICENSE)

---

# English

**Contents:** [Overview](#overview) ｜ [Features](#features) ｜ [Installation](#installation) ｜ [Usage](#usage) ｜ [How it works](#how-it-works) ｜ [FAQ](#faq) ｜ [Development and contributing](#development-and-contributing) ｜ [License](#license)

## Overview

Plenty of reader-mode extensions can improve Chinese typography, but they tend to be heavy. This script is small and focused, leaving the page structure untouched and adjusting only the text itself. It detects Chinese paragraphs by their content and applies consistent formatting on any site. All options live in the userscript menu and are switchable with one click, so no buttons are added to the page.

## Features

| Feature | Options | Default |
|---|---|---|
| Alignment | Leave as is / Justify / Left-aligned | Leave as is |
| Paragraph indent | Leave as is / None / 1 char / 2 chars | Leave as is |
| Paragraph spacing | Leave as is / No spacing / 1 em | Leave as is |
| Quotes | Leave as is / Corner brackets `「」『』` / Curly quotes `“”‘’` | Leave as is |
| Language | 简体中文 / 繁體中文 / English | 简体中文 |

- Alignment, indent and spacing apply to body paragraphs only, not to headings.
- Quote conversion applies to both body paragraphs and `h1`–`h6` headings.
- Your choices are saved and shared across all sites.
- Only Chinese content is modified. Non-Chinese pages are left untouched and the menu does not show.

## Installation

1. Install a userscript manager such as [Tampermonkey](https://www.tampermonkey.net/) or [Violentmonkey](https://violentmonkey.github.io/).
2. Install the script in one of these ways:
   - Click Install on the [Greasy Fork page](https://greasyfork.org/en/scripts/612606-chinese-layout-tweaks).
   - Open [`chinese-layout-tweaks.user.js`](chinese-layout-tweaks.user.js) in this repo and click **Raw**. The userscript manager will offer to install it.
   - Create a new script in your userscript manager, paste the contents of [`chinese-layout-tweaks.user.js`](chinese-layout-tweaks.user.js) in this repo and save.
3. Open any Chinese web page and click your userscript manager's icon in the browser toolbar.

## Usage

The steps use Tampermonkey as an example. Expand "Chinese layout tweaks" in the extension menu to see the menu items. Each click changes that setting to its next option, and the menu text shows the current value. Changes apply immediately, with no page reload needed. Switching to "Leave as is" restores the original text styling.

## How it works

- **Content-based detection:** The script does not rely on `<article>` or site-specific classes. It finds paragraphs that are mostly Chinese and long enough, then includes shorter sibling paragraphs in the same container. Centered blocks, captions, navigation, headers, footers, sidebars and code blocks are skipped.
- **Manual indent removal:** Many Chinese sites start paragraphs with typed full-width spaces (`　　`) or `&nbsp;`. When an indent is set, the script strips them first so they don't stack with the CSS indent.
- **Quote pairing:** Straight `"` quotes are paired in order within each paragraph, so one stray quote cannot affect the rest of the page.
- **Dynamic content:** A `MutationObserver` watches for page changes, so lazy-loaded text is handled too.

## FAQ

**No menu items appear on a page.**
Menu items register only after Chinese content is detected. If the page loads slowly, wait a moment or reload.

**A site's paragraphs are not detected, or a sidebar was changed by mistake.**
Please open an Issue with the paragraph's HTML tag, its class, and its parent container's class.

**The paragraph spacing option has little effect.**
Some sites separate paragraphs with `<br><br>` or padding instead of margins, so the option has limited effect there.

**Only the first line of a block is indented.**
If a single `div` uses `<br>` to separate several paragraphs, `text-indent` only affects the first line of the whole block.

## Development and contributing

The whole script is a single file, `chinese-layout-tweaks.user.js`, with no external dependencies.

Issues are welcome, whether about sites that are detected poorly or about features you'd like to see. I don't intend to develop this into a full page-restyling extension, so the scope will stay on the basics.

## License

[MIT](LICENSE)
