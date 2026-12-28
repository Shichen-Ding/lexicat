.pragma library

// Preserve saved IDs while traversing the boards in visual order.
const boardIds = [0, 1, 2, 3, 8, 4, 5, 6, 7, 9]

function id(index) {
    return index < boardIds.length ? boardIds[index] : index
}

function adjacent(slot, step, count) {
    const index = isFloor(slot) ? slot : boardIds.indexOf(slot)
    return id((index + step + count) % count)
}

function upper(slot) {
    return slot === 9 || (slot >= 4 && slot < 8)
}

function isFloor(slot) {
    return slot >= 10
}

function column(slot) {
    if (isFloor(slot)) return slot - 10
    return slot >= 8 ? 4 : slot % 4
}
