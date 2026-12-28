import QtQuick
import "ShelfSlots.js" as Slots

Item {
    id: shelf
    property bool second: false
    visible: second ? backend.decorations.showShelf2 : backend.decorations.showShelf1
    readonly property point position: second ? backend.secondShelfPosition : backend.shelfPosition
    // Preserve the original default layout with a fixed top inset.
    readonly property real travel: Math.max(0, parent.height - height)
    readonly property real inset: second ? 0 : Math.min(travel, width * 49.2 / 290)
    height: width * 14 / 290
    // Keep 0–100 unchanged. Spread the extra travel over the space to the window edge.
    readonly property real horizontalTravel: parent.width - width
    x: position.x <= 100 ? horizontalTravel * position.x / 100
        : horizontalTravel + Math.min(horizontalTravel / 5, parent.rightSpace) * (position.x - 100) / 20
    y: inset + (travel - inset) * position.y / 100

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
