import QtQuick

// Replaces the dock's bar background. Fills the bar; `dock` is the dock (see docs/THEMES.md).
Item {
    id: root
    required property var dock
    readonly property color neon: "#7f5af0"

    Rectangle {
        anchors.fill: parent
        radius: root.dock.cornerRadius
        color: {
            const c = Qt.color(root.dock.config.bgColor)
            return Qt.rgba(c.r, c.g, c.b, root.dock.config.bgOpacity)
        }
        border.width: 1.5
        border.color: root.neon
    }
    // Soft outer glow, brighter while the pointer is over the dock.
    Rectangle {
        anchors { fill: parent; margins: -3 }
        radius: root.dock.cornerRadius + 3
        color: "transparent"
        border.width: 3
        border.color: Qt.rgba(0.5, 0.35, 0.94, root.dock.hovering ? 0.35 : 0.15)
        Behavior on border.color { ColorAnimation { duration: 200 } }
    }
}
