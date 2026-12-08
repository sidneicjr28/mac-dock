import QtQuick
import QtQuick.Controls.Fusion

TextField {
    implicitHeight: 26
    font.pixelSize: Theme.fontSize
    color: Theme.text
    placeholderTextColor: Theme.secondary
    selectionColor: Theme.accent
    selectedTextColor: "white"
    leftPadding: 8
    background: Rectangle {
        radius: 6
        color: Theme.control
        border.width: parent.activeFocus ? 2 : 1
        border.color: parent.activeFocus ? Theme.accent : Theme.controlBorder
    }
}
