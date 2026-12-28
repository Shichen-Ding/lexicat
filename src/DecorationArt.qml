import QtQuick

Image {
    required property string kind
    readonly property bool hanging: kind === "moon" || kind === "charm"
    readonly property int designWidth: ({book: 110, moon: 96, trophy: 80, clock: 100, vase: 60, pumpkin: 110, stack: 124, figure: 110, charm: 80, pinwheel: 100})[kind]
    readonly property int designHeight: ({book: 82, moon: 80, trophy: 100, clock: 102, vase: 131, pumpkin: 100, stack: 100, figure: 121, charm: 135, pinwheel: 133})[kind]
    readonly property int percent: backend.decorations[kind + "Size"]
    readonly property int alphaPercent: backend.decorations[kind + "Opacity"]
    readonly property int clockColor: backend.decorations.clockColor
    source: !visible ? "" : kind === "charm" ? backend.charmArtwork(theme.accent)
        : kind === "clock" ? backend.clockArtwork(clockColor)
        : "qrc:/icons/shelf-" + (kind === "book" ? "books" : kind) + ".svg"
    sourceSize: Qt.size(designWidth * 1.5, designHeight * 1.5)
    Accessible.ignored: true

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
            Accessible.ignored: true
        }
    }
}
