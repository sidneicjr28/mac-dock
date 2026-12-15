import QtQuick

// Built-in bar background: tinted fill plus the glass edge (liquid or classic).
// A theme's "bar" component replaces it and gets the same `dock` (see docs/THEMES.md).
Item {
    id: root
    required property var dock

    Rectangle {
        anchors.fill: parent
        radius: root.dock.cornerRadius
        color: {
            const c = Qt.color(root.dock.config.bgColor)
            return Qt.rgba(c.r, c.g, c.b, root.dock.config.bgOpacity)
        }
    }

    LiquidGlass {
        anchors.fill: parent
        visible: root.dock.config.glassStyle === "liquid"
        radius: root.dock.cornerRadius
        strength: root.dock.config.rimOpacity
    }

    GlassRim {
        anchors.fill: parent
        visible: root.dock.config.glassStyle !== "liquid"
        radius: root.dock.cornerRadius
        strength: root.dock.config.rimOpacity
    }
}
