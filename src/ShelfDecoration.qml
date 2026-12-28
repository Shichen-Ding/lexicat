import QtQuick
import "ShelfSlots.js" as Slots

DecorationArt {
    required property Item shelf
    readonly property int slot: backend.decorations[kind + "Slot"]
    readonly property real room: hanging ? shelf.spaceBelow
        : Slots.isFloor(slot) ? Math.min(shelf.boardTop, shelf.pitch * designHeight / designWidth)
        : shelf.boardTop
    height: Math.max(0, Math.min(room, shelf.artScale * designHeight * percent / 100))
    width: height * designWidth / designHeight
    x: shelf.slotCenter(slot, width) - width / 2
    y: hanging ? shelf.boardBottom : shelf.boardTop - height
}
