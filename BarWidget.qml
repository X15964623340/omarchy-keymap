import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// 状态栏上的入口：一枚画出来的小键盘，点一下开快捷键地图。
BarWidget {
  id: root
  moduleName: "zheng.keymap"

  readonly property color foreground: bar ? bar.barForeground : Commons.Color.foreground
  readonly property color accent: Commons.Color.accent
  readonly property bool showLabel: setting("showLabel", false)
  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = root
    if ("hostWidget" in target) target.hostWidget = root
  }

  function refresh() {
    if (panelLoader.item && panelLoader.item.refresh) panelLoader.item.refresh()
  }

  function togglePanel() {
    if (panelLoader.item) panelLoader.item.toggle()
  }

  function open() {
    if (panelLoader.item) panelLoader.item.open()
  }

  function close() {
    if (panelLoader.item) panelLoader.item.close()
  }

  function closeForPopoutSwitch() {
    if (panelLoader.item) panelLoader.item.closeForPopoutSwitch()
  }

  implicitWidth: row.implicitWidth + Style.space(8)
  implicitHeight: Style.bar.statusSlot

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true
    onClicked: root.togglePanel()
  }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: Style.space(6)

    // 小键盘：一个圆角外框，里面两排小方块，比字体里的 ⌨ 更稳
    Item {
      id: glyph
      width: Style.space(22)
      height: Style.space(17)
      anchors.verticalCenter: parent.verticalCenter

      Rectangle {
        anchors.fill: parent
        radius: Math.min(4, Style.cornerRadius)
        color: "transparent"
        border.width: 1.4
        border.color: root.foreground
      }

      Column {
        anchors.centerIn: parent
        spacing: 2

        Repeater {
          model: 2
          delegate: Row {
            spacing: 2

            Repeater {
              model: 4
              delegate: Rectangle {
                width: 3
                height: 3
                radius: 1
                color: root.foreground
              }
            }
          }
        }
      }
    }

    Text {
      visible: root.showLabel
      anchors.verticalCenter: parent.verticalCenter
      text: strings.t("bar.label", "Keys")
      font.family: Style.font.family
      font.pixelSize: Style.font.bodySmall
      color: root.foreground
    }
  }

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }
}
