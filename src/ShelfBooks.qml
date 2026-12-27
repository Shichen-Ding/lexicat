import QtQuick

Image {
    required property Item shelf
    source: visible ? "qrc:/icons/shelf-books.svg" : ""
    sourceSize: Qt.size(165, 123)
    opacity: backend.bookOpacity / 100
    readonly property real boardTop: shelf.y + shelf.height * 2 / 14
    height: Math.min(boardTop, shelf.width * 82 / 290 * backend.bookSize / 100)
    width: height * 110 / 82
    x: shelf.x + shelf.width * 17 / 290
    y: boardTop - height
    Accessible.ignored: true
}
