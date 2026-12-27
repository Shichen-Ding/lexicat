import QtQuick

Item {
    id: shelf
    property bool second: false
    readonly property point position: second ? backend.secondShelfPosition : backend.shelfPosition
    // Preserve the original default layout with a fixed top inset.
    readonly property real travel: Math.max(0, parent.height - height)
    readonly property real inset: second ? 0 : Math.min(travel, width * 49.2 / 290)
    height: width * 14 / 290
    x: (parent.width - width) * position.x / 100
    y: inset + (travel - inset) * position.y / 100

    Image {
        objectName: shelf.second ? "secondShelfBoard" : "shelfBoard"
        anchors.fill: parent
        source: "qrc:/icons/shelf.svg"
        opacity: 0.28
        Accessible.ignored: true
    }
}
