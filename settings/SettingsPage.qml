import QtQuick
import QtQuick.Controls.Fusion
import QtQuick.Layouts

// Scrolling page body: section titles and Cards in one column.
ScrollView {
    id: page
    default property alias content: column.data
    contentWidth: availableWidth
    clip: true
    bottomPadding: 20

    ColumnLayout {
        id: column
        x: 20
        width: page.availableWidth - 40
        spacing: 6
    }
}
