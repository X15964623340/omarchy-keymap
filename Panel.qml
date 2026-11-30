import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

// 快捷键地图：上半是画出来的键盘（当前分组用到的键会亮），下半是分组清单。
// 数据每次打开都重新从 `omarchy menu keybindings --print` 读，改了键位不用重启。
Panel {
  id: root
  moduleName: "zheng.keymap"
  ipcTarget: "zheng.keymap"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  property var items: []
  property string filter: "window"
  property bool loading: false
  property string failure: ""

  // 悬停某一条绑定，键盘上对应的键临时亮一下，方便对上号
  property var hoverKeys: ({})
  readonly property real screenW: panel.screen ? panel.screen.width : 1280
  readonly property real panelWidth: Math.max(Style.space(600), Math.min(Style.space(720), Math.round(screenW * 0.62)))

  readonly property var chipsList: ["all", "window", "workspace", "apps", "system"]
  readonly property var shown: {
    var f = filter
    if (f === "all") return items
    var out = []
    for (var i = 0; i < items.length; i++) if (items[i].group === f) out.push(items[i])
    return out
  }
  // 「全部」只是总览，不点亮键位；选了具体分组才亮，避免满屏橙色没有信息量
  readonly property var activeKeys: filter === "all" ? ({}) : Model.keyIdSet(shown)

  readonly property color foreground: Commons.Color.foreground
  readonly property color dim: Qt.darker(foreground, 1.45)
  readonly property color accent: Commons.Color.accent
  readonly property color cardLine: Style.normalBorderColor

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  function refresh() {
    if (bindProc.running) return
    loading = true
    failure = ""
    bindProc.running = true
  }

  function load(text) {
    var parsed = Model.parse(text)
    items = parsed
    loading = false
    if (parsed.length === 0) failure = strings.t("panel.empty", "没有读到任何键位")
  }

  function open() {
    root.controller.show()
    root.refresh()
    Qt.callLater(function() {
      if (panel.loadedContent) panel.loadedContent.forceActiveFocus()
    })
  }

  function close() {
    root.controller.hide()
  }

  function setFilter(key) {
    filter = key
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: false
    focusTarget: panel.loadedContent
    contentWidth: root.panelWidth
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)

    content: PanelKeyCatcher {
      id: catcher
      anchors.fill: parent
      implicitHeight: body.implicitHeight
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }
      onTextKey: function(text, modifiers) {
        if (text === "r") root.refresh()
      }

      Column {
        id: body
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Style.space(12)

        // ---- 标题 + 计数
        Item {
          width: parent.width
          height: Style.space(44)

          Column {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.space(2)

            Text {
              text: strings.t("panel.title", "快捷键地图")
              font.family: Style.font.family
              font.pixelSize: Style.font.heading
              color: root.foreground
            }

            Text {
              text: root.loading
                ? strings.t("panel.loading", "正在读取键位…")
                : strings.t("panel.subtitle", "点分组，键盘上对应的键会亮起来 · Esc 关闭")
              font.family: Style.font.family
              font.pixelSize: Style.font.bodySmall
              color: root.dim
            }
          }

          Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: strings.t("panel.count", "%1 / %2 条").arg(root.shown.length).arg(root.items.length)
            font.family: Style.font.family
            font.pixelSize: Style.font.subtitle
            color: root.dim
          }
        }

        // ---- 分组
        Row {
          spacing: Style.space(6)

          Repeater {
            model: root.chipsList

            delegate: Rectangle {
              id: chip
              required property string modelData

              readonly property bool active: root.filter === modelData

              width: chipText.implicitWidth + Style.space(20)
              height: Style.space(26)
              radius: Math.min(4, Style.cornerRadius)
              color: active ? Style.selectedFill : Style.normalFill
              border.width: 1
              border.color: active ? root.accent : Style.normalBorderColor

              Text {
                id: chipText
                anchors.centerIn: parent
                text: strings.t("group." + chip.modelData, chip.modelData)
                font.family: Style.font.family
                font.pixelSize: Style.font.body
                color: chip.active ? root.accent : root.foreground
              }

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.setFilter(chip.modelData)
              }
            }
          }
        }

        // ---- 键盘
        Item {
          width: parent.width
          height: keyRows.implicitHeight

          Column {
            id: keyRows
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Style.space(4)

            Repeater {
              model: Model.layout()

              delegate: Row {
                id: keyRow
                required property var modelData
                spacing: Style.space(4)

                Repeater {
                  model: keyRow.modelData

                  delegate: Rectangle {
                    id: key
                    required property var modelData

                    readonly property bool lit: root.activeKeys[modelData.id] === true || root.hoverKeys[modelData.id] === true

                    width: Style.space(32) * (modelData.w === undefined ? 1 : modelData.w)
                    height: Style.space(28)
                    radius: Math.min(4, Style.cornerRadius)
                    color: lit
                      ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.24)
                      : Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.05)
                    border.width: lit ? 2 : 1
                    border.color: lit
                      ? root.accent
                      : Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.16)

                    // 亮起来是"这一组用到了这个键"，别让它硬跳
                    Behavior on color {
                      ColorAnimation {
                        duration: Style.duration(120)
                        easing.type: Easing.OutCubic
                      }
                    }

                    Text {
                      anchors.centerIn: parent
                      text: key.modelData.label
                      font.family: Style.font.family
                      font.pixelSize: Style.font.bodySmall
                      color: key.lit ? root.accent : root.dim
                    }
                  }
                }
              }
            }
          }
        }

        // ---- 清单
        Item {
          id: listBox
          width: parent.width
          height: Style.space(28) + 9 * Style.space(27)

          Flickable {
            id: flick
            anchors.fill: parent
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            contentWidth: width
            contentHeight: listColumn.implicitHeight

            Column {
              id: listColumn
              width: flick.width
              spacing: 0

              Repeater {
                model: Model.rows(root.items, root.filter)

                delegate: Item {
                  id: entry
                  required property var modelData

                  readonly property bool isHeader: modelData.header !== undefined

                  width: listColumn.width
                  height: isHeader ? Style.space(28) : Style.space(27)

                  Text {
                    visible: entry.isHeader
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.isHeader
                      ? strings.t("group." + entry.modelData.header, entry.modelData.header)
                        + "  ·  " + entry.modelData.count
                      : ""
                    font.family: Style.font.family
                    font.pixelSize: Style.font.subtitle
                    color: root.foreground
                  }

                  HoverHandler {
                    enabled: !entry.isHeader
                    onHoveredChanged: {
                      root.hoverKeys = hovered ? Model.keyIdSet([entry.modelData]) : ({})
                    }
                  }

                  Rectangle {
                    visible: entry.isHeader && entry.modelData.header !== "window"
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 1
                    color: root.cardLine
                  }

                  Text {
                    visible: !entry.isHeader
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: Style.space(216)
                    text: entry.isHeader ? "" : entry.modelData.keys
                    elide: Text.ElideRight
                    font.family: Style.font.family
                    font.pixelSize: Style.font.body
                    color: root.accent
                  }

                  Text {
                    visible: !entry.isHeader
                    anchors.left: parent.left
                    anchors.leftMargin: Style.space(224)
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.isHeader ? "" : entry.modelData.label
                    elide: Text.ElideRight
                    font.family: Style.font.family
                    font.pixelSize: Style.font.body
                    color: root.foreground
                  }
                }
              }
            }
          }

          // 细滚动条：内容超出一屏时给个位置提示
          Rectangle {
            visible: flick.contentHeight > flick.height + 1
            anchors.right: parent.right
            anchors.rightMargin: Style.space(2)
            y: Math.max(0, Math.min(flick.height - height,
                flick.contentY / Math.max(1, flick.contentHeight - flick.height)
                  * (flick.height - height)))
            width: Style.space(3)
            height: Math.max(Style.space(24),
              flick.height * flick.height / Math.max(1, flick.contentHeight))
            radius: width / 2
            color: Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.22)
          }
        }

        Text {
          width: parent.width
          text: root.failure !== ""
            ? root.failure
            : strings.t("panel.hint", "读不到键位时按 R 重新读一次；这里列的是 Omarchy 当前的绑定，改过键位会自动反映。")
          wrapMode: Text.WordWrap
          font.family: Style.font.family
          font.pixelSize: Style.font.bodySmall
          color: root.dim
        }
      }
    }
  }

  // Omarchy 自己的键位清单：每行 `SUPER + Q → 关闭窗口`，已经是本地化过的说明
  Process {
    id: bindProc
    command: ["omarchy", "menu", "keybindings", "--print"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.load(String(text || ""))
    }
  }
}
