import QtQuick
import "ShelfSlots.js" as Slots
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.impl as ControlsImpl
import "Typography.js" as Typography

ColumnLayout {
    id: store
    objectName: "decorationStore"
    required property bool preview
    spacing: 12

    PageHeading {
        Layout.fillWidth: true
        page: "store"
        title: qsTr("Collection")
    }

    SettingsCaption {
        visible: store.preview
        text: qsTr("Previewing all decorations. Your collection is unchanged.")
    }

    component DecorationCard: SettingsCard {
        id: card
        required property string kind
        required property string label
        required property string story
        property string contributor: ""
        readonly property bool unlocked: store.preview || backend.booksUnlocked
        readonly property bool fresh: !store.preview && backend.newDecorations.includes(kind)
        function acknowledge() {
            if (fresh) backend.acknowledgeDecoration(kind)
        }
        TapHandler { onTapped: card.acknowledge() }
        required property string suffix
        readonly property string toggle: "shelf" + suffix
        Layout.minimumWidth: 0
        Layout.preferredWidth: 220
        Layout.fillHeight: true
        padding: 10
        contentItem: ColumnLayout {
            spacing: 4
            RowLayout {
                Layout.fillWidth: true
                SettingsCaption {
                    text: card.label
                    color: Window.window.textPrimary
                    font.pixelSize: Typography.scaled(16, backend.fontSizePercent, Window.window)
                    font.weight: Font.DemiBold
                }
                Label {
                    objectName: card.kind + "NewBadge"
                    visible: card.fresh
                    text: qsTr("NEW")
                    font.pixelSize: Typography.scaled(13, backend.fontSizePercent, Window.window)
                    color: theme.accent
                    Layout.minimumWidth: implicitWidth
                }
                ControlsImpl.IconImage {
                    visible: !card.unlocked
                    source: "qrc:/icons/lock.svg"
                    sourceSize: Qt.size(16, 16)
                    color: Window.window.textSecondary
                    Accessible.name: qsTr("Locked")
                }
            }
            Item {
                Layout.fillWidth: true
                implicitHeight: edit.checked ? Math.max(110, art.designHeight * 1.5) : 64
                DecorationArt {
                    id: art
                    kind: card.kind
                    visible: card.unlocked
                    anchors.centerIn: parent
                    width: Math.min(parent.width, designWidth * (edit.checked ? percent / 100 : 60 / designHeight))
                    height: width * designHeight / designWidth
                    opacity: edit.checked ? alphaPercent / 100 : 1
                }
                Loader {
                    objectName: card.kind + "Silhouette"
                    active: !card.unlocked
                    anchors.centerIn: parent
                    width: art.width
                    height: art.height
                    sourceComponent: ControlsImpl.IconImage {
                        color: "black"
                        fillMode: Image.Stretch
                        source: "qrc:/icons/shelf-" + (card.kind === "book" ? "books" : card.kind) + ".svg"
                        Accessible.ignored: true
                        ControlsImpl.IconImage {
                            width: parent.width
                            height: parent.height * (card.kind === "pinwheel" ? 96 / 133 : 1)
                            fillMode: Image.Stretch
                            source: card.kind === "vase" ? "qrc:/icons/shelf-leaves.svg"
                                : card.kind === "pinwheel" ? "qrc:/icons/shelf-pinwheel-rotor.svg" : ""
                            color: "black"
                            Accessible.ignored: true
                        }
                    }
                }
            }
            SettingsCaption {
                id: description
                text: card.unlocked ? card.story : qsTr("Save your first word in Wordbook to unlock.")
            }
            SettingsCaption {
                visible: card.unlocked && !!card.contributor
                text: qsTr("Contributed by @%1").arg(card.contributor)
                color: Window.window.textSecondary
            }
            SettingsCaption {
                visible: card.unlocked && card.kind === "chest"
                text: backend.decorations.shelfChest
                    ? qsTr("Drag items into the chest to store them. Click it to take them out.")
                    : qsTr("Once added, the chest can be moved but cannot be removed.")
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                visible: card.unlocked
                Layout.fillWidth: true
                Button {
                    id: edit
                    objectName: card.kind + "Appearance"
                    flat: true
                    text: qsTr("Appearance")
                    checkable: true
                    onClicked: card.acknowledge()
                }
                Item { Layout.fillWidth: true }
                Switch {
                    objectName: "store" + card.suffix
                    visible: card.unlocked
                    Accessible.name: card.label
                    font.pixelSize: Typography.scaled(16, backend.fontSizePercent, Window.window)
                    enabled: !store.preview && backend.booksUnlocked && !(card.kind === "chest" && checked)
                    checked: store.preview || backend.decorations[card.toggle]
                    onToggled: {
                        card.acknowledge()
                        backend.setDecoration(card.toggle, checked ? 1 : 0)
                    }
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
            }
            Loader {
                Layout.fillWidth: true
                visible: active
                active: edit.checked && card.unlocked
                sourceComponent: DecorationAppearance { prefix: card.kind }
            }
        }
    }

    GridLayout {
        objectName: "decorationGrid"
        Layout.fillWidth: true
        readonly property int cardWidth: Math.max(220, Typography.scaled(220, backend.fontSizePercent, Window.window))
        columns: Math.max(1, Math.floor((store.width + columnSpacing) / (cardWidth + columnSpacing)))
        columnSpacing: 10
        rowSpacing: 10
        DecorationCard { kind: "book"; suffix: "Books"; label: qsTr("Books"); story: qsTr("A few old friends. One still has a bookmark where you fell asleep.") }
        DecorationCard { kind: "moon"; suffix: "Moon"; label: qsTr("Star and moon"); story: qsTr("A pocketful of night sky. Give the strings a tap and watch them sway.") }
        DecorationCard { kind: "trophy"; suffix: "Trophy"; label: qsTr("Trophy"); story: qsTr("Awarded for looking up the same word one more time.") }
        DecorationCard { kind: "clock"; suffix: "Clock"; label: qsTr("Alarm clock"); story: qsTr("Its bells have been silent ever since Lexicat learned to nap.") }
        DecorationCard { kind: "vase"; suffix: "Vase"; label: qsTr("Eucalyptus vase"); story: qsTr("A sprig of eucalyptus in a clay vase. Tap it to rustle the leaves.") }
        DecorationCard { kind: "pumpkin"; suffix: "Pumpkin"; label: qsTr("Carved pumpkin"); story: qsTr("A crooked grin for dark evenings. Tap to light it up.") }
        DecorationCard { kind: "stack"; suffix: "Stack"; label: qsTr("Book stack"); story: qsTr("A pile of books to read someday. The bottom one has been waiting for years.") }
        DecorationCard { kind: "figure"; suffix: "Figure"; label: qsTr("Lexicat figure"); story: qsTr("A tiny guardian for your shelves. Takes payment in sunbeams.") }
        DecorationCard { kind: "charm"; suffix: "Charm"; label: qsTr("Teru teru bōzu"); story: qsTr("A wish for clear skies, tied with a ribbon. Tap to set it swinging.") }
        DecorationCard { kind: "pinwheel"; suffix: "Pinwheel"; label: qsTr("Pinwheel"); story: qsTr("Four little sails waiting for a breeze. Tap for a spin or aim the fan at them.") }
        DecorationCard { kind: "fan"; suffix: "Fan"; label: qsTr("Fan"); story: qsTr("A summer breeze on demand. Tap to start or stop the fan.") }
        DecorationCard { kind: "chest"; suffix: "Chest"; label: qsTr("Chest"); story: qsTr("Somehow there is always room for one more treasure.") }
    }
}
