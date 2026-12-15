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
    screen: ""            // output name; empty = every screen
}

