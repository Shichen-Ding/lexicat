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

    contentItem: ScrollView {
        id: viewport
        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
        clip: true
        ColumnLayout {
            width: viewport.availableWidth
            spacing: 10
            SettingsCard {
                padding: 12
                contentItem: ColumnLayout {
                    Item {
                        Layout.fillWidth: true
                        implicitHeight: store.preview || backend.booksUnlocked ? 123 : 82
                        Image {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            source: "qrc:/icons/shelf-books.svg"
                            sourceSize: Qt.size(165, 123)
                            width: Math.min(parent.width, 110 * (appearance.visible ? backend.bookSize / 100 : 1))
                            height: width * 82 / 110
                            opacity: appearance.visible ? backend.bookOpacity / 100 : 1
                            Accessible.ignored: true
                        }
                    }
                    Switch {
                        objectName: "storeBooks"
                        Layout.fillWidth: true
                        text: qsTr("Books")
                        font.pixelSize: Typography.scaled(16, backend.fontSizePercent, Window.window)
                        enabled: !store.preview && backend.booksUnlocked
                        checked: store.preview || backend.shelfBooks
                        onToggled: backend.shelfBooks = checked
                        Accessible.description: description.text
                    }
                    BookAppearance {
                        id: appearance
                        visible: store.preview || backend.booksUnlocked
                    }
                    SettingsCaption {
                        id: description
                        text: store.preview ? qsTr("Previewing all decorations. Your collection is unchanged.")
                            : backend.booksUnlocked ? qsTr("Show on the Dictionary shelf.")
                            : qsTr("Save your first word in Wordbook to unlock.")
                    }
                }
            }
        }
    }
}
