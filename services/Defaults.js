.pragma library

// Default settings: used for a fresh config.json and by Settings → Restore Defaults.
var values = {
    pinned: ["org.kde.dolphin", "firefox", "org.kde.konsole", "|", "systemsettings"],
    iconSize: 48,
    magnification: 1.75,
    padding: 8,
    spacing: 6,
    margin: 6,
    edgePadding: 16,
    cornerRadius: 22,
    autoScale: true,
    bgColor: "#000000",
    bgOpacity: 0,
    blur: true,
    blurStrength: 4,
    rimOpacity: 1,
    glassStyle: "liquid", // liquid | classic
    showRunning: true,
    showDots: true,
    showPreviews: true,
    showFrequent: false,
    frequentCount: 3,
    position: "bottom",   // bottom | left | right | top
    autoHide: false,
    screen: "",           // output name; empty = every screen
    dotColor: "#ffffff",
    previewLayout: "auto",        // auto (along the dock) | row | column | grid | list
    previewCardWidth: 220,
    previewCardHeight: 170,
    previewColumns: 3,            // grid only
    previewRadius: 14,
    previewBgColor: "#1f1f24",
    previewBgOpacity: 0.92,
    previewTextColor: "#f2f2f2",
    previewShowHeader: true,
    previewShowTitles: true,
    theme: "default"      // id of the active theme, see ThemeStore
}

// The settings a theme sets; everything else (pinned apps, placement, behavior) stays the user's.
var themeKeys = [
    "iconSize", "magnification", "padding", "spacing", "cornerRadius",
    "bgColor", "bgOpacity", "blur", "blurStrength", "rimOpacity", "glassStyle", "dotColor",
    "previewLayout", "previewCardWidth", "previewCardHeight", "previewColumns", "previewRadius",
    "previewBgColor", "previewBgOpacity", "previewTextColor", "previewShowHeader", "previewShowTitles"
]

// A theme's settings: the defaults overlaid with the known, same-typed keys of `src`.
function themeValues(src) {
    var out = {}
    for (var i = 0; i < themeKeys.length; i++) {
        var k = themeKeys[i]
        out[k] = src && src[k] !== undefined && typeof src[k] === typeof values[k] ? src[k] : values[k]
    }
    return out
}

