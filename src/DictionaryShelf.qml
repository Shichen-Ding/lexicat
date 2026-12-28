import QtQuick
import "ShelfSlots.js" as Slots

Item {
    id: shelf
    property bool second: false
    visible: second ? backend.decorations.showShelf2 : backend.decorations.showShelf1
    readonly property point position: second ? backend.secondShelfPosition : backend.shelfPosition
    height: width * 14 / 290

    // Interpret saved percentages on the original desktop canvas, in mascot units.
    // The last 20% moves the shelf's left edge over Lexicat's left edge.
    readonly property real referenceWidth: 997
    readonly property real referenceHeight: 450
    readonly property real referenceCatX: (referenceWidth - 155) * backend.mascotPosition / 100
    readonly property real referenceX: (referenceWidth - 290) * Math.min(position.x, 100) / 100
        + (290 - 155) * Math.max(0, position.x - 100) / 20
    readonly property real inset: second ? 0 : 49.2
    readonly property real rise: 14 + (referenceHeight - 14 - inset) * (100 - position.y) / 100
    x: Math.max(0, Math.min(parent.sceneWidth - width,
        parent.mascotLeft + (referenceX - referenceCatX) * parent.mascotScale))
    y: Math.max(0, parent.height - rise * parent.mascotScale)

    // The painted board starts at (10, 2) in the 290 × 14 SVG.
    readonly property real boardTop: y + height * 2 / 14
    readonly property real boardBottom: y + height * 11 / 14
    readonly property real spaceBelow: Math.max(0, parent.height + parent.anchors.bottomMargin - boardBottom)
    readonly property real boardWidth: width * 270 / 290
    required property bool expanded
    readonly property real artScale: width * (expanded ? 0.8 : 1) / 290
    readonly property real pitch: boardWidth / backend.shelfSlots
    function slotCenter(index, itemWidth, targeting = false) {
        const count = expanded || targeting || index >= 8 ? backend.shelfSlots : 4
        const span = boardWidth - Math.max(itemWidth, boardWidth / count)
        return x + width / 2 + span * (Slots.column(index) / (count - 1) - 0.5)
    }

    Image {
        objectName: shelf.second ? "secondShelfBoard" : "shelfBoard"
        anchors.fill: parent
        source: "qrc:/icons/shelf.svg"
        opacity: 0.28
        Accessible.ignored: true
    }
}
