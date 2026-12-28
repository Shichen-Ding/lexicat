.pragma library

// IDs 0–3 and 4–7 are saved in existing profiles. Append the two new end slots.
function id(row, column) {
    return column === 4 ? 8 + row : row * 4 + column
}

function upper(slot) {
    return slot === 9 || (slot >= 4 && slot < 8)
}

function column(slot) {
    return slot >= 8 ? 4 : slot % 4
}
