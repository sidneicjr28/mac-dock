import QtQuick

Item {
    id: sw
    property bool checked: false
    signal toggled(bool checked)
    implicitWidth: 38
    implicitHeight: 22

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: sw.checked ? Theme.accent : Theme.track
        Behavior on color { ColorAnimation { duration: 150 } }

        Rectangle {
            width: parent.height - 4; height: width; radius: width / 2
            y: 2
            x: sw.checked ? parent.width - width - 2 : 2
            color: "white"
            border.color: Qt.rgba(0, 0, 0, 0.12)
            Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: sw.toggled(!sw.checked)
    }
}
