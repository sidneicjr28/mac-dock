import QtQuick

// Two northern-lights gradients cross-fading. Animates only while the pointer is on the dock,
// so an idle dock doesn't redraw every frame.
Item {
    id: root
    required property var dock
    readonly property int orientation: dock.vertical ? Gradient.Vertical : Gradient.Horizontal

    Item {
        anchors.fill: parent
        opacity: root.dock.config.bgOpacity

        Rectangle {
            anchors.fill: parent
            radius: root.dock.cornerRadius
            gradient: Gradient {
                orientation: root.orientation
                GradientStop { position: 0.0; color: "#5f2eea" }
                GradientStop { position: 0.55; color: "#00c2a8" }
                GradientStop { position: 1.0; color: "#3ddc84" }
            }
        }
        Rectangle {
            id: second
            anchors.fill: parent
            radius: root.dock.cornerRadius
            opacity: 0
            gradient: Gradient {
                orientation: root.orientation
                GradientStop { position: 0.0; color: "#3ddc84" }
                GradientStop { position: 0.45; color: "#7f5af0" }
                GradientStop { position: 1.0; color: "#00c2a8" }
            }
            SequentialAnimation on opacity {
                running: root.dock.hovering
                loops: Animation.Infinite
                NumberAnimation { to: 1; duration: 2400; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: 2400; easing.type: Easing.InOutSine }
            }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: root.dock.cornerRadius
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.3)
    }
}
