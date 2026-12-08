import QtQuick

// Small borderless glyph button (list row actions).
Rectangle {
    id: button
    property alias glyph: label.text
    signal clicked()
    implicitWidth: 24
    implicitHeight: 24
    radius: 5
    color: area.containsMouse && enabled ? Theme.hover : "transparent"
    opacity: enabled ? 1 : 0.3

    Text { id: label; anchors.centerIn: parent; color: Theme.secondary; font.pixelSize: Theme.fontSize }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: button.clicked() }
}
