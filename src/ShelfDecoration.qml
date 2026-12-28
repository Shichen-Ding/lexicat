import QtQuick

DecorationArt {
    required property DictionaryShelf shelf
    readonly property int slot: backend.decorations[kind + "Slot"]
    readonly property real room: hanging ? shelf.spaceBelow : shelf.boardTop
    height: Math.max(0, Math.min(room, shelf.width * (shelf.expanded ? 0.8 : 1) * designHeight / 290 * percent / 100))
    width: height * designWidth / designHeight
    x: shelf.slotCenter(slot, width) - width / 2
    y: hanging ? shelf.boardBottom : shelf.boardTop - height
}
