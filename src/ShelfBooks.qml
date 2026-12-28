import QtQuick

Image {
    required property DictionaryShelf shelf
    source: visible ? "qrc:/icons/shelf-books.svg" : ""
    sourceSize: Qt.size(165, 123)
    height: Math.min(shelf.boardTop, shelf.width * 82 / 290 * backend.bookSize / 100)
    width: height * 110 / 82
    x: shelf.slotCenter(backend.bookSlot, width) - width / 2
    y: shelf.boardTop - height
    Accessible.ignored: true
}
