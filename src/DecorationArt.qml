import QtQuick

Image {
    required property string kind
    readonly property bool hanging: kind === "moon"
    readonly property int designWidth: ({book: 110, moon: 96, trophy: 80, clock: 100, vase: 60, pumpkin: 110})[kind]
    readonly property int designHeight: ({book: 82, moon: 80, trophy: 100, clock: 102, vase: 131, pumpkin: 100})[kind]
    readonly property int percent: backend.decorations[kind + "Size"]
    readonly property int alphaPercent: backend.decorations[kind + "Opacity"]
    readonly property int clockColor: backend.decorations.clockColor
    source: !visible ? "" : kind === "clock" ? backend.clockArtwork(clockColor)
        : "qrc:/icons/shelf-" + (kind === "book" ? "books" : kind) + ".svg"
    sourceSize: Qt.size(designWidth * 1.5, designHeight * 1.5)
    Accessible.ignored: true
}
