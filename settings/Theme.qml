pragma Singleton
import Quickshell
import QtQuick

// macOS System Settings colours, light or dark following the Plasma colour scheme.
Singleton {
    readonly property SystemPalette pal: SystemPalette { colorGroup: SystemPalette.Active }
    readonly property bool dark: pal.window.hslLightness < 0.5

    readonly property color accent: pal.highlight
    readonly property color window: dark ? "#1e1e1e" : "#ececec"
    readonly property color sidebar: dark ? "#2a2a2a" : "#e2e2e2"
    readonly property color card: dark ? "#282828" : "#f7f7f7"
    readonly property color cardBorder: dark ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(0, 0, 0, 0.07)
    readonly property color divider: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color text: dark ? "#ececec" : "#1d1d1f"
    readonly property color secondary: dark ? "#98989d" : "#6e6e73"
    readonly property color control: dark ? "#3a3a3c" : "#ffffff"
    readonly property color controlBorder: dark ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.16)
    readonly property color selectedSegment: dark ? "#636366" : "#ffffff"
    readonly property color track: dark ? "#48484a" : "#d1d1d6"
    readonly property color hover: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.06)
    readonly property color menu: dark ? "#323234" : "#f6f6f6"

    readonly property int fontSize: 13
    readonly property int smallFontSize: 11
}
