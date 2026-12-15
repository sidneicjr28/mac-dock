import QtQuick

// Liquid-glass lighting drawn over the blurred bar (see shaders/liquidglass.frag).
// Same API as GlassRim: `strength` scales every alpha (0 = invisible).
ShaderEffect {
    property real radius: 0
    property real strength: 1
    property color tint: Qt.rgba(1, 1, 1, 0.03)
    property real lightAngle: -110   // degrees, screen coordinates (y down): up and slightly left

    readonly property size size: Qt.size(width, height)
    readonly property point light: Qt.point(Math.cos(lightAngle * Math.PI / 180),
                                            Math.sin(lightAngle * Math.PI / 180))

    fragmentShader: Qt.resolvedUrl("shaders/liquidglass.frag.qsb")
}
