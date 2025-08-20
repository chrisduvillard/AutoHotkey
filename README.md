# Vim Everywhere (AutoHotkey v2)

A **Vim/Vimium-inspired leader system** for Windows using a **double comma**: press `,,` then a key.  
Designed to keep your hands on the keyboard and off the mouse.

> Works best on **Windows 11** with **AutoHotkey v2**.

---

## 🔧 Install

1. Install **AutoHotkey v2**: <https://www.autohotkey.com/>
2. Save `vim_everywhere_leader.ahk`.
3. Double-click to run (green “H” in tray).  
   Optional: `Win+R` → `shell:startup` → place a shortcut to auto-launch on login.

If Chrome / VS Code Insiders / TradingView are installed in non-default paths, edit the variables at the top of the script.

---

## ⌨️ Leader: `,,` (double comma)

- **Single `,`**: types a literal comma (after a short timeout).
- **`,,`**: enters **leader mode** (no commas sent to apps—prevents Outlook “Archive”).
- After `,,`, press one of the keys below:

### 🔄 Switching
| Keys   | Action                                   |
|--------|------------------------------------------|
| `,,p`  | Previous app (Alt-Tab toggle)            |
| `,,n`  | Next app                                 |
| `,,N`  | Previous in Alt-Tab ring                 |

### 🪟 Window Management
| Keys    | Action                               |
|---------|--------------------------------------|
| `,,h`   | Snap left                            |
| `,,j`   | Snap down                            |
| `,,k`   | Snap up                              |
| `,,l`   | Snap right                           |
| `,,m`   | **Maximize / full window**           |
| `,,w`   | Close window                         |

### 📋 Clipboard / Editing
| Keys          | Action                    |
|---------------|---------------------------|
| `,,y` `,,v` `,,d` | Copy · Paste · Cut   |
| `,,u` `,,r`   | Undo · Redo               |
| `,,P`         | **Paste as plain text**   |

### 🚀 Launch / Focus Apps
| Keys   | Action                                   |
|--------|------------------------------------------|
| `,,b`  | Chrome                                   |
| `,,c`  | VS Code **Insiders**                     |
| `,,d`  | Discord                                  |
| `,,o`  | Outlook (classic; falls back to `outlook:`) |
| `,,v`  | TradingView (desktop or web)             |
| `,,q`  | Perplexity (in Chrome)                   |

### 🔎 Search
| Keys        | Action          |
|-------------|-----------------|
| `,,/` `,,f` | Windows Search  |

### 🖥 Virtual Desktops
| Keys         | Action                         |
|--------------|--------------------------------|
| `,,.` `,,,`  | Next / Previous desktop        |
| `,,+` `,,-`  | New / Close desktop            |
| `,,1`…`,,6`  | Jump to desktop #1…#6          |

### 🖱 Mouse-less Power
| Keys   | Action                                                                 |
|--------|------------------------------------------------------------------------|
| `,,;`  | **Mouse mode**: h/j/k/l move · `u` left-click · `o` right-click · `i` middle · `=`/`-` wheel · **Esc** to exit |
| `,,s`  | **Scroll mode**: j/k vertical · h/l horizontal · Shift = fast · **Esc** to exit |
| `,,g` / `,,G` | Center pointer on active window / + brief highlight           |
| `,,]` / `,,[` | Next / Previous focusable control (Tab / Shift+Tab)          |
| `,,H` / `,,L` | Move current window to left / right monitor                   |

---

## 🆘 Cheat Sheet
Press **`Win + Ctrl + H`** to show an on-screen cheat sheet any time.

---

## ⚙️ Tuning
- `DOUBLE_COMMA_MS` (default **300 ms**): how fast you must type `,,`.  
- `LEADER_TIMEOUT` (default **0.6 s**): time allowed to press the command after `,,`.  
- Change any mapping by editing the `if` chain inside the comma hotkey.

---

## 🛡️ Notes
- Commas involved in `,,` are **not** sent to apps (prevents Outlook Archive).  
- If you press a single comma and **don’t** press a second comma quickly, the script **types a normal comma** for you after the timeout.  
- All features use **AutoHotkey v2** syntax.

---

## 🙌 Credits
Inspired by **Vim**, **Vimium**, and tiling-window workflows. Enjoy the muscle-memory across your whole OS.
