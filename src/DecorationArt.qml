import QtQuick

Image {
    id: art
    readonly property bool spinning: visible && !!Window.window?.fanMotion
    readonly property bool powered: visible && !!Window.window?.fanRunning
    required property string kind
    readonly property bool hanging: kind === "moon" || kind === "charm"
    readonly property int designWidth: ({book: 110, moon: 96, trophy: 80, clock: 100, vase: 60, pumpkin: 110, stack: 124, figure: 110, charm: 80, pinwheel: 100, fan: 110})[kind]
    readonly property int designHeight: ({book: 82, moon: 80, trophy: 100, clock: 102, vase: 131, pumpkin: 100, stack: 100, figure: 121, charm: 135, pinwheel: 133, fan: 126})[kind]
    readonly property int percent: backend.decorations[kind + "Size"]
    readonly property int alphaPercent: backend.decorations[kind + "Opacity"]
    readonly property int clockColor: backend.decorations.clockColor
    source: !visible ? "" : kind === "charm" ? backend.charmArtwork(theme.accent)
        : kind === "fan" ? backend.fanArtwork(theme.accent, false)
        : kind === "clock" ? backend.clockArtwork(clockColor)
        : "qrc:/icons/shelf-" + (kind === "book" ? "books" : kind) + ".svg"
    sourceSize: Qt.size(designWidth * 1.5, designHeight * 1.5)
    Accessible.ignored: true

    transform: Scale {
        origin.x: art.width / 2
        xScale: art.kind === "fan" && backend.decorations.fanRight ? -1 : 1
    }

    // Rotate in the plane of the blades before projecting the face onto the case.
    Loader {
        active: art.visible && art.kind === "fan"
        x: art.width * 8 / 110
        y: -art.height / 126
        width: art.width * 100 / 110
        height: width
        transform: Scale { xScale: 0.64 }
        sourceComponent: Item {
            Image {
                objectName: "fanRotor"
                anchors.fill: parent
                sourceSize: Qt.size(150, 150)
                source: "qrc:/icons/fan-rotor.svg"
                RotationAnimation on rotation {
                    running: art.spinning
                    from: 0; to: 360; duration: 540
                    loops: Animation.Infinite
                }
            }
            Image {
                anchors.fill: parent
                sourceSize: Qt.size(150, 150)
                source: backend.fanArtwork(theme.accent, true)
            }
            Rectangle {
                visible: art.powered
                anchors.centerIn: parent
                width: parent.width * 0.095
                height: width
                radius: width / 2
                color: theme.accentForeground
            }
        }
    }

    // The rotor's centre is the pin at (50, 48) in the 100 × 133 stand.
    Loader {
        objectName: "rotorLoader"
        active: visible && kind === "pinwheel"
        width: parent.width
        height: parent.height * 96 / 133
        sourceComponent: Image {
            source: "qrc:/icons/shelf-pinwheel-rotor.svg"
            sourceSize: Qt.size(150, 144)
            transformOrigin: Item.Center
            RotationAnimation on rotation {
                running: art.spinning
                from: 0; to: 360; duration: 2200
                loops: Animation.Infinite
            }
            Accessible.ignored: true
        }
    }
}
