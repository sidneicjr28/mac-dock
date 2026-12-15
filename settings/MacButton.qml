import QtQuick
import QtQuick.Controls.Fusion

Button {
    id: button
    property bool primary: false
    implicitHeight: 26
    leftPadding: 14
    rightPadding: 14
    font.pixelSize: Theme.fontSize
    opacity: enabled ? 1 : 0.45

    contentItem: Text {
        text: button.text
        font: button.font
        color: button.primary ? "white" : Theme.text
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    background: Rectangle {
        radius: 6
        color: button.primary ? Theme.accent : Theme.control
        border.color: button.primary ? "transparent" : Theme.controlBorder
        opacity: button.down ? 0.7 : 1
    }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
}
