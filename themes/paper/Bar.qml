import QtQuick

// Matte sheet: flat fill, hairline border and a slightly darker lip on the screen-edge side.
Item {
    id: root
    required property var dock
    readonly property string edge: dock.edge

    Rectangle {
        anchors.fill: parent
        radius: root.dock.cornerRadius
        color: {
            const c = Qt.color(root.dock.config.bgColor)
            return Qt.rgba(c.r, c.g, c.b, root.dock.config.bgOpacity)
        }
        border.width: 1
        border.color: "#d8cfc0"
    }
    Rectangle {
        // The lip: a 2px band along the side that faces the screen edge.
        readonly property real inset: root.dock.cornerRadius
        x: root.edge === "right" ? parent.width - 3 : root.edge === "left" ? 1 : inset
        y: root.edge === "bottom" ? parent.height - 3 : root.edge === "top" ? 1 : inset
        width: root.dock.vertical ? 2 : parent.width - 2 * inset
        height: root.dock.vertical ? parent.height - 2 * inset : 2
        color: "#e3d9c8"
    }
}
