import QtQuick

Image {
    required property Item shelf
    source: visible ? "qrc:/icons/shelf-books.svg" : ""
    sourceSize: Qt.size(165, 123)
    opacity: backend.bookOpacity / 100
    readonly property real boardTop: shelf.y + shelf.height * 2 / 14
    height: Math.min(boardTop, shelf.width * 82 / 290 * backend.bookSize / 100)
    width: height * 110 / 82
    // The SVG board has 10 units of transparent padding on either side.
    readonly property real boardWidth: shelf.width * 270 / 290
    readonly property real span: boardWidth - Math.max(width, boardWidth / backend.shelfSlots)
    readonly property int column: backend.bookSlot % backend.shelfSlots
    x: shelf.x + (shelf.width - width) / 2 + span * (column / (backend.shelfSlots - 1) - 0.5)
    y: boardTop - height
    Accessible.ignored: true
}
