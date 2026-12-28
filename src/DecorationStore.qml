import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Typography.js" as Typography

ColumnLayout {
    id: store
    objectName: "decorationStore"
    required property bool preview
    spacing: 18

    PageHeading {
        Layout.fillWidth: true
        page: "store"
        title: qsTr("Decoration store")
    }

    component DecorationCard: SettingsCard {
        id: card
        required property bool hanging
        readonly property int sizePercent: hanging ? backend.moonSize : backend.bookSize
        readonly property int opacityPercent: hanging ? backend.moonOpacity : backend.bookOpacity
        Layout.minimumWidth: 0
        Layout.preferredWidth: 320
        Layout.fillHeight: true
        padding: 12
        contentItem: ColumnLayout {
            Item {
                Layout.fillWidth: true
                implicitHeight: store.preview || backend.booksUnlocked ? 123 : 82
                Image {
                    anchors.centerIn: parent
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

    GridLayout {
        objectName: "decorationGrid"
        Layout.fillWidth: true
        columns: store.width >= 640 ? 2 : 1
        columnSpacing: 16
        rowSpacing: 16
        DecorationCard { hanging: false }
        DecorationCard { hanging: true }
    }
}
