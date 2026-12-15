import QtQuick

// CRT: black glass, phosphor-green frame and faint scanlines.
Item {
    id: root
    required property var dock
    readonly property color phosphor: dock.config.dotColor

    Rectangle {
        anchors.fill: parent
        radius: root.dock.cornerRadius
        color: Qt.rgba(0, 0, 0, root.dock.config.bgOpacity)
        border.width: 1
        border.color: root.phosphor
        clip: true

        Column {
            anchors.fill: parent
            spacing: 2
            Repeater {
                model: Math.ceil(root.height / 3)
                Rectangle { width: root.width; height: 1; color: Qt.rgba(0.2, 1, 0.4, 0.05) }
            }
        }
    }
}
