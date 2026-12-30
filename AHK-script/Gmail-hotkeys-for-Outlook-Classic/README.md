# Gmail Keyboard Shortcuts for Microsoft 365 Outlook Classic

Bring [Gmail-style keyboard shortcuts](https://support.google.com/mail/answer/6594?hl=en&co=GENIE.Platform%3DDesktop) to **Microsoft 365 Outlook Classic** using [AutoHotkey v2.0](https://www.autohotkey.com/). There have been a few similar attempts such as [1](https://www.autohotkey.com/boards/viewtopic.php?t=25748), [2](https://gist.github.com/jmbeach/2a8616a638fa9a960e454936d30ebc4a) and [3](https://lifehacker.com/add-gmail-shortcuts-to-outlook-with-gmail-keys-31015202), but they do not function anymore with newer versions of Outlook and AutoHotkey, so I create this script. It covers keyboard shortcuts for common email actions, message navigation, and folder switching.

## Features

- Gmail-inspired keyboard shortcuts for email management, including quick navigation between Outlook folders using `g` followed by another key.
- Separate shortcut contexts for the main Outlook window, reading windows, and composition windows. Shortcuts are disabled when typing in an edit control.
- `Ctrl + F` for search and `Ctrl + W` for closing reading and composition windows.

## Installation

1. Install [AutoHotkey v2.0](https://www.autohotkey.com/).
2. Save the script file: open [`Gmail-hotkeys-for-Outlook-Classic.ahk`](https://github.com/swifterslb/var-projects/blob/main/AHK-script/Gmail-hotkeys-for-Outlook-Classic/Gmail-hotkeys-for-Outlook-Classic.ahk) in this repo, click the download button to save it to your computer.
3. Double-click the `.ahk` file to run it.
4. Switch to Outlook Classic and start using the shortcuts.

To stop the script, right-click the AutoHotkey icon in the Windows system tray and select **Exit**.

## Keyboard Shortcuts

The following tables show the Gmail-style shortcut, its corresponding action, and the Outlook keyboard shortcut or key sequence sent by the script.

### 1. Main window and reading window

| Gmail-style shortcut | Action             | Outlook shortcut / key sent |
| -------------------- | ------------------ | --------------------------- |
| `E`                  | Archive            | `Backspace`                 |
| `R`                  | Reply              | `Ctrl + R`                  |
| `A`                  | Reply all          | `Ctrl + Shift + R`          |
| `F`                  | Forward            | `Ctrl + F`                  |
| `Shift + 3` (`#`)    | Delete             | `Ctrl + D`                  |
| `Shift + I`          | Mark as read       | `Ctrl + Q`                  |
| `Shift + U`          | Mark as unread     | `Ctrl + U`                  |
| `V`                  | Move message       | `Ctrl + Shift + V`          |
| `Z`                  | Undo               | `Ctrl + Z`                  |
| `L`                  | Open category menu | `Alt + H`, then `G`         |
| `Shift + 1` (`!`)    | Open report menu   | `Alt + H`, then `R`, `1`    |

### 2. Main window only

| Gmail-style shortcut | Action                    | Outlook shortcut / key sent |
| -------------------- | ------------------------- | --------------------------- |
| `C`                  | Compose a new message     | `Ctrl + N`                  |
| `J`                  | Move selection down       | `Down Arrow`                |
| `K`                  | Move selection up         | `Up Arrow`                  |
| `Shift + J`          | Extend selection downward | `Shift + Down Arrow`        |
| `Shift + K`          | Extend selection upward   | `Shift + Up Arrow`          |
| `O`                  | Open selected message     | `Ctrl + O`                  |
| `S`                  | Star / flag               | `Insert`                    |
| `X`                  | Select / deselect message | `Ctrl + Space`              |
| `/`                  | Search                    | `Ctrl + E`                  |
| `.`                  | Open context menu         | `Shift + F10`               |
| `;`                  | Expand                    | `Right Arrow`               |
| `:`                  | Collapse                  | `Left Arrow`                |

### 3. Reading window only

| Gmail-style shortcut | Action                                         | Outlook shortcut / key sent |
| -------------------- | ---------------------------------------------- | --------------------------- |
| `U`                  | Close reading window / return to previous view | `Escape`                    |
| `S`                  | Custom flag                                    | `Ctrl + Shift + G`          |

### 4. Reading and composition windows

| Gmail-style shortcut | Action                | Outlook shortcut / key sent |
| -------------------- | --------------------- | --------------------------- |
| `Ctrl + F`           | Find and replace      | `F4`                        |
| `Ctrl + W`           | Close window (Escape) | `Escape`                    |

### 5. Folder navigation

Use `G` followed by a second key to jump directly to an Outlook folder. This works in the main Outlook window and separate reading windows.

| Gmail-style shortcut | Destination                    | Outlook operation                             |
| -------------------- | ------------------------------ | --------------------------------------------- |
| `G` → `I`            | Inbox                          | Navigate to Inbox                             |
| `G` → `S`            | For Follow Up (Search Folders) | Find and open the For Follow Up Search Folder |
| `G` → `T`            | Sent Items                     | Navigate to Sent Items                        |
| `G` → `D`            | Drafts                         | Navigate to Drafts                            |
| `G` → `J`            | Junk Email                     | Navigate to Junk Email                        |
| `G` → `X`            | Deleted Items                  | Navigate to Deleted Items                     |

The second key must be pressed **within approximately 1.2 seconds** after `G`.

## Notes

- **Microsoft 365 Outlook Classic only:** The script uses Outlook COM automation and is not designed for the new Outlook for Windows. Not guaranteed to work with other Outlook versions.
- **Window detection:** The script distinguishes the main Outlook window from separate reading and composition windows. It checks the active Outlook window and its open Inspector windows.
- **Folder navigation:** Standard Outlook folders are opened through Outlook COM. The `G` → `S` shortcut searches Outlook stores for a Search Folder whose name contains "For Follow Up".
- **Customization:** You can edit the `.ahk` file to change or add shortcuts to suit your workflow.

## Feedback and Contributions

Suggestions, bug reports, and feature requests are welcome! Please submit an issue through the GitHub Issues page.

## License

This project is licensed under the **GNU General Public License v3.0 (GPL-3.0)**.
