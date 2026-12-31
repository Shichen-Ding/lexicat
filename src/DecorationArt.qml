import QtQuick

Image {
    id: art
    readonly property bool spinning: visible && (kind === "pinwheel" ? !!Window.window?.pinwheelMotion : !!Window.window?.fanMotion)
    readonly property bool powered: visible && !!Window.window?.fanRunning
    required property string kind
    readonly property bool hanging: !backend.canStandOnFloor(kind)
    readonly property int designWidth: ({book: 110, moon: 96, trophy: 80, clock: 100, vase: 60, pumpkin: 110, snowman: 100, egg: 100, bookworm: 100, stack: 124, figure: 110, charm: 80, pinwheel: 100, fan: 110, chest: 130})[kind]
    readonly property int designHeight: ({book: 82, moon: 80, trophy: 100, clock: 102, vase: 131, pumpkin: 100, snowman: 110, egg: 100, bookworm: 100, stack: 100, figure: 121, charm: 196, pinwheel: 133, fan: 126, chest: 100})[kind]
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

    function wiggleLeaves(enabled) {
        leaves.item?.wiggle(enabled)
    }

    // The stems pivot behind the stationary ceramic rim.
    Loader {
        id: leaves
        active: art.visible && art.kind === "vase"
        anchors.fill: parent
        z: -1
        sourceComponent: Image {
            objectName: "vaseLeaves"
            source: "qrc:/icons/shelf-leaves.svg"
            sourceSize: art.sourceSize
            Accessible.ignored: true
            function wiggle(enabled) {
                if (enabled) sway.restart()
                else { sway.stop(); pivot.angle = 0 }
            }
            transform: Rotation {
                id: pivot
                objectName: "leafPivot"
                origin.x: art.width / 2
                origin.y: art.height * 64 / 131
            }
            SequentialAnimation {
                id: sway
                NumberAnimation { target: pivot; property: "angle"; to: 12; duration: 90; easing.type: Easing.OutQuad }
                NumberAnimation { target: pivot; property: "angle"; to: -9; duration: 140; easing.type: Easing.InOutSine }
                NumberAnimation { target: pivot; property: "angle"; to: 5; duration: 125; easing.type: Easing.InOutSine }
                NumberAnimation { target: pivot; property: "angle"; to: -2; duration: 110; easing.type: Easing.InOutSine }
                NumberAnimation { target: pivot; property: "angle"; to: 0; duration: 95; easing.type: Easing.InOutSine }
            }
        }
    }

    Loader {
        active: art.visible && art.kind === "pumpkin" && backend.decorations.pumpkinLit
        anchors.fill: parent
        sourceComponent: Image {
            objectName: "pumpkinLight"
            source: "qrc:/icons/shelf-pumpkin-light.svg"
            sourceSize: art.sourceSize
            Accessible.ignored: true
        }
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
            rotation: Window.window?.pinwheelAngle ?? 0
            Accessible.ignored: true
        }
    }
}
