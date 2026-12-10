/*
 * Ochre Rack — KSplash, geometric edition.
 * No text and no images: the wallpaper's ring disc, drawn live. The amber arc turns,
 * a second arc counter-rotates, the hub breathes, and twelve squares fill with the
 * real KSplash stage.
 */
import QtQuick

Item {
    id: root
    property int stage
    readonly property real progress: Math.min(1, stage / 6)
    readonly property real u: Math.min(width, height * 16 / 9) / (16 / 9)   // composition unit = screen height
    readonly property real cx: width / 2
    readonly property real cy: height / 2
    readonly property real rad: 0.30 * u
    readonly property real hair: Math.max(1, u / 1080)

    // field: warm charcoal, lifted around the disc
    Canvas {
        anchors.fill: parent
        onPaint: {
            var c = getContext("2d")
            var g = c.createRadialGradient(root.cx, root.cy, 0, root.cx, root.cy, Math.max(width, height) * 0.62)
            g.addColorStop(0, "#2b231d"); g.addColorStop(1, "#0f0c0a")
            c.fillStyle = g; c.fillRect(0, 0, width, height)
            c.fillStyle = Qt.rgba(0.48, 0.43, 0.39, 0.18)               // horizon hairline
            c.fillRect(0, root.cy - root.hair / 2, width, root.hair)
        }
    }

    // everything else fades in together
    Item {
        id: stageItem
        anchors.fill: parent
        opacity: 0
        Component.onCompleted: opacity = 1
        Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }

        // disc face, rings and rim ticks
        Canvas {
            id: rings
            x: root.cx - root.rad * 1.12; y: root.cy - root.rad * 1.12
            width: root.rad * 2.24; height: width
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { from: 0.78; to: 1; duration: 1800; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1; to: 0.78; duration: 1800; easing.type: Easing.InOutSine }
            }
            onPaint: {
                var c = getContext("2d"), m = width / 2, R = root.rad
                c.fillStyle = Qt.rgba(0.18, 0.15, 0.12, 0.6)
                c.beginPath(); c.arc(m, m, R, 0, 2 * Math.PI); c.fill()
                c.lineWidth = root.hair
                for (var i = 3; i <= 10; i++) {
                    c.strokeStyle = i === 10 ? Qt.rgba(0.64, 0.59, 0.58, 0.35)
                                             : Qt.rgba(0.48, 0.43, 0.39, i % 5 ? 0.16 : 0.32)
                    c.beginPath(); c.arc(m, m, R * i / 10, 0, 2 * Math.PI); c.stroke()
                }
                for (var d = 0; d < 360; d += 6) {
                    var t = d * Math.PI / 180, long = d % 30 === 0
                    var r0 = R * 1.035, r1 = R * (long ? 1.075 : 1.05)
                    c.strokeStyle = Qt.rgba(0.48, 0.43, 0.39, long ? 0.42 : 0.2)
                    c.beginPath(); c.moveTo(m + r0 * Math.cos(t), m + r0 * Math.sin(t))
                    c.lineTo(m + r1 * Math.cos(t), m + r1 * Math.sin(t)); c.stroke()
                }
            }
        }

        // arc painter: one lit segment of a ring, with a soft glow
        component Arc: Canvas {
            property real radius
            property real span: 62
            property color tint: "#e8b24c"
            property real weight: 0.004
            property real glow: 1
            x: root.cx - radius - 0.02 * root.u; y: root.cy - radius - 0.02 * root.u
            width: 2 * (radius + 0.02 * root.u); height: width
            onPaint: {
                var c = getContext("2d"), m = width / 2, a1 = -Math.PI / 2, a0 = a1 - span * Math.PI / 180
                c.lineCap = "butt"
                if (glow > 0) {
                    for (var i = 4; i >= 1; i--) {
                        c.strokeStyle = Qt.rgba(tint.r, tint.g, tint.b, 0.07 * glow)
                        c.lineWidth = root.u * (weight + 0.004 * i)
                        c.beginPath(); c.arc(m, m, radius, a0, a1); c.stroke()
                    }
                }
                c.strokeStyle = tint; c.lineWidth = root.u * weight
                c.beginPath(); c.arc(m, m, radius, a0, a1); c.stroke()
            }
        }

        Arc {
            radius: root.rad * 0.8
            RotationAnimator on rotation { from: 0; to: 360; duration: 2600; loops: Animation.Infinite }
        }
        Arc {
            radius: root.rad * 0.6; span: 38; weight: 0.0022; glow: 0
            tint: Qt.rgba(0.72, 0.54, 0.23, 0.7)
            RotationAnimator on rotation { from: 360; to: 0; duration: 4100; loops: Animation.Infinite }
        }

        // hub: sepia disc with a dark bore
        Rectangle {
            id: hub
            readonly property real r: 0.065 * root.u
            width: 2 * r; height: width; radius: r
            x: root.cx - r; y: root.cy - r
            border.width: root.hair; border.color: "#0b0907"
            gradient: Gradient {
                GradientStop { position: 0; color: "#a07838" }
                GradientStop { position: 1; color: "#3e3022" }
            }
            SequentialAnimation on scale {
                loops: Animation.Infinite
                NumberAnimation { from: 1; to: 1.04; duration: 900; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.04; to: 1; duration: 900; easing.type: Easing.InOutSine }
            }
            Rectangle {
                readonly property real r: 0.011 * root.u
                width: 2 * r; height: width; radius: r; anchors.centerIn: parent; color: "#0b0907"
            }
        }

        // twelve squares under the disc, filled by the real stage
        Row {
            id: meter
            readonly property real sq: 0.014 * root.u
            spacing: 0.011 * root.u
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.cy + root.rad * 1.14 + 0.025 * root.u
            Repeater {
                model: 12
                Rectangle {
                    readonly property bool lit: index < Math.round(root.progress * 12)
                    readonly property bool head: lit && index === Math.round(root.progress * 12) - 1
                    width: meter.sq; height: meter.sq
                    color: lit ? Qt.tint("#e8b24c", Qt.rgba(0.54, 0.39, 0.16, index / 22)) : "transparent"
                    border.width: lit ? 0 : root.hair
                    border.color: Qt.rgba(0.48, 0.43, 0.39, 0.45)
                    Behavior on color { ColorAnimation { duration: 240 } }
                    SequentialAnimation on opacity {
                        running: head; loops: Animation.Infinite
                        NumberAnimation { to: 0.45; duration: 420 }
                        NumberAnimation { to: 1; duration: 420 }
                    }
                }
            }
        }
    }
}
