.pragma library

// IDs 0–3 and 4–7 are saved in existing profiles. Append the two new end slots.
function id(row, column) {
    if (row === 2) return 10 + column
    return column === 4 ? 8 + row : row * 4 + column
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
