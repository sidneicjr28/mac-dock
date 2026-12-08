import QtQuick
import QtQuick.Layouts

// Grouped box of SettingRows, which draw hairline dividers between themselves.
Rectangle {
    default property alias rows: column.data
    Layout.fillWidth: true
    implicitHeight: column.implicitHeight
    radius: 10
    color: Theme.card
    border.color: Theme.cardBorder

    ColumnLayout {
        id: column
        anchors { left: parent.left; right: parent.right; top: parent.top }
        spacing: 0
    }
}
