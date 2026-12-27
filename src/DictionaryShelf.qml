import QtQuick

Image {
    source: "qrc:/icons/shelf.svg"
    opacity: 0.28
    height: width * 14 / 290
    x: (parent.width - width) * backend.shelfPosition.x / 100
    y: Math.max(0, parent.height - height) * backend.shelfPosition.y / 100
    Accessible.ignored: true
}
