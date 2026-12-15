import QtQuick

// Replaces the window preview panel's content: a horizontal film strip of small snapshots with
// the title underneath. `previews` is the panel (see docs/THEMES.md); the popup takes this
// item's implicit size.
Rectangle {
    id: root
    required property var previews
    readonly property color text: previews.config.previewTextColor

    implicitWidth: strip.width + 16
    implicitHeight: strip.height + 16
    radius: 12
    color: Qt.rgba(0.05, 0.04, 0.1, 0.94)
    border.color: "#7f5af0"

    Row {
        id: strip
        x: 8; y: 8
        spacing: 6

        Repeater {
            model: root.previews.windows
            Rectangle {
                id: frame
                required property var modelData
                readonly property string thumb: root.previews.thumbFor(modelData)
                width: 150; height: 118
                radius: 8
                color: hover.hovered ? Qt.rgba(0.5, 0.35, 0.94, 0.3) : "transparent"
                border.color: modelData.active ? "#2cb67d" : "transparent"

                HoverHandler { id: hover }
                TapHandler { onTapped: root.previews.activate(frame.modelData) }

                Image {
                    id: shot
                    x: 5; y: 5
                    width: parent.width - 10; height: 84
                    source: frame.thumb || root.previews.appIcon
                    fillMode: Image.PreserveAspectFit
                    cache: false
                    smooth: true
                    opacity: frame.modelData.minimized ? 0.5 : 1
                }
                Text {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 6 }
                    text: frame.modelData.title
                    elide: Text.ElideMiddle
                    horizontalAlignment: Text.AlignHCenter
                    color: root.text
                    font.pixelSize: 11
                }
                Text {
                    visible: hover.hovered
                    anchors { top: parent.top; right: parent.right; margins: 4 }
                    text: "✕"
                    color: "#ff5f57"
                    font.pixelSize: 13
                    MouseArea { anchors { fill: parent; margins: -4 } onClicked: root.previews.close(frame.modelData) }
                }
            }
        }
    }
}
