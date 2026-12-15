import QtQuick

// Window previews as a terminal listing: one line per window, snapshot on the right.
Rectangle {
    id: root
    required property var previews
    readonly property color green: previews.config.previewTextColor
    readonly property string mono: "monospace"

    implicitWidth: 420
    implicitHeight: list.height + 20
    radius: 4
    color: Qt.rgba(0, 0, 0, previews.config.previewBgOpacity)
    border.color: green

    Column {
        id: list
        x: 10; y: 10
        width: parent.width - 20
        spacing: 4

        Text {
            text: `$ ps --app "${root.previews.appName}"`
            color: root.green
            font.family: root.mono
            font.pixelSize: 12
        }

        Repeater {
            model: root.previews.windows
            Rectangle {
                id: line
                required property var modelData
                required property int index
                width: list.width
                height: 62
                color: hover.hovered ? root.green : "transparent"

                HoverHandler { id: hover }
                TapHandler { onTapped: root.previews.activate(line.modelData) }

                Text {
                    anchors { left: parent.left; right: shot.left; leftMargin: 4; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    text: `[${line.index + 1}]${line.modelData.active ? "*" : line.modelData.minimized ? "_" : " "} ${line.modelData.title}`
                    elide: Text.ElideRight
                    color: hover.hovered ? "black" : root.green
                    font.family: root.mono
                    font.pixelSize: 12
                }
                Image {
                    id: shot
                    anchors { right: kill.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                    width: 90; height: 56
                    source: root.previews.thumbFor(line.modelData) || root.previews.appIcon
                    fillMode: Image.PreserveAspectFit
                    cache: false
                    smooth: true
                }
                Text {
                    id: kill
                    anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                    text: "[x]"
                    color: hover.hovered ? "black" : root.green
                    font.family: root.mono
                    font.pixelSize: 12
                    MouseArea { anchors { fill: parent; margins: -4 } onClicked: root.previews.close(line.modelData) }
                }
            }
        }
    }
}
