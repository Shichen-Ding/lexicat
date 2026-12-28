import QtQuick

Image {
    required property DictionaryShelf shelf
    required property bool hanging
    readonly property int slot: hanging ? backend.moonSlot : backend.bookSlot
    readonly property int percent: hanging ? backend.moonSize : backend.bookSize
    readonly property real room: hanging ? shelf.spaceBelow : shelf.boardTop
    source: !visible ? "" : hanging ? "qrc:/icons/shelf-moon.svg" : "qrc:/icons/shelf-books.svg"
    sourceSize: hanging ? Qt.size(144, 120) : Qt.size(165, 123)
    height: Math.max(0, Math.min(room, shelf.width * (hanging ? 80 : 82) / 290 * percent / 100))
    width: height * (hanging ? 96 / 80 : 110 / 82)
    x: shelf.slotCenter(slot, width) - width / 2
    y: hanging ? shelf.boardBottom : shelf.boardTop - height
    Accessible.ignored: true
}
