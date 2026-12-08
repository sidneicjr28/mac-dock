import QtQuick
import QtQuick.Layouts

// Icon + name row used by the app lists; extra children (buttons) go on the right.
RowLayout {
    id: row
    property alias icon: image.source
    property alias text: name.text
    property alias textColor: name.color
    property int iconSize: 24
    default property alias trailing: tail.data
    spacing: 10

    Image {
        id: image
        visible: source != ""
        sourceSize: Qt.size(row.iconSize * 2, row.iconSize * 2)
        Layout.preferredWidth: row.iconSize
        Layout.preferredHeight: row.iconSize
        smooth: true
        mipmap: true
    }
    Text { id: name; Layout.fillWidth: true; elide: Text.ElideRight; color: Theme.text; font.pixelSize: Theme.fontSize }
    RowLayout { id: tail; spacing: 2 }
}
