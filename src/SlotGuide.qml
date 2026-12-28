import QtQuick

Image {
    required property int slot
    required property Item board
    required property bool hanging
    width: Math.min(board.pitch, board.width * 64 / 290, hanging ? board.spaceBelow : board.boardTop)
    height: width
    x: board.slotCenter(slot, width, true) - width / 2
    y: hanging ? board.boardBottom : board.boardTop - height
    source: "qrc:/icons/shelf-slot.svg"
    Accessible.ignored: true
}
