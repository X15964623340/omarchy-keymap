// 把 `omarchy menu keybindings --print` 的输出读成可显示的数据。
//
// 每行形如 `SUPER + W / SUPER + Q      → 关闭窗口`：左边是键位（可能用
// ` / ` 列几种写法），右边是 Omarchy 自己的说明。这里只做三件事——拆行、
// 归一化键名、按说明归类，别的都留给 QML。

// Hyprland / Omarchy 里同一个键的几种写法，统一成键盘图上用的 id
var ALIASES = {
  "ESCAPE": "ESC",
  "RETURN": "ENTER",
  "DELETE": "DEL",
  "GRAVE": "GRAVE",
  "BRACKETLEFT": "LBRACKET",
  "BRACKETRIGHT": "RBRACKET",
  "SEMICOLON": "SEMI",
  "APOSTROPHE": "QUOTE",
  "COMMA": "COMMA",
  "PERIOD": "PERIOD",
  "SLASH": "SLASH",
  "MINUS": "MINUS",
  "EQUAL": "EQUAL",
  "PAGEUP": "PAGEUP",
  "PAGEDOWN": "PAGEDOWN",
  "HOME": "HOME",
  "END": "END"
}

function normalize(token) {
  var t = String(token || "").trim().toUpperCase()
  if (t === "") return ""
  return ALIASES[t] ? ALIASES[t] : t
}

// 一条绑定里可能出现好几组键位，键盘图要的是"这行用到了哪些键"，取并集
function tokensOf(keys) {
  var out = []
  var alternatives = String(keys || "").split(" / ")
  for (var i = 0; i < alternatives.length; i++) {
    var parts = alternatives[i].split(" + ")
    for (var j = 0; j < parts.length; j++) {
      var id = normalize(parts[j])
      if (id !== "" && out.indexOf(id) === -1) out.push(id)
    }
  }
  return out
}

// 分组只认说明里的关键词，中英文都写进去，换语言也不会全归到"系统"
function groupFor(label) {
  var s = String(label || "")
  if (/工作区|显示器|监视器|镜像|笔记本屏|workspace|monitor|display/i.test(s)) return "workspace"
  if (/系统菜单|主题菜单|背景切换|system menu|theme menu|background switcher/i.test(s)) return "system"
  if (/窗口|全屏|全宽|浮动|平铺|分割|弹出|最小化|分组|聚焦|交换|间隙|透明度|window|full ?screen|float|tile|split|minimiz|group|focus|swap|gap|transparen/i.test(s)) return "window"
  if (/终端|浏览器|文件管理器|菜单|编辑器|音乐|日历|计算器|邮件|地图|照片|笔记|聊天|terminal|browser|file manager|menu|editor|music|calendar|calculator|mail|maps|photos|notes|chat/i.test(s)) return "apps"
  return "system"
}

function parse(text) {
  var items = []
  var lines = String(text || "").split("\n")
  for (var i = 0; i < lines.length; i++) {
    var line = lines[i].trim()
    var arrow = line.indexOf("→")
    if (arrow < 0) continue
    var keys = line.slice(0, arrow).trim()
    var label = line.slice(arrow + 1).trim()
    if (keys === "" || label === "") continue
    items.push({
      keys: keys,
      label: label,
      group: groupFor(label),
      tokens: tokensOf(keys)
    })
  }
  return items
}

// 该组用到的全部键，键盘图按它点灯
function keyIdSet(items) {
  var set = {}
  for (var i = 0; i < items.length; i++) {
    var tokens = items[i].tokens
    for (var j = 0; j < tokens.length; j++) set[tokens[j]] = true
  }
  return set
}

// 键盘图形：六行，宽的是 Tab / Caps / Shift / 空格 / 修饰键。
// 箭头键单列一行，跟真实键盘不完全一样，但初学者一眼能对上。
function layout() {
  var digits = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]
  var row2 = [{ id: "GRAVE", label: "`" }]
  for (var d = 0; d < digits.length; d++) row2.push({ id: digits[d], label: digits[d] })
  row2.push({ id: "MINUS", label: "-" })
  row2.push({ id: "EQUAL", label: "=" })

  var row3 = [{ id: "TAB", label: "Tab", w: 1.5 }]
  var qwerty = "QWERTYUIOP".split("")
  for (var q = 0; q < qwerty.length; q++) row3.push({ id: qwerty[q], label: qwerty[q] })
  row3.push({ id: "LBRACKET", label: "[" })
  row3.push({ id: "RBRACKET", label: "]" })

  var row4 = [{ id: "CAPS", label: "Caps", w: 1.8 }]
  var home = "ASDFGHJKL".split("")
  for (var h = 0; h < home.length; h++) row4.push({ id: home[h], label: home[h] })
  row4.push({ id: "SEMI", label: ";" })
  row4.push({ id: "QUOTE", label: "'" })

  var row5 = [{ id: "SHIFT", label: "Shift", w: 2.2 }]
  var bottom = "ZXCVBNM".split("")
  for (var z = 0; z < bottom.length; z++) row5.push({ id: bottom[z], label: bottom[z] })
  row5.push({ id: "COMMA", label: "," })
  row5.push({ id: "PERIOD", label: "." })
  row5.push({ id: "SLASH", label: "/" })

  var row6 = [
    { id: "CTRL", label: "Ctrl", w: 1.4 },
    { id: "SUPER", label: "Super", w: 1.4 },
    { id: "ALT", label: "Alt", w: 1.2 },
    { id: "SPACE", label: "Space", w: 4.2 },
    { id: "LEFT", label: "←" },
    { id: "DOWN", label: "↓" },
    { id: "UP", label: "↑" },
    { id: "RIGHT", label: "→" }
  ]

  var row1 = [{ id: "ESC", label: "Esc", w: 1.2 }]
  for (var f = 1; f <= 12; f++) row1.push({ id: "F" + f, label: "F" + f })

  return [row1, row2, row3, row4, row5, row6]
}

// 列表数据：每个分组一条标题，后面跟它的绑定
function rows(items, filter) {
  var order = ["window", "workspace", "apps", "system"]
  var out = []
  for (var i = 0; i < order.length; i++) {
    var group = order[i]
    if (filter !== "all" && filter !== group) continue
    var groupItems = []
    for (var j = 0; j < items.length; j++) if (items[j].group === group) groupItems.push(items[j])
    if (groupItems.length === 0) continue
    out.push({ header: group, count: groupItems.length })
    for (var k = 0; k < groupItems.length; k++) out.push(groupItems[k])
  }
  return out
}
