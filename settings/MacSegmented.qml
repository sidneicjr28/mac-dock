import QtQuick

// macOS segmented control. options: [{ text, value }].
Rectangle {
    id: seg
    property var options: []
    property var value
    signal activated(var value)
    implicitWidth: row.implicitWidth + 4
    implicitHeight: 26
    radius: 7
    color: Theme.dark ? "#2c2c2e" : "#e3e3e6"
    border.color: Theme.controlBorder

    Row {
        id: row
        anchors.centerIn: parent
        Repeater {
            model: seg.options
            Rectangle {
                required property var modelData
                readonly property bool selected: modelData.value === seg.value
                width: Math.max(64, label.implicitWidth + 24)
                height: seg.height - 4
                radius: 5
                color: selected ? Theme.selectedSegment : "transparent"
                border.color: selected && !Theme.dark ? Qt.rgba(0, 0, 0, 0.1) : "transparent"
                Text {
                    id: label
                    anchors.centerIn: parent
                    text: modelData.text
                    color: Theme.text
                    font.pixelSize: Theme.fontSize
                }
                MouseArea { anchors.fill: parent; onClicked: seg.activated(modelData.value) }
            }
        }
    }
}
