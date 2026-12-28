import QtQuick
import "ShelfSlots.js" as Slots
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
        required property string kind
        required property string label
        required property string suffix
        readonly property string toggle: "shelf" + suffix
        Layout.minimumWidth: 0
        Layout.preferredWidth: 320
        Layout.fillHeight: true
        padding: 12
        contentItem: ColumnLayout {
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitHeight: Math.max(102, art.designHeight) * (appearance.visible ? 1.5 : 1)
                DecorationArt {
                    id: art
                    kind: card.kind
                    anchors.centerIn: parent
                    width: Math.min(parent.width, designWidth * (appearance.visible ? percent / 100 : 1))
                    height: width * designHeight / designWidth
                    opacity: appearance.visible ? alphaPercent / 100 : 1
                }
            }
            Switch {
                objectName: "store" + card.suffix
                Layout.fillWidth: true
                text: card.label
                font.pixelSize: Typography.scaled(16, backend.fontSizePercent, Window.window)
                enabled: !store.preview && backend.booksUnlocked && !(card.kind === "chest" && checked)
                checked: store.preview || backend.decorations[card.toggle]
                onToggled: backend.setDecoration(card.toggle, checked ? 1 : 0)
                // Keep placement keyboard-accessible without permanent slot controls.
                readonly property int slot: backend.decorations[card.kind + "Slot"]
                readonly property string placement: (Slots.isFloor(slot) ? qsTr("Floor")
                    : Slots.upper(slot) ? qsTr("Shelf 2") : qsTr("Shelf 1"))
                    + " · " + qsTr("Slot %1").arg(Slots.column(slot) + 1)
                Accessible.description: checked ? description.text + " " + placement : description.text
                ToolTip.visible: visualFocus && checked
                ToolTip.text: "←  " + placement + "  →"
                function moveSlot(step) {
                    backend.setDecoration(card.kind + "Slot",
                        Slots.adjacent(slot, step, backend.decorationSlotCount(card.kind), backend.decorations))
                }
                Keys.onLeftPressed: event => { if (checked) moveSlot(-1); else event.accepted = false }
                Keys.onRightPressed: event => { if (checked) moveSlot(1); else event.accepted = false }
            }
            DecorationAppearance {
                prefix: card.kind
                id: appearance
                visible: store.preview || backend.booksUnlocked
            }
            SettingsCaption {
                id: description
                text: store.preview ? qsTr("Previewing all decorations. Your collection is unchanged.")
                    : backend.booksUnlocked && card.kind === "chest"
                        ? (backend.decorations.shelfChest
                            ? qsTr("Drop decorations into the chest to put them away. Turn them back on here.")
                            : qsTr("Once added, the chest can be moved but cannot be removed."))
                    : backend.booksUnlocked ? (art.hanging ? qsTr("Hang beneath a shelf.") : qsTr("Place on a shelf or the floor."))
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
        DecorationCard { kind: "book"; suffix: "Books"; label: qsTr("Books") }
        DecorationCard { kind: "moon"; suffix: "Moon"; label: qsTr("Star and moon") }
        DecorationCard { kind: "trophy"; suffix: "Trophy"; label: qsTr("Trophy") }
        DecorationCard { kind: "clock"; suffix: "Clock"; label: qsTr("Alarm clock") }
        DecorationCard { kind: "vase"; suffix: "Vase"; label: qsTr("Eucalyptus vase") }
        DecorationCard { kind: "pumpkin"; suffix: "Pumpkin"; label: qsTr("Carved pumpkin") }
        DecorationCard { kind: "stack"; suffix: "Stack"; label: qsTr("Book stack") }
        DecorationCard { kind: "figure"; suffix: "Figure"; label: qsTr("Lexicat figure") }
        DecorationCard { kind: "charm"; suffix: "Charm"; label: qsTr("Teru teru bōzu") }
        DecorationCard { kind: "pinwheel"; suffix: "Pinwheel"; label: qsTr("Pinwheel") }
        DecorationCard { kind: "fan"; suffix: "Fan"; label: qsTr("Fan") }
        DecorationCard { kind: "chest"; suffix: "Chest"; label: qsTr("Chest") }
    }
}
