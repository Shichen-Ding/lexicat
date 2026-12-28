import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Typography.js" as Typography

Dialog {
    id: store
    objectName: "decorationStore"
    required property bool preview
    parent: Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(360, parent.width - 24)
    height: Math.min(implicitHeight, parent.height - 24)
    title: qsTr("Decoration store")
    modal: true
    standardButtons: Dialog.Close

    component DecorationCard: SettingsCard {
        id: card
        required property bool hanging
        readonly property int sizePercent: hanging ? backend.moonSize : backend.bookSize
        readonly property int opacityPercent: hanging ? backend.moonOpacity : backend.bookOpacity
        padding: 12
        contentItem: ColumnLayout {
            Item {
                Layout.fillWidth: true
                implicitHeight: store.preview || backend.booksUnlocked ? 123 : 82
                Image {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    source: card.hanging ? "qrc:/icons/shelf-moon.svg" : "qrc:/icons/shelf-books.svg"
                    sourceSize: card.hanging ? Qt.size(144, 120) : Qt.size(165, 123)
                    width: Math.min(parent.width, (card.hanging ? 96 : 110) * (appearance.visible ? card.sizePercent / 100 : 1))
                    height: width * (card.hanging ? 80 / 96 : 82 / 110)
                    opacity: appearance.visible ? card.opacityPercent / 100 : 1
                    Accessible.ignored: true
                }
            }
            Switch {
                objectName: card.hanging ? "storeMoon" : "storeBooks"
                Layout.fillWidth: true
                text: card.hanging ? qsTr("Star and moon") : qsTr("Books")
                font.pixelSize: Typography.scaled(16, backend.fontSizePercent, Window.window)
                enabled: !store.preview && backend.booksUnlocked
                checked: store.preview || (card.hanging ? backend.shelfMoon : backend.shelfBooks)
                onToggled: {
                    if (card.hanging) backend.shelfMoon = checked
                    else backend.shelfBooks = checked
                }
                Accessible.description: description.text
            }
            DecorationAppearance {
                hanging: card.hanging
                id: appearance
                visible: store.preview || backend.booksUnlocked
            }
            SettingsCaption {
                id: description
                text: store.preview ? qsTr("Previewing all decorations. Your collection is unchanged.")
                    : backend.booksUnlocked ? (card.hanging ? qsTr("Hang beneath a shelf.") : qsTr("Show on the Dictionary shelf."))
                    : qsTr("Save your first word in Wordbook to unlock.")
            }
        }
    }

    contentItem: ColumnLayout {
        TabBar {
            id: tabs
            Layout.fillWidth: true
            TabButton { text: qsTr("Books") }
            TabButton { objectName: "moonTab"; text: qsTr("Star and moon") }
        }
        ScrollView {
            id: viewport
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            contentWidth: availableWidth
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
            clip: true
            ColumnLayout {
                width: viewport.availableWidth
                DecorationCard { hanging: false; visible: tabs.currentIndex === 0 }
                DecorationCard { hanging: true; visible: tabs.currentIndex === 1 }
            }
        }
    }
}
