import Quickshell
import QtQuick
import QtQuick.Layouts

SettingsPage {
    id: page
    required property var config     // Config.values

    SectionTitle { text: "Size"; Layout.topMargin: 4 }
    Card {
        SliderSetting { config: page.config; key: "iconSize"; label: "Icon size"; from: 24; to: 96; stepSize: 1 }
        SliderSetting { config: page.config; key: "magnification"; label: "Magnification"; from: 1; to: 2.5; stepSize: 0.05; decimals: 2 }
        SliderSetting { config: page.config; key: "padding"; label: "Dock padding"; from: 2; to: 24; stepSize: 1 }
        SliderSetting { config: page.config; key: "spacing"; label: "Icon spacing"; from: 0; to: 24; stepSize: 1 }
        SliderSetting { config: page.config; key: "cornerRadius"; label: "Corner radius"; from: 0; to: 40; stepSize: 1 }
        SwitchSetting { config: page.config; key: "autoScale"; label: "Auto-scale per screen"; hint: "Shrinks the dock on low-resolution screens" }
    }

    SectionTitle { text: "Position" }
    Card {
        ChoiceSetting {
            config: page.config; key: "position"; label: "Position on screen"; segmented: true
            options: [
                { text: "Left", value: "left" },
                { text: "Bottom", value: "bottom" },
                { text: "Right", value: "right" },
                { text: "Top", value: "top" }
            ]
        }
        ChoiceSetting {
            config: page.config; key: "screen"; label: "Show on"
            options: [{ text: "All screens", value: "" }].concat(Quickshell.screens.map(s => ({
                text: s.model ? `${s.name} — ${s.model}` : s.name, value: s.name })))
        }
        SliderSetting { config: page.config; key: "margin"; label: "Distance from edge"; from: 0; to: 40; stepSize: 1 }
        SliderSetting {
            config: page.config; key: "edgePadding"; label: "Screen edge padding"; from: 0; to: 200; stepSize: 1
            hint: "Gap to the screen sides when the dock is full"
        }
    }

    SectionTitle { text: "Behavior" }
    Card {
        SwitchSetting { config: page.config; key: "autoHide"; label: "Automatically hide and show the Dock"; hint: "Point at the screen edge to show it" }
        SwitchSetting { config: page.config; key: "showDots"; label: "Show indicators for open apps" }
        SwitchSetting { config: page.config; key: "showPreviews"; label: "Show window previews on hover" }
        SwitchSetting { config: page.config; key: "showRunning"; label: "Show open apps that aren't pinned" }
        SwitchSetting { config: page.config; key: "showFrequent"; label: "Show frequent apps"; hint: "Most opened unpinned apps, after a separator" }
        SliderSetting { config: page.config; key: "frequentCount"; label: "Number of frequent apps"; from: 1; to: 10; stepSize: 1; enabled: page.config.showFrequent }
    }
}
