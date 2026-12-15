import Quickshell
import QtQuick
import QtQuick.Layouts

// Themes: switch, save the current look (over the theme or as a new one), revert, import, delete.
SettingsPage {
    id: page
    required property var themes     // ThemeStore
    readonly property var active: themes.active

    // A preview only lasts while the page is on screen.
    onVisibleChanged: if (!visible) themes.cancelPreview()
    Component.onDestruction: themes.cancelPreview()

    SectionTitle { text: "Current theme"; Layout.topMargin: 4 }
    Card {
        SettingRow {
            visible: page.themes.previewing
            highlighted: true
            label: `Previewing ${page.active.name}`
            hint: `Shown on the Dock until you apply it. Cancel, leaving this page or closing Settings `
                + `goes back to ${page.themes.committed?.theme.name ?? ""}.`
            MacButton { text: "Cancel"; onClicked: page.themes.cancelPreview() }
            MacButton { text: "Apply"; primary: true; onClicked: page.themes.commitPreview() }
        }
        SettingRow {
            visible: !page.themes.previewing
            label: page.active.name + (page.themes.modified ? " — modified" : "")
            hint: page.themes.modified
                ? "Your settings differ from this theme. Save them, or revert to the theme."
                : page.active.description || "Settings match this theme."
            MacButton {
                text: "Revert"
                enabled: page.themes.modified
                onClicked: page.themes.revert()
            }
            MacButton {
                text: "Save"
                primary: true
                visible: !page.themes.activeReadOnly
                enabled: page.themes.modified && !page.themes.busy
                onClicked: page.themes.saveCurrent()
            }
        }
        SettingRow {
            visible: !page.themes.previewing
            label: "Save as new theme"
            hint: "Keeps the current look under a new name; the theme it came from stays as it was"
            MacField {
                id: newName
                Layout.preferredWidth: 160
                placeholderText: "Theme name"
                onAccepted: saveAs.clicked()
            }
            MacButton {
                id: saveAs
                text: "Save"
                enabled: newName.text.trim() !== "" && !page.themes.busy
                onClicked: {
                    page.themes.saveAs(newName.text)
                    newName.text = ""
                }
            }
        }
    }

    SectionTitle { text: "Themes" }
    Card {
        Repeater {
            model: page.themes.all
            SettingRow {
                id: row
                required property var modelData
                readonly property string inUseId: page.themes.committed?.theme.id ?? page.active.id
                readonly property bool inUse: modelData.id === inUseId
                readonly property bool previewed: page.themes.previewId === modelData.id
                label: modelData.name
                hint: [modelData.author && `by ${modelData.author}`, modelData.description,
                       Object.keys(modelData.components ?? {}).length ? "custom layout" : ""]
                      .filter(Boolean).join(" · ")
                clickable: !page.themes.busy
                highlighted: previewed
                onClicked: page.themes.preview(modelData.id)

                Text {
                    visible: row.inUse
                    text: "✓ In use"
                    color: Theme.accent
                    font.pixelSize: Theme.smallFontSize
                }
                MacButton {
                    visible: row.previewed
                    text: "Apply"
                    primary: true
                    onClicked: page.themes.commitPreview()
                }
                MacButton {
                    visible: row.inUse && !page.themes.previewing && page.themes.modified
                    text: "Reapply"
                    onClicked: page.themes.revert()
                }
                MacIconButton {
                    visible: !row.modelData.builtin
                    glyph: "⇪"
                    onClicked: page.themes.exportTo(row.modelData.id, Quickshell.env("HOME"),
                                                    path => page.status = `Exported to ${path}`)
                }
                MacIconButton {
                    visible: !row.modelData.builtin && !row.modelData.bundled
                    glyph: "✕"
                    onClicked: {
                        page.themes.cancelPreview()
                        page.themes.remove(row.modelData.id)
                    }
                }
            }
        }
    }
    Text {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        text: "Click a theme to preview it on the Dock; Apply keeps it. Default always restores the standard look. "
            + `Applying a theme over unsaved changes keeps them as "${page.themes.autosaveName}".`
        color: Theme.secondary
        font.pixelSize: Theme.smallFontSize
        wrapMode: Text.WordWrap
    }

    property string status: ""

    SectionTitle { text: "Install" }
    Card {
        SettingRow {
            label: "Import theme"
            hint: "A theme.json file, or a folder holding one"
            MacField {
                id: importPath
                Layout.preferredWidth: 220
                placeholderText: "~/Downloads/my-theme"
                onAccepted: importButton.clicked()
            }
            MacButton {
                id: importButton
                text: "Import"
                enabled: importPath.text.trim() !== "" && !page.themes.busy
                onClicked: {
                    page.themes.importFrom(importPath.text.replace(/^~/, Quickshell.env("HOME")))
                    importPath.text = ""
                }
            }
        }
        SettingRow {
            label: "Themes folder"
            hint: "Theme authors: see docs/THEMES.md. After editing a theme there, run\nqs -p <dock folder> ipc call dock reloadTheme"
            MacButton { text: "Open"; onClicked: Qt.openUrlExternally("file://" + page.themes.themesDir) }
            MacButton { text: "Reload"; onClicked: page.themes.reload() }
        }
    }
    Text {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        visible: text !== ""
        text: page.themes.lastError || page.status
        color: page.themes.lastError ? "#ff453a" : Theme.secondary
        font.pixelSize: Theme.smallFontSize
        wrapMode: Text.WordWrap
    }
}
