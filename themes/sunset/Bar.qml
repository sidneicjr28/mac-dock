import QtQuick

// Warm gradient along the dock, with a soft highlight on the edge away from the screen.
Item {
    id: root
    required property var dock

    Rectangle {
        anchors.fill: parent
        radius: root.dock.cornerRadius
        opacity: root.dock.config.bgOpacity
        gradient: Gradient {
            orientation: root.dock.vertical ? Gradient.Vertical : Gradient.Horizontal
            GradientStop { position: 0.0; color: "#ff7e5f" }
            GradientStop { position: 0.5; color: "#feb47b" }
            GradientStop { position: 1.0; color: "#d65db1" }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: root.dock.cornerRadius
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 0.9, 0.8, 0.45)
    }
}
