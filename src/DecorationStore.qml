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
    required property bool replay
    required property bool motionEnabled
    readonly property bool revealBooks: !preview && !replay && backend.booksUnlocked && backend.newDecorations.includes("book")
    property real reveal: 1
    onReplayChanged: {
        if (replay && motionEnabled) revealAnimation.restart()
        else {
            revealAnimation.stop()
            finishReplay.stop()
            reveal = 1
        }
    }
    onRevealBooksChanged: {
        if (revealBooks && motionEnabled) revealAnimation.restart()
        else if (!replay) revealAnimation.complete()
    }
    onMotionEnabledChanged: {
        if (!motionEnabled) {
            revealAnimation.complete()
            finishReplay.complete()
        }
    }
    NumberAnimation {
        id: finishReplay
        target: store
        property: "reveal"
        from: 0.5
        to: 1
        duration: 340
        easing.type: Easing.OutBack
    }
    SequentialAnimation {
        id: revealAnimation
        NumberAnimation { target: store; property: "reveal"; from: 0; to: 0.5; duration: 600; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 180 }
        NumberAnimation { target: store; property: "reveal"; to: 1; duration: 340; easing.type: Easing.OutBack }
    }
    spacing: 12

    PageHeading {
        visible: !store.replay
        Layout.fillWidth: true
        page: "store"
        title: qsTr("Collection")
    }

    SettingsCaption {
        visible: store.preview && !store.replay
        text: qsTr("Previewing all decorations. Your collection is unchanged.")
    }

    // Keep the slider above the card so its handle stays put when the artwork appears.
    RowLayout {
        visible: store.replay
        Layout.fillWidth: true
        SettingsCaption {
            Layout.fillWidth: false
            text: qsTr("Sentences")
        }
        Slider {
            id: progress
            objectName: "booksReplaySlider"
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Accessible.name: qsTr("Sentences")
            from: 0
            to: backend.booksGoal
            stepSize: 1
            snapMode: Slider.SnapAlways
            value: Math.min(to, Math.round(store.reveal * 2 * to))
            onPressedChanged: {
                if (pressed) revealAnimation.stop()
                else if (value === to && store.reveal <= 0.5 && !finishReplay.running)
                    finishUnlock()
            }
            function finishUnlock() {
                if (store.motionEnabled) finishReplay.restart()
                else store.reveal = 1
            }
            onMoved: {
                revealAnimation.stop()
                finishReplay.stop()
                if (value < to) store.reveal = value / (2 * to)
                else finishUnlock()
            }
        }
        SettingsCaption {
            id: replayCount
            Layout.fillWidth: false
            Layout.minimumWidth: countWidth.advanceWidth
            horizontalAlignment: Text.AlignRight
            text: progress.value + "/" + progress.to
            TextMetrics {
                id: countWidth
                font: replayCount.font
                text: progress.to + "/" + progress.to
            }
        }
    }

    component DecorationCard: SettingsCard {
        id: card
        required property string kind
        required property string label
        required property string story
        property string contributor: ""
        readonly property bool books: kind === "book"
        readonly property int sentenceGoal: books ? backend.booksGoal
            : kind === "stack" ? backend.stackGoal : kind === "bookworm" ? backend.bookwormGoal : 0
        visible: !store.replay || books
        readonly property bool revealing: books && (store.replay || store.revealBooks) && store.reveal <= 0.5
        readonly property bool earned: backend.unlockedDecorations.includes(toggle)
        readonly property bool unlocked: !revealing && (store.preview || store.replay || earned)
        readonly property string condition: {
            switch (kind) {
            case "book":
            case "stack":
            case "bookworm": return qsTr("Record %1 sentences.").arg(sentenceGoal)
            case "clock": return qsTr("Open Lexicat early in the morning.")
            case "moon": return qsTr("Open Lexicat late at night.")
            case "trophy": return qsTr("Earn your first Gold word.")
            case "vase": return qsTr("Open Lexicat when the flowers bloom.")
            case "fan": return qsTr("Open Lexicat during the hot season.")
            case "snowman": return qsTr("Open Lexicat during the cold season.")
            case "egg": return qsTr("Open Lexicat on Easter Sunday.")
            case "figure": return earned ? qsTr("Search for “lexicat” in Dictionary.") : "???"
            default: return qsTr("Save your first word in Wordbook.")
            }
        }
        readonly property bool fresh: unlocked && (store.replay || (!store.preview && backend.newDecorations.includes(kind)))
        function acknowledge() {
            if (fresh && !store.replay) backend.acknowledgeDecoration(kind)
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
                    id: cardTitle
                    objectName: card.kind + "Title"
                    text: card.unlocked ? card.label : "???"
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
                    visible: !card.unlocked && !card.sentenceGoal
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
                    scale: card.books && (store.replay || store.revealBooks) ? 0.6 + 0.4 * store.reveal : 1
                    anchors.centerIn: parent
                    width: Math.min(parent.width, designWidth * (edit.checked ? percent / 100 : 60 / designHeight))
                    height: width * designHeight / designWidth
                    opacity: edit.checked ? alphaPercent / 100 : 1
                }
                AbstractButton {
                    id: edit
                    objectName: card.kind + "Appearance"
                    anchors.fill: parent
                    visible: card.unlocked && !store.replay
                    checkable: true
                    Accessible.name: cardTitle.text + " · " + qsTr("Appearance")
                    readonly property bool placed: !store.preview && backend.decorations[card.toggle]
                    // Keep placement keyboard-accessible without permanent slot controls.
                    readonly property int slot: backend.decorations[card.kind + "Slot"]
                    readonly property string placement: (Slots.isFloor(slot) ? qsTr("Floor")
                        : Slots.upper(slot) ? qsTr("Shelf 2") : qsTr("Shelf 1"))
                        + " · " + qsTr("Slot %1").arg(Slots.column(slot) + 1)
                    Accessible.description: placed ? description.text + " " + placement : description.text
                    function moveSlot(step) {
                        backend.setDecoration(card.kind + "Slot",
                            Slots.adjacent(slot, step, backend.decorationSlotCount(card.kind), backend.decorations))
                    }
                    Keys.onLeftPressed: event => { if (placed) moveSlot(-1); else event.accepted = false }
                    Keys.onRightPressed: event => { if (placed) moveSlot(1); else event.accepted = false }
                    ToolTip.visible: hovered || visualFocus
                    ToolTip.text: visualFocus && placed ? "←  " + placement + "  →" : qsTr("Appearance")
                    ToolTip.delay: 500
                    onClicked: card.acknowledge()
                    ClickCursor {}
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
                objectName: card.kind + "Description"
                Layout.fillHeight: !card.unlocked
                horizontalAlignment: card.unlocked ? Text.AlignLeft : Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                visible: card.unlocked || !card.sentenceGoal
                text: card.unlocked ? card.story : card.condition
            }
            Loader {
                Layout.fillWidth: true
                visible: active
                Layout.fillHeight: active
                active: card.sentenceGoal > 0 && !card.unlocked
                sourceComponent: MilestoneLock {
                    objectName: (card.books ? "books" : card.kind) + "Progress"
                    compact: true
                    title: cardTitle.text
                    instruction: card.condition
                    goal: card.sentenceGoal
                    progress: store.replay ? Math.round(store.reveal * 2 * goal)
                        : !card.revealing ? Math.min(backend.sentenceTotal, goal) : store.reveal < 0.5 ? goal - 1 : goal
                }
            }
            SettingsCaption {
                visible: card.unlocked && !!card.contributor
                text: qsTr("Contributed by @%1").arg(card.contributor)
                color: Window.window.textSecondary
            }
            SettingsCaption {
                visible: card.unlocked && card.kind === "chest"
                text: qsTr("Drag items into the chest to store them. Click it to take them out.")
            }
            Item { visible: card.unlocked; Layout.fillHeight: true }
            SettingsCaption {
                objectName: card.kind + "Condition"
                visible: card.unlocked && !store.replay && card.kind !== "chest"
                text: card.condition
                color: Window.window.textSecondary
                font.pixelSize: Typography.scaled(13, backend.fontSizePercent, Window.window)
            }
            Loader {
                Layout.fillWidth: true
                visible: active
                active: edit.checked && card.unlocked && !store.replay
                sourceComponent: DecorationAppearance { prefix: card.kind }
            }
        }
    }

    GridLayout {
        objectName: "decorationGrid"
        Layout.fillWidth: true
        readonly property int cardWidth: Math.max(220, Typography.scaled(220, backend.fontSizePercent, Window.window))
        columns: store.replay ? 1 : Math.max(1, Math.floor((store.width + columnSpacing) / (cardWidth + columnSpacing)))
        columnSpacing: 10
        rowSpacing: 10
        DecorationCard { kind: "book"; suffix: "Books"; label: qsTr("Books"); story: qsTr("A few old friends. One still has a bookmark where you fell asleep.") }
        DecorationCard { kind: "moon"; suffix: "Moon"; label: qsTr("Star and moon"); story: qsTr("A pocketful of night sky. Give the strings a tap and watch them sway.") }
        DecorationCard { kind: "trophy"; suffix: "Trophy"; label: qsTr("Trophy"); story: qsTr("A little gold star for all the practice no one saw.") }
        DecorationCard { kind: "clock"; suffix: "Clock"; label: qsTr("Alarm clock"); story: qsTr("Its bells have been silent ever since Lexicat learned to nap.") }
        DecorationCard { kind: "vase"; suffix: "Vase"; label: qsTr("Eucalyptus vase"); story: qsTr("A sprig of eucalyptus in a clay vase. Tap it to rustle the leaves.") }
        DecorationCard { kind: "pumpkin"; suffix: "Pumpkin"; label: qsTr("Carved pumpkin"); story: qsTr("A crooked grin for dark evenings. Tap to light it up.") }
        DecorationCard { kind: "snowman"; suffix: "Snowman"; label: qsTr("Snowman"); story: qsTr("Lexicat knitted the scarf. The hat was a gift from someone up north.") }
        DecorationCard { kind: "egg"; suffix: "Egg"; label: qsTr("Easter Egg"); story: qsTr("An everlasting Easter Egg."); contributor: "Shichen-Ding" }
        DecorationCard { kind: "bookworm"; suffix: "Bookworm"; label: qsTr("Bookworm"); story: qsTr("Reads every book from cover to cover. Eats the covers first.") }
        DecorationCard { kind: "stack"; suffix: "Stack"; label: qsTr("Book stack"); story: qsTr("A pile of books to read someday. The bottom one has been waiting for years.") }
        DecorationCard { kind: "figure"; suffix: "Figure"; label: qsTr("Lexicat figure"); story: qsTr("A tiny guardian for your shelves. Takes payment in sunbeams.") }
        DecorationCard { kind: "charm"; suffix: "Charm"; label: qsTr("Teru Teru"); story: qsTr("A wish for clear skies, tied with a ribbon. Tap to set it swinging.") }
        DecorationCard { kind: "pinwheel"; suffix: "Pinwheel"; label: qsTr("Pinwheel"); story: qsTr("Four little sails waiting for a breeze. Tap for a spin or aim the fan at them.") }
        DecorationCard { kind: "fan"; suffix: "Fan"; label: qsTr("Fan"); story: qsTr("A summer breeze on demand. Tap to start or stop the fan.") }
        DecorationCard { kind: "chest"; suffix: "Chest"; label: qsTr("Chest"); story: qsTr("Somehow there is always room for one more treasure.") }
    }
}
