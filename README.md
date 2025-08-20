# Vim Everywhere (AutoHotkey v2)

A **Vim/Vimium-inspired leader key system** for Windows.  
Press `,,` (double comma) to activate the **leader mode**, then type a key to execute a command.

This script lets you **switch apps, manage windows, launch favorites, and control virtual desktops** — all with Vim-like keybindings.

---

## 📖 Keybindings

### 🔄 Switching
| Keys   | Action                                |
|--------|---------------------------------------|
| `,,p`  | Toggle to the **previous app** (like Alt+Tab back) |
| `,,n`  | Cycle apps **next**                   |
| `,,N`  | Cycle apps **previous**               |

---

### 🪟 Window Management
| Keys        | Action                  |
|-------------|-------------------------|
| `,,h`       | Snap window **left**    |
| `,,j`       | Snap window **down**    |
| `,,k`       | Snap window **up**      |
| `,,l`       | Snap window **right**   |
| `,,w`       | Close current window    |

---

### 📋 Clipboard / Editing
| Keys   | Action             |
|--------|--------------------|
| `,,y`  | Copy (Ctrl+C)      |
| `,,v`  | Paste (Ctrl+V)     |
| `,,d`  | Cut (Ctrl+X)       |
| `,,u`  | Undo (Ctrl+Z)      |
| `,,r`  | Redo (Ctrl+Y)      |

---

### 🚀 Launch / Focus Apps
| Keys   | Action                                |
|--------|---------------------------------------|
| `,,b`  | Launch / focus **Chrome**             |
| `,,c`  | Launch / focus **VS Code Insiders**   |
| `,,d`  | Launch / focus **Discord**            |
| `,,o`  | Launch / focus **Outlook**            |
| `,,v`  | Launch / focus **TradingView** (desktop or web) |
| `,,q`  | Launch / focus **Perplexity** in Chrome |

---

### 🔎 Search
| Keys   | Action             |
|--------|--------------------|
| `,,/`  | Windows Search     |
| `,,f`  | Windows Search     |

---

### 🖥 Virtual Desktops
| Keys   | Action                                 |
|--------|----------------------------------------|
| `,,.`  | Switch to **next desktop**             |
| `,,,`  | Switch to **previous desktop**         |
| `,,+`  | Create a **new desktop**               |
| `,,-`  | Close the **current desktop**          |
| `,,1`–`,,6` | Jump directly to desktop **#1–6** |

---

## 📝 Notes
- The script uses **AutoHotkey v2** — it won’t work with v1 syntax.  
- All commands are triggered by the **double comma leader `,,`**.  
- Works best on **Windows 11**.  
- Some paths may need adjusting (e.g., if Chrome or VS Code Insiders are installed in non-default locations).  

---

## 📜 Cheat Sheet
To view the cheat sheet at any time, press:

```

Win + Ctrl + H

```

---

## ⚡ Inspiration
- [Vim](https://www.vim.org/) for modal editing.  
- [Vimium](https://github.com/philc/vimium) for browser productivity.  
- Now extended to the **entire Windows desktop** ✨
