import QtQuick
import QtQuick.Layouts

// One row of a Card: title (and optional hint) on the left, controls on the right.
// `stretch` lets a control (a slider) take the free width instead of hugging the right edge.
Item {
    id: row
    property alias label: caption.text
    property string hint: ""
    property bool stretch: false
    property int labelWidth: 200
    default property alias controls: trailing.data
    // Opt-in: the whole row reacts to clicks (controls on it still take their own).
    property bool clickable: false
    property bool highlighted: false
    signal clicked()
    readonly property bool first: !parent || parent.children[0] === row

    Layout.fillWidth: true
    implicitHeight: Math.max(40, texts.implicitHeight + 18, trailing.implicitHeight + 14)
    opacity: enabled ? 1 : 0.4

    Rectangle {
        anchors { fill: parent; margins: 3 }
        radius: 7
        visible: row.highlighted || (row.clickable && rowArea.containsMouse)
        color: row.highlighted ? Qt.alpha(Theme.accent, 0.18) : Theme.hover
    }
    MouseArea {
        id: rowArea
        anchors.fill: parent
        enabled: row.clickable
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: row.clicked()
    }

    Rectangle {
        visible: !row.first
        anchors { top: parent.top; left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12 }
        height: 1
        color: Theme.divider
    }

    ColumnLayout {
        id: texts
        anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
        // Sliders get a fixed label column; otherwise the text takes whatever the controls leave.
        width: row.stretch ? row.labelWidth : Math.max(120, row.width - 40 - trailing.implicitWidth)
        spacing: 1
        Text { id: caption; color: Theme.text; font.pixelSize: Theme.fontSize; Layout.fillWidth: true; wrapMode: Text.WordWrap }
        Text {
            visible: !!row.hint
            text: row.hint
            color: Theme.secondary
            font.pixelSize: Theme.smallFontSize
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }
    }

    RowLayout {
        id: trailing
        anchors { left: texts.right; leftMargin: 12; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        spacing: 8
        Item { Layout.fillWidth: true; visible: !row.stretch }
    }
}
