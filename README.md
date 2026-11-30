# Keymap

A shortcut map for Omarchy, for people who just installed it and have not memorised the keybindings yet.

![Keymap panel](preview.png)

A bar widget draws a small keyboard. Pick a group — windows, workspaces, apps, system — and the keys that group actually uses light up, with the matching list of bindings right below. Hover a row and its keys light up too, so a line like `SUPER SHIFT + LEFT → swap window left` is easy to place on the board.

## What it does

- **Drawn keyboard, not a table.** Six rows: Esc/F1–F12, number row, Tab/QWERTY, Caps/ASDF, Shift/ZXCV, Ctrl/Super/Alt/Space/arrows. Keys used by the selected group get an accent fill and outline.
- **Live data.** Every open re-runs `omarchy menu keybindings --print`, the same source as Omarchy's own keybinding menu, so it is already localised and follows your rebinds.
- **Grouped list.** Group headers carry counts (`Windows · 62`), each row is `KEYS → action`, and the list scrolls with a slim position bar.
- **Keyboard first.** `Esc` closes, `R` re-reads bindings, `Tab` moves between panels.
- **Click to focus a group.** The chips at the top switch groups; "All" shows the whole catalogue without lighting anything, so the board stays readable.

## Install

```bash
omarchy plugin add https://github.com/X15964623340/omarchy-keymap --enable
```

Omarchy will warn that plugins run unsandboxed inside `omarchy-shell`, then clone, validate, and enable the widget in the right section of the bar. Click the little keyboard icon to open the panel.

Enable it later, or move it to another section:

```bash
omarchy plugin enable zheng.keymap right    # left | centerBegin | center | centerEnd | tray | right
```

## Open it without the mouse

The panel registers its own IPC target, so a keybinding can summon it:

```bash
omarchy-shell zheng.keymap toggle
```

## Update and remove

```bash
omarchy plugin update zheng.keymap
omarchy plugin remove zheng.keymap --yes
```

Removal deletes the checkout and takes the widget out of `~/.config/omarchy/shell.json`.

## Requirements and side effects

- Omarchy Quattro (4.x) with `omarchy-shell`; nothing else to install.
- Reads `omarchy menu keybindings --print` on open. No network, no `sudo`, no files written by the plugin itself.
- Enabling/disabling is done by Omarchy's own `omarchy plugin` commands, which edit `~/.config/omarchy/shell.json`.
- One optional setting, `showLabel`, adds a short "Keys" label next to the icon (off by default).

## Translations

Panel and bar strings live in `i18n/<code>.json`, loaded through Omarchy's `Commons.Translations`. `en.json` and `zh-CN.json` ship today; copy one and translate the values to add a language.

## License

MIT — see [LICENSE](LICENSE).

---

## 中文说明

给刚装 Omarchy 的人用的快捷键地图：状态栏上一枚小键盘图标，点开是一张画出来的键盘。选中「窗口 / 工作区 / 应用 / 系统」某一组，这组用到的键会点亮，下面是同组的键位清单；鼠标划过某一行，对应的键也会亮，方便把文字和键帽对上。

- 数据来自 `omarchy menu keybindings --print`，每次打开重新读，跟着系统语言和你的改键走。
- `Esc` 关闭，`R` 重读，`Tab` 切换面板。
- 安装：`omarchy plugin add https://github.com/X15964623340/omarchy-keymap --enable`
- 卸载：`omarchy plugin remove zheng.keymap --yes`
- 插件本身只读不写，不需要 root，也不联网。
