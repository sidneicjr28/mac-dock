import QtQuick
import QtQuick.Controls.Fusion

// macOS pop-up button. model: [{ text, value }].
ComboBox {
    id: combo
    textRole: "text"
    valueRole: "value"
    implicitHeight: 26
    font.pixelSize: Theme.fontSize

    contentItem: Text {
        leftPadding: 10
        rightPadding: 28
        text: combo.displayText
        font: combo.font
        color: Theme.text
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    indicator: Rectangle {
        x: combo.width - width - 3
        anchors.verticalCenter: parent.verticalCenter
        width: 18; height: 20; radius: 5
        color: Theme.accent
        Text { anchors.centerIn: parent; text: "⌄"; color: "white"; font.pixelSize: 12; anchors.verticalCenterOffset: -2 }
    }
    background: Rectangle {
        radius: 6
        color: Theme.control
        border.color: Theme.controlBorder
    }
    delegate: ItemDelegate {
        required property var modelData
        required property int index
        width: combo.popup.availableWidth
        height: 26
        highlighted: combo.highlightedIndex === index
        contentItem: Text {
            text: modelData.text
            font: combo.font
            color: highlighted ? "white" : Theme.text
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        background: Rectangle { radius: 5; color: highlighted ? Theme.accent : "transparent" }
    }
    popup.padding: 5
    popup.background: Rectangle { radius: 8; color: Theme.menu; border.color: Theme.controlBorder }
}
