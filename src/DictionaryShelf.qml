import QtQuick

Item {
    id: shelf
    required property bool showBooks
    readonly property real bookHeight: showBooks ? width * 82 / 290 : 0
    height: width * 14 / 290
    x: (parent.width - width) * backend.shelfPosition.x / 100
    y: bookHeight + Math.max(0, parent.height - height - bookHeight) * backend.shelfPosition.y / 100

    Image {
        objectName: "shelfBoard"
        anchors.fill: parent
        source: "qrc:/icons/shelf.svg"
        opacity: 0.28
        Accessible.ignored: true
    }
    Image {
        objectName: "shelfBooks"
        visible: shelf.showBooks
        source: visible ? "qrc:/icons/shelf-books.svg" : ""
        sourceSize: Qt.size(110, 82)
        width: shelf.width * 110 / 290
        height: shelf.bookHeight
        x: shelf.width * 17 / 290
        y: shelf.height * 2 / 14 - height
        Accessible.ignored: true
    }
}
