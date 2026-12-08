import QtQuick

// Hairline between list rows; anchored to the top of its row.
Rectangle {
    anchors { top: parent.top; left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12 }
    height: 1
    color: Theme.divider
}
