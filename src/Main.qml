import QtQuick
import "ShelfSlots.js" as Slots
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Controls.impl as ControlsImpl
import QtQuick.Layouts
import "Typography.js" as Typography

ApplicationWindow {
    id: win
    width: 820
    height: 680
    minimumWidth: 340
    minimumHeight: 300
    visible: true
    title: {
        const page = navigation.catalog.find(item => item.page === currentPage)
        return page ? "Lexicat — " + page.label : "Lexicat"
    }
    color: "#0e0e10"

    Material.theme: Material.Dark
    Material.accent: win.accentColor
    Material.background: "#17171b"
    Material.foreground: "#e9e9ec"
    Material.roundedScale: theme.radius

    readonly property real responsiveFontScale: Typography.windowFontScale(width, height)
    readonly property int navigationRailWidth: compact ? 60 : 68
    readonly property int pageWidth: 760
    readonly property int searchRadius: 7
    readonly property bool compact: width < 620
    readonly property bool shortWindow: height < 460
    readonly property int navigationButtonSize: shortWindow ? 44 : 48
    readonly property int navigationIconSize: 22
    readonly property int compactPageMargin: 24
    readonly property int desktopPageMargin: 36
    readonly property int pageMargin: compact ? compactPageMargin : desktopPageMargin
    readonly property int headerMargin: shortWindow ? 14 : 24
    readonly property int footerMargin: shortWindow ? 12 : 18
    readonly property int pageGap: shortWindow ? 9 : 12
    readonly property int headingSearchGap: shortWindow ? 10 : 18
    readonly property int pageTop: headerMargin + pageGap

    NavigationModel {
        id: navigation
        onVisiblePagesChanged: {
            if (navigationRail?.dragging)
                navigationRail.cancel()
            if (win.currentPage && !shown(win.currentPage) && visiblePages.length)
                win.currentPage = visiblePages[0].page
        }
    }

    property string currentPage: "dictionary"
    property string previewPage: ""
    property string previewOrigin: ""

    function startPreview(page) {
        if (!previewPage) previewOrigin = currentPage
        previewPage = page
        currentPage = page
        scroll.contentItem.contentY = 0
        exitPreview.forceActiveFocus(Qt.OtherFocusReason)
    }

    function finishPreview() {
        currentPage = previewOrigin
        previewPage = ""
        notebook.openDeveloperSettings()
    }

    property bool sentenceMode: false
    property bool analyzingSentence: false
    property string submittedSentence: ""
    property string requestedSentence: ""
    property var sentenceTerms: []
    property bool hasSentenceAnalysis: false
    property var sentenceLookup: null
    property string definitionSourceChoice: ""
    readonly property bool hasSentenceContext: sentenceLookup?.term === backend.word
    readonly property string contextualDefinition: hasSentenceContext
        ? sentenceLookup.meaning : backend.savedContextDefinition
    readonly property bool aiDefinitionAvailable: !!contextualDefinition
        && (hasSentenceContext ? search.field.text.trim() === sentenceLookup.sentence.trim()
                               : backend.status !== "idle")
    readonly property string sentenceFallback: aiDefinitionAvailable
        && (definitionSourceChoice === "ai"
            || (definitionSourceChoice === "" && backend.status === "missing"))
        ? contextualDefinition : ""
    property string sentenceError: ""
    readonly property bool recentPage: currentPage === "dictionary" && !sentenceMode && backend.status === "idle"
    readonly property bool fanRunning: backend.decorations.fanPower
        && Slots.available(backend.decorations.fanSlot, backend.decorations)
        && (notebook.previewDecorations ? !shelfScene.previewStored.includes("shelfFan") : backend.decorations.shelfFan)
    readonly property bool fanMotion: fanRunning && navigationRail.motionEnabled && visible
        && visibility !== Window.Minimized
    readonly property bool pinwheelMotion: {
        if (!fanMotion || !(shelfPinwheel.visible || currentPage === "store")) return false
        const dx = shelfPinwheel.x + shelfPinwheel.width / 2 - (shelfFan.x + shelfFan.width / 2)
        return backend.decorations.fanRight ? dx > 0 : dx < 0
    }
    // Keep one phase for the scene, drag preview and store, including across loader changes.
    readonly property real pinwheelAngle: (fanAngle + manualAngle) % 360
    property real fanAngle: 0
    property real manualAngle: 0
    NumberAnimation on fanAngle {
        from: 0
        to: 360
        duration: 2200
        loops: Animation.Infinite
        paused: !win.pinwheelMotion
    }
    readonly property bool usesPanelScrolling: currentPage === "wordbook" || recentPage
    readonly property bool rememberSentenceFallback: !!sentenceFallback && hasSentenceContext
        && backend.status === "missing"
    onRememberSentenceFallbackChanged: {
        if (rememberSentenceFallback)
            backend.rememberContextDefinition(backend.word, sentenceFallback)
    }
    property color accentColor: theme.accent
    property color textPrimary: "#e9e9ec"
    property color textSecondary: "#aaaab6"
    property color surfaceColor: "#17171b"
    property color lineColor: "#32323b"
    readonly property bool typing: activeFocusItem instanceof TextInput
                                   || activeFocusItem instanceof TextEdit
    readonly property int textAlign: Qt.application.layoutDirection === Qt.RightToLeft ? Text.AlignRight : Text.AlignLeft

    QtObject {
        id: sharedSentenceEditors
        property Item activeAddition: null
    }

    Binding {
        target: theme
        property: "accentOverride"
        value: backend.accentOverride
    }

    Binding {
        target: win
        property: "font.pointSize"
        when: backend.fontSizePercent !== 100 || win.responsiveFontScale < 1
        value: (Qt.application.font.pointSize > 0 ? Qt.application.font.pointSize : 10)
            * backend.fontSizePercent / 100 * win.responsiveFontScale
    }

    Timer {
        interval: 2500
        running: true
        onTriggered: backend.checkForUpdates(false)
    }

    Timer {
        interval: 60 * 60 * 1000
        running: true
        repeat: true
        onTriggered: backend.checkForUpdates(false)
    }

    Connections {
        target: backend
        function onUpdateAvailable(version, releaseUrl) {
            updateCard.version = version
            updateCard.releaseUrl = releaseUrl
            updateCard.open()
        }
    }

    component NoticeBackground: Rectangle {
        color: win.surfaceColor
        border.color: win.lineColor
        radius: 16
    }

    ShelfTool {
        id: shelfTool
        preview: notebook.previewDecorations
        previewStored: shelfScene.previewStored
        background: NoticeBackground {}
    }

    UpdateNotice { id: updateCard; objectName: "updateCard" }
    UpdateNotice {
        id: updatePreview
        preview: true
        version: Qt.application.version.replace(/[0-9]+$/, n => Number(n) + 1)
    }

    component UpdateNotice: Dialog {
        id: notice
        property bool preview: false
        background: NoticeBackground {}
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(405, parent.width - 24)
        modal: true
        closePolicy: !preview && backend.installingUpdate ? Popup.NoAutoClose : Popup.CloseOnEscape
        title: preview ? qsTr("Update available (preview)") : qsTr("Lexicat update available")
        property string version: ""
        property string releaseUrl: ""
        onOpened: useUpdateMirror.checked = backend.preferUpdateMirror

        ColumnLayout {
            width: parent.width

            Label {
                Layout.fillWidth: true
                text: qsTr("Lexicat %1 is available. You're using %2.")
                    .arg(Typography.emphasizedNumber(lexiconCountDigitFamily, notice.version))
                    .arg(Typography.emphasizedNumber(lexiconCountDigitFamily, Qt.application.version))
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
            }

            CheckBox {
                id: useUpdateMirror
                Layout.fillWidth: true
                visible: backend.canInstallUpdate
                enabled: !notice.preview && !backend.installingUpdate && !backend.checkingForUpdates
                text: qsTr("Download via GH-Proxy")
                ClickCursor {}
            }

            Label {
                Layout.fillWidth: true
                text: backend.updateStatus
                visible: !notice.preview && text.length > 0 && text !== qsTr("Lexicat %1 is available.").arg(notice.version)
                wrapMode: Text.Wrap
            }

            UpdateProgress {
                visible: !notice.preview && (backend.checkingForUpdates || backend.installingUpdate)
                Layout.fillWidth: true
            }
        }

        footer: DialogButtonBox {
            Button {
                ClickCursor {}
                text: qsTr("Later")
                enabled: notice.preview || !backend.installingUpdate
                onClicked: notice.close()
            }

            Button {
                ClickCursor {}
                text: backend.canInstallUpdate ? qsTr("Update and restart") : qsTr("View download")
                enabled: !notice.preview && !backend.installingUpdate && !backend.checkingForUpdates
                onClicked: {
                    if (notice.preview) return
                    if (backend.canInstallUpdate)
                        backend.installUpdate(false, useUpdateMirror.checked)
                    else if (Qt.openUrlExternally(notice.releaseUrl))
                        notice.close()
                }
            }
        }
    }

    WhatsNewNotice { id: whatsNewDialog; objectName: "whatsNewDialog" }
    WhatsNewNotice { id: notesPreview; preview: true }

    component WhatsNewNotice: Dialog {
        id: notes
        property bool preview: false
        property bool nextRelease: false
        background: NoticeBackground {}
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(540, parent.width - 24)
        height: Math.min(tour.pages.some(page => page.heading === "Meaning Match") ? 540 : 420, parent.height - 24)
        modal: true
        title: nextRelease ? qsTr("What’s New in the next release")
            : qsTr("What’s new in Lexicat %1").arg(Typography.emphasizedNumber(lexiconCountDigitFamily, Qt.application.version))
        header: null
        padding: 18
        onAboutToShow: tour.restart()
        onClosed: if (!preview) {
            backend.dismissWhatsNew()
            dialogue.welcome()
        }

        contentItem: ReleaseTour {
            id: tour
            title: notes.title
            markdown: !notes.preview ? backend.whatsNew
                : backend.releaseNotesPreview(notes.nextRelease) || qsTr("No changes announced yet.")
            motionEnabled: navigationRail.motionEnabled
            onFinished: notes.close()
        }
    }

    Drawer {
        id: linkedWordDrawer
        objectName: "linkedWordDrawer"
        parent: Overlay.overlay
        edge: Qt.RightEdge
        dragMargin: 0
        width: Math.min(460, parent.width - 28)
        height: parent.height
        modal: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        padding: 20
        property string word: ""
        readonly property var entry: notebook.fullEntry(notebook.savedEntries.find(item => item.word === word))

        function showWord(target) {
            word = target
            if (entry && !visible)
                open()
        }

        onEntryChanged: {
            if (!entry && visible)
                close()
        }

        contentItem: ColumnLayout {
            spacing: 6

            ToolButton {
                Layout.alignment: Qt.AlignRight
                icon.source: "qrc:/icons/clear.svg"
                Accessible.name: qsTr("Close word card")
                ClickCursor {}
                onClicked: linkedWordDrawer.close()
            }

            WordCard {
                wordMapEnabled: navigation.shown("wordmap")
                modelSettings: notebook.modelSettings
                pronunciationActive: linkedWordDrawer.visible
                sentenceEditors: sharedSentenceEditors
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.margins: 4
                entry: linkedWordDrawer.entry ?? null
                sentenceIndex: notebook.sentenceIndex
                linkRevision: notebook.linkRevision
                onWordLinkActivated: (word) => linkedWordDrawer.showWord(word)
                onDeleteRequested: (word) => notebook.confirmDelete(word)
                onFamilyRequested: (family) => win.openWordFamily(family)
                onStartFamilyRequested: (word) => win.startWordFamily(word)
                onLookupRequested: (word) => {
                    linkedWordDrawer.close()
                    win.lookup(word)
                }
            }
        }
    }

    function openWordFamily(family) {
        if (!navigation.shown("wordmap")) return
        linkedWordDrawer.close()
        currentPage = "wordmap"
        wordMap.item.openFamily(family)
    }

    function startWordFamily(word) {
        if (!navigation.shown("wordmap")) return
        linkedWordDrawer.close()
        currentPage = "wordmap"
        wordMap.item.startFamily(word)
    }

    function setSentenceMode(active) {
        sentenceMode = active
        backend.clearSuggestions()
        scroll.contentItem.contentY = 0
        if (active) {
            sentenceInput.text = search.field.text
            sentenceInput.forceActiveFocus()
        } else {
            search.setText(sentenceInput.text)
            search.focusField()
        }
    }

    function showSentenceStart() {
        if (!sentenceMode || sentenceInput.text !== submittedSentence)
            return
        sentenceInput.cursorPosition = 0
        sentenceField.contentItem.contentY = 0
    }

    function analyzeSentence(regenerate) {
        if (analyzingSentence || !sentenceInput.text.trim())
            return
        requestedSentence = sentenceInput.text
        if (!regenerate && backend.restoreSentenceAnalysis(requestedSentence)) {
            scroll.contentItem.contentY = 0
            return
        }
        const provider = notebook.modelSettings
        if (!provider.modelReady())
            return
        if (requestedSentence !== submittedSentence) {
            sentenceTerms = []
            hasSentenceAnalysis = false
        }
        analyzingSentence = true
        sentenceError = ""
        scroll.contentItem.contentY = 0
        backend.analyzeSentence(requestedSentence, provider.provider.endpoint,
                                provider.provider.model, provider.apiKey, regenerate)
    }

    Connections {
        target: backend
        function onSentenceAnalyzed(items, error) {
            win.analyzingSentence = false
            if (!error) {
                // Retire the previous term only when its replacement succeeds.
                if (win.sentenceLookup || (win.sentenceMode && win.aiDefinitionAvailable)) {
                    backend.search("")
                    win.sentenceLookup = null
                    win.definitionSourceChoice = ""
                }
                win.submittedSentence = win.requestedSentence
                win.sentenceTerms = items
                win.hasSentenceAnalysis = true
            }
            win.sentenceError = error
            Qt.callLater(win.showSentenceStart)
        }
    }

    function lookup(word, source, contextMeaning) {
        word = (word || "").trim()
        if (word.length === 0)
            return
        definitionSourceChoice = ""
        sentenceLookup = contextMeaning
            ? { term: word, meaning: contextMeaning, sentence: submittedSentence, draft: sentenceInput.text } : null
        currentPage = "dictionary"
        sentenceMode = false
        search.setText(contextMeaning ? submittedSentence : word)
        backend.search(word, source || "", contextMeaning || "", contextMeaning ? submittedSentence : "")
    }

    function dismissNavigationTooltip() {
        navigationTooltip.suppress()
    }

    function finishWordNavigation() {
        notebook.finishNavigation()
    }

    onActiveChanged: if (!active) {
        finishWordNavigation()
        dismissNavigationTooltip()
        navigationRail.cancel()
    }

    function dismissToolbarFocus(position) {
        fanPlacement.releaseFocusAt(position)
        if (currentPage === "dictionary" && sentenceMode) {
            if (sentenceInput.activeFocus && !sentenceField.contains(sentenceField.mapFromItem(null, position)))
                sentenceInput.focus = false
        } else if (currentPage === "dictionary")
            search.releaseFocusAt(null, position)
        else if (currentPage === "wordbook")
            notebook.releaseToolbarFocusAt(null, position)
    }

    function focusSearch() {
        currentPage = "dictionary"
        if (sentenceMode)
            sentenceInput.forceActiveFocus()
        else
            search.focusField()
    }

    function selectDictionarySource(source) {
        definitionSourceChoice = "dictionary"
        backend.source = source
    }

    function chooseSource(index) {
        const list = backend.sources
        if (index >= 0 && index < list.length && backend.enabledSources.some(source => source.id === list[index].id))
            selectDictionarySource(list[index].id)
    }

    Repeater {
        model: [
            { action: "focusSearch", run: () => win.focusSearch() },
            { action: "retry", run: () => backend.retry() },
            { action: "previousSuggestion", compactKey: "Left", run: () => notebook.stepWord(-1) },
            { action: "nextSuggestion", compactKey: "Right", run: () => notebook.stepWord(1) },
            { action: "shortcuts", run: () => notebook.openSettings(1) },
            { action: "quit", run: () => Qt.quit() },
            { action: "dictionary1", run: () => win.chooseSource(0) },
            { action: "dictionary2", run: () => win.chooseSource(1) },
            { action: "dictionary3", run: () => win.chooseSource(2) },
            { action: "dictionary4", run: () => win.chooseSource(3) }
        ]

        delegate: Item {
            required property var modelData

            Shortcut {
                sequences: {
                    const bindings = backend.shortcuts
                    const keys = bindings[modelData.action]
                    const arrow = modelData.compactKey
                    if (arrow && notebook.compactNavigation && !win.typing
                            && !Object.keys(bindings).some(action => bindings[action].includes(arrow)))
                        return Array.from(keys).concat(arrow)
                    return win.typing ? Array.from(keys).filter(key => /^(Ctrl|Alt|Meta)\+|^F\d+$/.test(key)) : keys
                }
                enabled: !notebook.settingsOpen && !shelfTool.visible && !linkedWordDrawer.visible
                    && (modelData.action !== "retry" || backend.status === "error")
                    && (!modelData.compactKey || (win.currentPage === "wordbook" && !win.typing
                        && notebook.wordNavigationAvailable && win.activeFocusItem?.parent !== railItems))
                onActivated: modelData.run()
            }
        }
    }

    onCurrentPageChanged: {
        if (previewPage && currentPage !== previewPage) previewPage = ""
        backend.clearSuggestions()
        scroll.contentItem.contentY = 0
        if (currentPage === "wordbook" && !notebook.settingsOpen)
            notebook.forceActiveFocus()
    }

    Item {
        anchors.fill: parent
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true

        Rectangle {
            id: navigationRail
            objectName: "navigationRail"
            width: win.navigationRailWidth
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            color: win.surfaceColor

            Rectangle {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 1
                color: win.lineColor
            }

            PracticeStatus {
                id: practiceStatus
                readonly property bool showingNotice: notify && !win.previewPage && win.currentPage === "practice"
                onShowingNoticeChanged: if (showingNotice) backend.seenPracticeGoal = pendingGoal
            }
            readonly property bool motionEnabled: backend.animationsEnabled
                && (Application.styleHints.accessibility?.motionPreference ?? 0) !== (Qt.MotionPreference?.ReducedMotion ?? 1)

            property int sourceIndex: -1
            property int targetIndex: -1
            property real pointerY: 0
            property real grabOffset: 0
            property bool inside: false
            readonly property bool dragging: sourceIndex >= 0
            readonly property bool canHide: railPages.count > 1
            readonly property bool overTrash: dragging && canHide && inside
                && pointerY >= railSettings.y - 4 && pointerY < height
            property string lastHidden: ""

            function updateDrag(point) {
                pointerY = point.y
                inside = point.x >= 0 && point.x <= width && point.y >= 0 && point.y <= height
                const slot = Math.round((point.y - grabOffset - win.headerMargin) / railItems.pitch)
                targetIndex = inside && !overTrash ? Math.max(0, Math.min(railPages.count - 1, slot)) : sourceIndex
            }

            function slotFor(index) {
                if (!dragging)
                    return index
                if (index > sourceIndex && index <= targetIndex)
                    return index - 1
                if (index < sourceIndex && index >= targetIndex)
                    return index + 1
                return index
            }

            function cancel() {
                sourceIndex = -1
                targetIndex = -1
                navigationTooltip.suppress()
            }

            function drop() {
                const from = sourceIndex
                const to = targetIndex
                const hide = overTrash
                const entry = navigation.visiblePages[from]
                cancel()
                if (!entry || !inside)
                    return
                if (hide) {
                    lastHidden = entry.page
                    navigation.setVisible(entry.page, false)
                    undoTimer.restart()
                } else {
                    navigation.move(from, to)
                }
            }

            Shortcut {
                sequence: "Escape"
                enabled: navigationRail.dragging
                onActivated: navigationRail.cancel()
            }

            Item {
                id: railItems
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: win.headerMargin
                readonly property int gap: win.shortWindow ? 3 : 7
                readonly property int pitch: Math.min(win.navigationButtonSize + gap,
                    Math.floor((railSettings.y - win.headerMargin - 4) / Math.max(1, railPages.count)))
                width: win.navigationButtonSize
                height: pitch * railPages.count
                z: 1

                function step(index, offset) {
                    const button = railPages.itemAt(index + offset)
                    if (button) {
                        win.currentPage = button.modelData.page
                        button.forceActiveFocus(Qt.TabFocusReason)
                    }
                }

                Repeater {
                    id: railPages
                    model: navigation.visiblePages

                    Button {
                        id: railButton
                        objectName: modelData.page + "Button"
                        required property var modelData
                        required property int index
                        readonly property bool selected: win.currentPage === modelData.page
                        readonly property color idleColor: "#9898a2"

                        readonly property bool moving: navigationRail.sourceIndex === index
                        y: moving ? Math.max(-win.headerMargin, Math.min(navigationRail.height - height - win.headerMargin,
                            navigationRail.pointerY - navigationRail.grabOffset - win.headerMargin))
                            : navigationRail.slotFor(index) * railItems.pitch
                        z: moving ? 2 : 0
                        opacity: moving && navigationRail.overTrash ? 0.28 : 1
                        scale: moving && navigationRail.motionEnabled ? 1.08 : 1
                        Behavior on y {
                            enabled: navigationRail.motionEnabled && navigationRail.dragging && !railButton.moving
                            NumberAnimation { duration: 145; easing.type: Easing.OutCubic }
                        }
                        MouseArea {
                            id: railPointer
                            anchors.fill: parent
                            preventStealing: true
                            pressAndHoldInterval: 400
                            cursorShape: railButton.moving ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                            property real pressY: 0
                            property bool dragged: false
                            onPressed: mouse => {
                                pressY = mouse.y
                                dragged = false
                            }
                            onClicked: if (!dragged) railButton.click()
                            function beginDrag(mouse) {
                                if (dragged || navigationRail.dragging || railPages.count < 2)
                                    return
                                dragged = true
                                const point = mapToItem(navigationRail, mouse.x, mouse.y)
                                navigationTooltip.suppress()
                                undoTimer.stop()
                                railButton.forceActiveFocus(Qt.MouseFocusReason)
                                navigationRail.grabOffset = pressY
                                navigationRail.pointerY = point.y
                                navigationRail.sourceIndex = railButton.index
                                navigationRail.updateDrag(point)
                            }
                            onPressAndHold: mouse => beginDrag(mouse)
                            onPositionChanged: mouse => {
                                if (pressed && !dragged && Math.abs(mouse.y - pressY) >= 6)
                                    beginDrag(mouse)
                                else if (railButton.moving)
                                    navigationRail.updateDrag(mapToItem(navigationRail, mouse.x, mouse.y))
                            }
                            onReleased: mouse => {
                                if (railButton.moving) {
                                    navigationRail.updateDrag(mapToItem(navigationRail, mouse.x, mouse.y))
                                    navigationRail.drop()
                                }
                            }
                            onCanceled: if (railButton.moving) navigationRail.cancel()
                        }
                        width: win.navigationButtonSize
                        height: railItems.pitch - railItems.gap
                        readonly property bool hasNewPractice: modelData.page === "practice"
                            && practiceStatus.notify
                        readonly property bool isDashboard: modelData.page === "dashboard"
                        readonly property bool notify: hasNewPractice || (isDashboard && backend.calendarNotice)
                            || (modelData.page === "store" && backend.newDecorations.length > 0 && !notebook.previewDecorations)
                        property real lift: 0
                        // Opposite padding offsets move only the icon, keeping its hit area fixed.
                        topPadding: 6 - lift
                        bottomPadding: 6 + lift
                        SequentialAnimation {
                            running: railButton.notify && navigationRail.motionEnabled
                                && win.active && !navigationRail.dragging && !railButton.selected
                            loops: Animation.Infinite
                            onRunningChanged: if (!running) railButton.lift = 0
                            NumberAnimation { target: railButton; property: "lift"; to: 5; duration: 150; easing.type: Easing.OutQuad }
                            NumberAnimation { target: railButton; property: "lift"; to: 0; duration: 150; easing.type: Easing.InQuad }
                            PauseAnimation { duration: 1300 }
                        }
                        Rectangle {
                            visible: railButton.notify && !navigationRail.motionEnabled
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.margins: 5
                            width: 6
                            height: width
                            radius: width / 2
                            color: win.accentColor
                        }
                        leftPadding: 6
                        rightPadding: leftPadding
                        text: modelData.label
                        display: AbstractButton.IconOnly
                        hoverEnabled: true
                        flat: true
                        background: NavigationBackground {
                            motionEnabled: navigationRail.motionEnabled
                            pressed: railButton.down || railPointer.pressed
                            hoverActive: !navigationRail.dragging && (railButton.hovered || railButton.visualFocus)
                            ink: railButton.Material.rippleColor
                            selected: railButton.selected || railButton.moving
                            selectionInk: Qt.alpha(win.accentColor, 0.16)
                            radius: Math.max(11, Math.min(14, theme.radius))
                        }
                        readonly property bool showLock: isDashboard && (win.previewPage === "dashboard" || !backend.calendarUnlocked || backend.calendarNotice)
                        icon.source: "qrc:/icons/" + (showLock ? "lock" : modelData.page)
                            + (selected ? "-filled.svg" : ".svg")
                        icon.color: selected || (moving && !isDashboard) ? win.accentColor : idleColor
                        Behavior on icon.color {
                            enabled: navigationRail.motionEnabled
                            ColorAnimation { duration: 165; easing.type: Easing.OutCubic }
                        }
                        icon.width: win.navigationIconSize
                        icon.height: win.navigationIconSize
                        Accessible.name: isDashboard && !backend.calendarUnlocked ? qsTr("Dashboard locked")
                            : isDashboard && backend.calendarNotice ? qsTr("Dashboard unlocked")
                            : hasNewPractice ? qsTr("%1, new exercises").arg(modelData.label) : modelData.label
                        Accessible.selected: selected
                        Keys.onEscapePressed: navigationRail.cancel()
                        Keys.onUpPressed: railItems.step(index, -1)
                        Keys.onDownPressed: railItems.step(index, 1)
                        Keys.onReturnPressed: clicked()

                        HoverHandler {
                            acceptedDevices: PointerDevice.Mouse
                            onHoveredChanged: {
                                if (hovered && win.active && !navigationRail.dragging)
                                    navigationTooltip.begin(railButton, railButton.text)
                                else
                                    navigationTooltip.leave(railButton)
                            }
                        }
                        onClicked: {
                            navigationTooltip.suppress()
                            if (modelData.page === "dictionary")
                                win.focusSearch()
                            else
                                win.currentPage = modelData.page
                        }
                    }
                }
            }

            Rectangle {
                id: trash
                objectName: "sidebarHideTarget"
                z: 2
                visible: navigationRail.dragging && navigationRail.canHide
                anchors.centerIn: railSettings
                width: 44
                height: 44
                radius: 12
                color: navigationRail.overTrash ? "#bd424b" : Qt.alpha("#ff777e", 0.15)
                ControlsImpl.IconImage {
                    anchors.centerIn: parent
                    source: "qrc:/icons/trash.svg"
                    sourceSize: Qt.size(22, 22)
                    color: navigationRail.overTrash ? "white" : "#ff777e"
                }
            }
            Timer {
                id: undoTimer
                interval: 5000
            }
            ToolButton {
                id: railSettings
                visible: !navigationRail.dragging
                ClickCursor {}
                objectName: "settingsButton"
                background: NavigationBackground {
                    motionEnabled: navigationRail.motionEnabled
                    pressed: railSettings.down
                    hoverActive: railSettings.hovered || railSettings.visualFocus
                    ink: railSettings.Material.rippleColor
                }
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: win.footerMargin
                width: 40
                height: 40
                display: AbstractButton.IconOnly
                icon.source: "qrc:/icons/settings.svg"
                icon.color: "#9898a2"
                icon.width: win.navigationIconSize
                icon.height: win.navigationIconSize
                Accessible.name: qsTr("Settings")
                hoverEnabled: true
                HoverHandler {
                    acceptedDevices: PointerDevice.Mouse
                    onHoveredChanged: {
                        if (hovered && win.active && !navigationRail.dragging)
                            navigationTooltip.begin(railSettings, railSettings.Accessible.name)
                        else
                            navigationTooltip.leave(railSettings)
                    }
                }
                onClicked: {
                    navigationTooltip.suppress()
                    notebook.openSettings()
                }
            }
        }

        Rectangle {
            visible: undoTimer.running && !navigation.shown(navigationRail.lastHidden)
            anchors.left: navigationRail.right
            anchors.leftMargin: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: win.footerMargin
            width: Math.min(parent.width - navigationRail.width - 20, undoRow.implicitWidth + 24)
            height: undoRow.implicitHeight + 4
            radius: win.searchRadius
            color: win.surfaceColor
            border.color: win.lineColor
            z: 10
            RowLayout {
                id: undoRow
                anchors.centerIn: parent
                width: parent.width - 24
                Label {
                    Layout.fillWidth: true
                    text: qsTr("%1 hidden").arg(navigation.catalog.find(item => item.page === navigationRail.lastHidden)?.label ?? "")
                    elide: Text.ElideRight
                }
                Button {
                    flat: true
                    text: qsTr("Undo")
                    onClicked: {
                        undoTimer.stop()
                        navigation.setVisible(navigationRail.lastHidden, true)
                    }
                    ClickCursor {}
                }
            }
        }

        SidebarTooltip {
            id: navigationTooltip
            parent: win.contentItem
            rail: navigationRail
        }

        Timer {
            id: dialogue
            objectName: "mascotDialogue"
            interval: 4000
            property string kind
            property int replyIndex: -1
            readonly property var replies: [
                qsTr("Me is here!"), qsTr("What's up?"), qsTr("Hello?"),
                qsTr("Excuse me?"), qsTr("Meow!"), qsTr("It's me!!")
            ]
            readonly property string line: kind === "reply" ? replies[replyIndex]
                : kind === "purr" ? qsTr("(Purring)") : mascot.greeting

            function welcome() {
                if (mascot.visible && !search.field.text && !running) {
                    kind = "welcome"
                    start()
                }
            }

            function answer() {
                if (running && kind === "reply") return
                replyIndex = (replyIndex + 1) % replies.length
                kind = "reply"
                restart()
            }

            function tickle(chance) {
                if (!running && chance < 1 / 7) {
                    kind = "purr"
                    start()
                }
            }
        }

        // Leave the shelves interactive while the floating tool is open.
        MouseArea {
            anchors.fill: parent
            z: 2
            visible: shelfTool.visible
            onWheel: wheel => wheel.accepted = true
        }
        Item {
            id: shelfScene
            function occupied(slot, hanging) {
                return Array.from(children).some(item => item.slot === slot
                    && item.hanging === hanging && item.visible)
            }
            readonly property real mascotLeft: mascot.x - x
            readonly property real mascotScale: mascot.width / 155
            readonly property real sceneWidth: parent.width - x
            visible: win.recentPage
            z: shelfTool.visible ? 3 : 0
            anchors.left: navigationRail.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: mascot.floorMargin
            width: mascot.availableWidth
            height: Math.max(0, scroll.height + mascot.footerSpace - mascot.floorMargin)
            DictionaryShelf {
                id: primaryShelf
                objectName: "dictionaryShelf"
                // The board can sit above Lexicat, including on narrow windows.
                width: Math.min(290 * parent.mascotScale, parent.sceneWidth)
            }
            property ShelfDrag activeDrag: null
            readonly property bool dragging: activeDrag !== null
            property var previewStored: []
            Connections {
                target: notebook
                function onPreviewDecorationsChanged() { shelfScene.previewStored = [] }
            }
            Item {
                id: floorArea
                objectName: "dictionaryFloor"
                // Anchor the sixth slot to the mascot, even when it extends into the footer.
                readonly property real extraLeft: mascot.x - parent.x + mascot.width + 6
                readonly property real leftRoom: Math.max(0, mascot.x - parent.x - 6)
                // If all six slots are to the right, reserve one equal share beside Lexicat.
                readonly property real rightRoom: Math.max(0, parent.width - extraLeft)
                    * backend.shelfSlots / (backend.shelfSlots + 1)
                width: Math.min(Math.max(leftRoom, rightRoom), backend.shelfSlots * 80 * parent.mascotScale)
                x: leftRoom >= rightRoom ? leftRoom - width : extraLeft + pitch
                y: parent.height
                readonly property real boardTop: y
                readonly property real pitch: width / backend.shelfSlots
                readonly property real artScale: Math.min(mascot.width / 155, pitch / 80)
                function slotCenter(index, itemWidth) {
                    if (index === 15) return extraLeft + pitch / 2
                    return x + (Slots.column(index) + 0.5) * pitch
                }
            }
            component Ornament: ShelfDecoration {
                required property bool moving
                required property string toggle
                objectName: toggle
                shelf: Slots.isFloor(slot) ? floorArea : Slots.upper(slot) ? upperShelf : primaryShelf
                visible: shelf.visible && (notebook.previewDecorations
                    ? !shelfScene.previewStored.includes(toggle) : backend.decorations[toggle])
                opacity: moving ? 0 : alphaPercent / 100
            }
            Ornament { id: shelfBooks; kind: "book"; toggle: "shelfBooks"; moving: placement.dragging }
            component SwayingOrnament: Ornament {
                id: swayingArt
                property real swingProgress: 1
                readonly property bool canSwing: visible && !moving && navigationRail.motionEnabled
                onCanSwingChanged: if (!canSwing) { swing.stop(); swingProgress = 1 }
                function sway(cycles) {
                    return 15 * Math.sin(swingProgress * cycles * 2 * Math.PI) * (1 - swingProgress) ** 2
                }
                function nudge() { if (canSwing) swing.restart() }
                NumberAnimation {
                    id: swing
                    target: swayingArt
                    property: "swingProgress"
                    from: 0
                    to: 1
                    duration: 1500
                }
            }
            SwayingOrnament {
                id: shelfMoon
                kind: "moon"
                toggle: "shelfMoon"
                moving: moonPlacement.dragging
                source: ""
                // Split the shared sprite at rest so each string pivots at its own hook.
                component Pendant: Item {
                    id: pendant
                    required property int hook
                    required property real cycles
                    width: shelfMoon.width / 2
                    height: shelfMoon.height
                    clip: true
                    transform: Rotation {
                        origin.x: pendant.hook * shelfMoon.width / 96 - pendant.x
                        objectName: "pendantPivot"
                        angle: shelfMoon.sway(pendant.cycles)
                    }
                    Image {
                        x: -parent.x
                        width: shelfMoon.width
                        height: shelfMoon.height
                        sourceSize: shelfMoon.sourceSize
                        source: visible ? "qrc:/icons/shelf-moon.svg" : ""
                        Accessible.ignored: true
                    }
                }
                Pendant { hook: 27; cycles: 2.5 }
                Pendant { x: width; hook: 72; cycles: 2 }
            }
            Ornament { id: shelfTrophy; kind: "trophy"; toggle: "shelfTrophy"; moving: trophyPlacement.dragging }
            Ornament { id: shelfClock; kind: "clock"; toggle: "shelfClock"; moving: clockPlacement.dragging }
            Ornament { id: shelfVase; kind: "vase"; toggle: "shelfVase"; moving: vasePlacement.dragging }
            Ornament { id: shelfPumpkin; kind: "pumpkin"; toggle: "shelfPumpkin"; moving: pumpkinPlacement.dragging }
            Ornament { id: shelfSnowman; kind: "snowman"; toggle: "shelfSnowman"; moving: snowmanPlacement.dragging }
            SwayingOrnament {
                id: shelfEgg
                kind: "egg"
                toggle: "shelfEgg"
                moving: eggPlacement.dragging
                transformOrigin: Item.Bottom
                rotation: sway(4) * 0.6
            }
            Ornament { id: shelfBookworm; kind: "bookworm"; toggle: "shelfBookworm"; moving: bookwormPlacement.dragging }
            Ornament { id: shelfStack; kind: "stack"; toggle: "shelfStack"; moving: stackPlacement.dragging }
            Ornament { id: shelfFigure; kind: "figure"; toggle: "shelfFigure"; moving: figurePlacement.dragging }
            SwayingOrnament {
                id: shelfCharm
                kind: "charm"
                toggle: "shelfCharm"
                moving: charmPlacement.dragging
                transformOrigin: Item.Top
                rotation: sway(1.5)
            }
            Ornament { id: shelfPinwheel; kind: "pinwheel"; toggle: "shelfPinwheel"; moving: pinwheelPlacement.dragging }
            Ornament { id: shelfFan; kind: "fan"; toggle: "shelfFan"; moving: fanPlacement.dragging }
            Ornament {
                id: shelfChest
                kind: "chest"
                toggle: "shelfChest"
                moving: chestPlacement.dragging
                source: ""
                readonly property bool opened: chestPicker.visible || !!shelfScene.activeDrag?.nearChest
                property real openness: opened ? 1 : 0
                Behavior on openness {
                    enabled: navigationRail.motionEnabled
                    NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                }
                Image {
                    anchors.fill: parent
                    source: visible ? "qrc:/icons/shelf-chest.svg" : ""
                    opacity: 1 - shelfChest.openness
                    Accessible.ignored: true
                }
                Image {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: parent.height * (1 + 0.38 * shelfChest.openness)
                    source: visible ? "qrc:/icons/shelf-chest-open.svg" : ""
                    opacity: shelfChest.openness
                    Accessible.ignored: true
                }
            }
            DictionaryShelf {
                id: upperShelf
                second: true
                objectName: "secondDictionaryShelf"
                width: primaryShelf.width
            }
        }

        component SceneDrag: ShelfDrag {
            anchors.fill: shelfScene
            z: shelfTool.visible || dragging ? 4 : 0.5
            first: primaryShelf
            second: upperShelf
            floorBoard: floorArea
            motionEnabled: navigationRail.motionEnabled
            chest: shelfChest
            onDraggingChanged: {
                if (dragging && decoration === shelfChest) chestPicker.close()
                if (dragging) shelfScene.activeDrag = this
                else if (shelfScene.activeDrag === this) shelfScene.activeDrag = null
            }
            onStoreRequested: {
                if (notebook.previewDecorations)
                    shelfScene.previewStored = shelfScene.previewStored.concat(decoration.toggle)
                else
                    backend.setDecoration(decoration.toggle, 0)
            }
            showTargets: shelfTool.visible && !shelfScene.dragging && !placementPicker.visible
                         && shelfTool.selectedKind === decoration.kind
            onPressCheck: mouse => {
                if (shelfTool.visible || !recentLookups.visible) return
                const point = recentLookups.mapFromItem(decoration, mouse.x, mouse.y)
                if (recentLookups.contains(point)) {
                    const entry = recentEntries.mapFromItem(recentLookups, point)
                    if (recentEntries.childAt(entry.x, entry.y)) mouse.accepted = false
                }
            }
        }

        SceneDrag { id: placement; decoration: shelfBooks }
        SceneDrag { id: moonPlacement; decoration: shelfMoon; onSwingRequested: shelfMoon.nudge() }
        SceneDrag { id: trophyPlacement; decoration: shelfTrophy }
        SceneDrag { id: clockPlacement; decoration: shelfClock }
        SceneDrag { id: vasePlacement; decoration: shelfVase }
        SceneDrag { id: pumpkinPlacement; decoration: shelfPumpkin }
        SceneDrag { id: snowmanPlacement; decoration: shelfSnowman }
        SceneDrag { id: eggPlacement; decoration: shelfEgg; onSwingRequested: shelfEgg.nudge() }
        SceneDrag { id: bookwormPlacement; decoration: shelfBookworm }
        SceneDrag { id: stackPlacement; decoration: shelfStack }
        SceneDrag { id: figurePlacement; decoration: shelfFigure }
        SceneDrag { id: charmPlacement; decoration: shelfCharm; onSwingRequested: shelfCharm.nudge() }
        SceneDrag {
            id: pinwheelPlacement
            decoration: shelfPinwheel
            canSpin: motionEnabled && !backend.decorations.fanPower
            onCanSpinChanged: if (!canSpin) flick.stop()
            onSpinRequested: {
                if (!canSpin) return
                flick.stop()
                flick.to = win.manualAngle + 150
                flick.start()
            }
            NumberAnimation {
                id: flick
                target: win
                property: "manualAngle"
                duration: 700
                easing.type: Easing.OutCubic
            }
        }
        SceneDrag { id: fanPlacement; decoration: shelfFan }
        SceneDrag {
            id: chestPlacement
            decoration: shelfChest
            onOpenRequested: chestPicker.visible ? chestPicker.close() : chestPicker.open()
        }
        ChestPicker {
            id: chestPicker
            parent: shelfChest
            items: shelfTool.stored
            background: NoticeBackground {}
            onSelected: item => {
                placementPicker.entry = item
                placementPicker.open()
            }
        }
        ChestPlacement {
            id: placementPicker
            parent: shelfScene
            first: primaryShelf
            second: upperShelf
            floorBoard: floorArea
            onChosen: (item, slot) => {
                backend.setDecoration(item.key + "Slot", slot)
                if (notebook.previewDecorations)
                    shelfScene.previewStored = shelfScene.previewStored.filter(toggle => toggle !== item.toggle)
                else
                    backend.setDecoration(item.toggle, 1)
            }
        }

        DictionaryMascot {
            id: mascot
            objectName: "dictionaryMascot"
            // Keep the upper ears reachable where the scroll viewport overlaps the scene.
            z: 1
            testTime: notebook.mascotTestTime
            visible: win.recentPage && width > 0
            accent: win.accentColor
            ink: theme.accentForeground
            motionEnabled: navigationRail.motionEnabled

            // Size from the window so wrapping another history row cannot resize the cat.
            readonly property real preferredWidth: Math.max(90, 90 + (win.width - 360) * 65 / 460)
            readonly property real availableWidth: Math.max(0, parent.width - navigationRail.width
                - versionFooter.width - win.pageMargin - 6)
            readonly property real floorMargin: win.footerMargin + versionFooter.height + 10
            readonly property real footerSpace: versionFooter.Layout.topMargin
                + versionFooter.height + win.footerMargin
            width: Math.min(155, preferredWidth, availableWidth, win.height / 4)
            height: width * 115 / 155
            anchors.left: navigationRail.right
            anchors.leftMargin: Math.round((availableWidth - width) * backend.mascotPosition / 100)
            anchors.bottom: parent.bottom
            // The SVG includes about 8% transparent space below the book.
            anchors.bottomMargin: floorMargin - Math.round(height * 0.08)

            Rectangle {
                objectName: "mascotGreeting"
                visible: dialogue.running && !shelfScene.dragging && !shelfTool.visible && !placementPicker.visible
                readonly property real headX: mascot.width * (mascot.sleeping ? 90 : 85) / 155
                width: Math.min(message.implicitWidth + 26, win.width - navigationRail.width - 16)
                height: message.implicitHeight + 14
                x: Math.min(win.width - mascot.x - width - 8,
                            Math.max(navigationRail.width + 8 - mascot.x, headX - width / 2))
                y: -height - 6
                radius: 14
                color: mascot.accent
                Accessible.role: Accessible.AlertMessage
                Accessible.name: message.text

                Rectangle {
                    width: 10
                    height: 10
                    rotation: 45
                    color: parent.color
                    x: Math.max(12, Math.min(parent.width - 22, parent.headX - parent.x - 5))
                    y: parent.height - 6
                }
                Text {
                    id: message
                    anchors.centerIn: parent
                    width: parent.width - 26
                    wrapMode: Text.Wrap
                    horizontalAlignment: Text.AlignHCenter
                    text: dialogue.line
                    color: mascot.ink
                    font.pixelSize: Typography.scaled(15, backend.fontSizePercent, win)
                    font.weight: Font.Medium
                }
            }
            onTickled: dialogue.tickle(Math.random())
            onVisibleChanged: if (!visible) dialogue.stop()
        }

        ColumnLayout {
            anchors.left: navigationRail.right
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.topMargin: win.headerMargin
            spacing: 0

            Item {
                visible: win.currentPage === "dictionary"
                Layout.fillWidth: true
                Layout.topMargin: win.pageGap
                Layout.bottomMargin: 4
                implicitHeight: header.implicitHeight
                // The suggestion list hangs below the search bar and must paint
                // over the results, which are a sibling of this header.
                z: 5

                Column {
                    id: header
                    width: Math.min(parent.width - 2 * win.pageMargin, win.pageWidth)
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: win.headingSearchGap

                    PageHeading {
                        width: parent.width
                        visible: win.currentPage === "dictionary"
                        page: "dictionary"
                        title: qsTr("Dictionary")
                    }

                    RowLayout {
                        id: dictionarySearchRow
                        // The suggestions extend below this row and cover the source buttons.
                        z: 1
                        width: parent.width
                        spacing: 8

                        SearchBar {
                            id: search
                            Layout.fillWidth: true
                            z: 10
                            visible: !win.sentenceMode
                            compact: win.compact
                            maximumSuggestionsHeight: win.height - win.pageTop - dictionarySearchRow.y - y - height
                                - versionFooter.height - versionFooter.Layout.topMargin - win.footerMargin - 12
                            foreground: win.textPrimary
                            hint: win.textSecondary
                            surface: win.surfaceColor
                            line: win.lineColor
                            onSearchRequested: (word) => win.lookup(word)
                            onCallingMascotChanged: if (!callingMascot) dialogue.stop()
                            onMascotCalled: {
                                backend.recordMascotSearch()
                                search.searchCleared()
                                dialogue.answer()
                            }
                            onSearchCleared: {
                                win.sentenceLookup = null
                                backend.search("")
                                scroll.contentItem.contentY = 0
                            }
                        }

                        ScrollView {
                            id: sentenceField
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.min(search.implicitHeight + 2 * sentenceFontMetrics.lineSpacing,
                                Math.max(search.implicitHeight, sentenceInput.contentHeight
                                    + sentenceInput.topPadding + sentenceInput.bottomPadding))
                            visible: win.sentenceMode
                            clip: true
                            contentWidth: availableWidth
                            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                            background: SearchSurface {
                                focused: sentenceInput.activeFocus
                                neutralBorder: true

                                Label {
                                    anchors.left: parent.left
                                    anchors.leftMargin: sentenceInput.leftPadding
                                    anchors.top: parent.top
                                    anchors.topMargin: sentenceInput.topPadding
                                    visible: sentenceInput.length === 0 && sentenceInput.preeditText.length === 0
                                    text: sentenceInput.placeholderText
                                    color: win.textSecondary
                                    font: sentenceInput.font
                                }
                            }

                            TextArea {
                                id: sentenceInput
                                objectName: "aiSentenceInput"
                                FontMetrics {
                                    id: sentenceFontMetrics
                                    font: search.field.font
                                }
                                placeholderText: qsTr("Paste a sentence and press Enter")
                                Accessible.name: qsTr("Sentence to analyze")
                                background: null
                                topInset: 0
                                topPadding: Math.max(0, (search.implicitHeight - sentenceFontMetrics.height) / 2)
                                bottomPadding: topPadding
                                leftPadding: copySentenceInput.x + copySentenceInput.width + 9
                                rightPadding: clearSentenceInput.visible ? clearSentenceInput.width + 10 : 16
                                font: search.field.font
                                wrapMode: TextEdit.Wrap
                                onTextChanged: sentenceCopied.stop()

                                Keys.onPressed: (event) => {
                                    const modified = event.modifiers & (Qt.ShiftModifier | Qt.ControlModifier
                                        | Qt.AltModifier | Qt.MetaModifier)
                                    if (!modified && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                                        event.accepted = true
                                        win.analyzeSentence(false)
                                    }
                                }
                            }
                        }

                        ToolButton {
                            id: copySentenceInput
                            objectName: "copyAiSentenceButton"
                            parent: sentenceField
                            anchors.left: parent.left
                            anchors.leftMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            z: 1
                            width: 32
                            height: 32
                            visible: sentenceField.visible
                            enabled: sentenceInput.length > 0
                            focusPolicy: Qt.TabFocus
                            display: AbstractButton.IconOnly
                            icon.source: sentenceCopied.running ? "qrc:/icons/check.svg" : "qrc:/icons/copy.svg"
                            icon.width: 16
                            icon.height: 16
                            Accessible.name: qsTr("Copy sentence")
                            ClickCursor {}
                            HoverTip {
                                text: parent.Accessible.name
                                visible: parent.hovered && !sentenceCopied.running
                            }
                            onClicked: {
                                if (backend.copySentence(sentenceInput.text))
                                    sentenceCopied.restart()
                            }
                            Timer {
                                id: sentenceCopied
                                interval: 1500
                            }
                        }

                        ToolButton {
                            id: clearSentenceInput
                            objectName: "clearAiSearchButton"
                            parent: sentenceField
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            z: 1
                            width: 32
                            height: 32
                            visible: sentenceField.visible && sentenceInput.length > 0
                            focusPolicy: Qt.TabFocus
                            display: AbstractButton.IconOnly
                            icon.source: "qrc:/icons/clear.svg"
                            icon.width: 16
                            icon.height: 16
                            Accessible.name: qsTr("Clear AI search")
                            ClickCursor {}
                            HoverTip {
                                text: parent.Accessible.name
                                visible: parent.hovered
                            }
                            onClicked: {
                                sentenceInput.clear()
                                sentenceInput.forceActiveFocus()
                            }
                        }

                        ToolButton {
                            id: sentenceToggle
                            objectName: "sentenceToggle"
                            hoverEnabled: true
                            ClickCursor {}
                            Layout.preferredWidth: search.implicitHeight
                            Layout.preferredHeight: search.implicitHeight
                            background: Rectangle {
                                radius: height / 2
                                color: sentenceToggle.checked ? Qt.alpha(win.accentColor, 0.14)
                                    : sentenceToggle.hovered || sentenceToggle.down ? win.lineColor : "transparent"
                                border.color: sentenceToggle.visualFocus ? win.accentColor : "transparent"
                            }
                            Layout.alignment: Qt.AlignTop
                            checkable: true
                            checked: win.sentenceMode
                            icon.source: checked ? "qrc:/icons/sparkle-filled.svg" : "qrc:/icons/sparkle.svg"
                            icon.color: win.accentColor
                            icon.width: 19
                            icon.height: 19
                            Accessible.name: checked ? qsTr("Switch to word search") : qsTr("Switch to AI sentence search")
                            HoverTip {
                                objectName: "sentenceToggleHint"
                                text: sentenceToggle.Accessible.name
                                visible: sentenceToggle.hovered && !sentenceToggle.down
                                delay: 500
                            }
                            onClicked: {
                                win.setSentenceMode(checked)
                                if (checked)
                                    win.analyzeSentence(false)
                            }
                        }
                    }

                    Flow {
                        width: parent.width
                        spacing: 8
                        visible: win.sentenceMode && (win.analyzingSentence || win.hasSentenceAnalysis)

                        Label {
                            visible: win.analyzingSentence
                            text: qsTr("Analyzing…")
                            color: win.textSecondary
                        }

                        Button {
                            ClickCursor {}
                            text: qsTr("Regenerate")
                            visible: win.hasSentenceAnalysis && !win.analyzingSentence
                            enabled: !notebook.modelSettings.busy
                                && sentenceInput.text === win.submittedSentence
                            flat: true
                            onClicked: win.analyzeSentence(true)
                        }
                    }

                    SourceBar {
                        width: parent.width
                        showingAiDefinition: !!win.sentenceFallback
                        showAiBack: !!win.sentenceLookup && win.sentenceTerms.length > 0
                        onAiBackRequested: {
                            if (search.field.text === win.sentenceLookup.sentence)
                                search.setText(win.sentenceLookup.draft)
                            win.setSentenceMode(true)
                        }
                        aiDefinitionAvailable: win.aiDefinitionAvailable
                        showAiRegenerate: win.hasSentenceContext
                        aiRegenerateEnabled: !win.analyzingSentence && !notebook.modelSettings.busy
                            && !!search.field.text.trim()
                        onAiRegenerateRequested: {
                            win.setSentenceMode(true)
                            win.analyzeSentence(true)
                        }
                        onDictionarySelected: (source) => win.selectDictionarySource(source)
                        onAiDefinitionSelected: win.definitionSourceChoice = "ai"
                        visible: !win.sentenceMode
                    }

                }
            }

            RowLayout {
                id: pageHeader
                readonly property bool practiceMenu: win.currentPage === "practice"
                    && (win.previewPage === "practice" || !exercises.item?.section)
                visible: practiceMenu || win.previewPage === "dashboard" || win.previewPage === "store"
                Layout.topMargin: practiceMenu ? win.pageGap : 0
                Layout.preferredWidth: Math.min(win.pageWidth, scroll.availableWidth - 2 * win.pageMargin)
                Layout.fillWidth: false
                Layout.alignment: Qt.AlignHCenter
                PageHeading {
                    Layout.fillWidth: true
                    id: pageTitle
                    page: win.currentPage
                    title: pageHeader.practiceMenu ? qsTr("Practice")
                        : win.previewPage === "store" ? qsTr("Collection") : qsTr("Dashboard preview")
                }
                Button {
                    id: exitPreview
                    objectName: "exitPreview"
                    visible: !!win.previewPage
                    Layout.maximumHeight: pageTitle.implicitHeight
                    verticalPadding: 0
                    topInset: 0
                    bottomInset: 0
                    flat: true
                    text: qsTr("Exit preview")
                    font.pixelSize: Typography.scaled(14, backend.fontSizePercent, win)
                    Material.foreground: theme.accent
                    onClicked: win.finishPreview()
                    Keys.onReturnPressed: click()
                    ClickCursor {}
                }
            }

            ScrollView {
                id: scroll

                function revealAddition(editor, header, footer) {
                    additionScroll.cancel()
                    const flick = contentItem
                    const top = editor.mapToItem(flick.contentItem, 0, 0).y
                    // A stacked source picker alone should not push a short definition out of view.
                    if (top >= flick.contentY + header &&
                        top + editor.inputHeight <= flick.contentY + flick.height - footer) {
                        editor.opacity = 1
                        editor.focusInput()
                        return
                    }
                    const bottom = top + editor.height + footer + 16
                    const start = Math.max(0, top - header - 12)
                    // Prefer the text field when the entire form cannot fit.
                    const target = Math.min(start, Math.max(flick.contentY, bottom - flick.height),
                                            Math.max(0, flick.contentHeight - flick.height))
                    const distance = Math.abs(target - flick.contentY)
                    flick.cancelFlick()
                    if (distance < 1 || !navigationRail.motionEnabled) {
                        flick.contentY = target
                        editor.opacity = 1
                        editor.focusInput()
                        return
                    }
                    additionScroll.editor = editor
                    slide.to = target
                    slide.duration = Math.round(250 + Math.min(300, distance * 0.4))
                    additionScroll.start()
                }

                ParallelAnimation {
                    id: additionScroll
                    property Item editor
                    readonly property bool motionEnabled: navigationRail.motionEnabled
                    onMotionEnabledChanged: if (running && !motionEnabled) complete()
                    onEditorChanged: if (!editor && running) stop()

                    function cancel() {
                        stop()
                        if (editor)
                            editor.opacity = 1
                        editor = null
                    }

                    NumberAnimation {
                        id: slide
                        target: scroll.contentItem
                        property: "contentY"
                        easing.type: Easing.InOutCubic
                    }
                    SequentialAnimation {
                        PauseAnimation { duration: Math.floor(slide.duration / 2) }
                        NumberAnimation {
                            target: additionScroll.editor
                            property: "opacity"
                            to: 1
                            duration: Math.ceil(slide.duration / 2)
                            easing.type: Easing.InOutCubic
                        }
                    }
                    onFinished: {
                        if (editor && editor.visible)
                            editor.focusInput()
                        editor = null
                    }
                }

                Connections {
                    target: additionScroll.editor
                    function onVisibleChanged() {
                        if (!additionScroll.editor?.visible)
                            additionScroll.cancel()
                    }
                }
                Connections {
                    target: scroll.contentItem
                    function onMovementStarted() { additionScroll.cancel() }
                }
                WheelHandler {
                    enabled: additionScroll.running
                    target: null
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    blocking: false
                    onWheel: event => {
                        additionScroll.cancel()
                        event.accepted = false
                    }
                }

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.topMargin: pageHeader.practiceMenu ? 8
                    : win.currentPage === "dictionary" ? (win.shortWindow ? 8 : 20) : win.pageGap - 8
                clip: true
                contentWidth: availableWidth
                contentHeight: page.height
                Layout.bottomMargin: versionFooter.visible ? 0 : win.footerMargin
                Binding {
                    target: scroll.contentItem
                    property: "interactive"
                    when: win.usesPanelScrolling
                    value: false
                }
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                ScrollBar.vertical: ScrollBar {
                    id: pageScrollBar
                    onPressedChanged: if (pressed) additionScroll.cancel()
                    orientation: Qt.Vertical
                    anchors.top: scroll.top
                    anchors.bottom: scroll.bottom
                    anchors.right: scroll.right
                    policy: win.usesPanelScrolling
                        ? ScrollBar.AlwaysOff : ScrollBar.AsNeeded
                    minimumSize: 0.07
                    implicitWidth: 16
                    padding: 3

                    background: Rectangle {
                        visible: pageScrollBar.size < 1
                        color: win.surfaceColor
                        radius: 4
                    }

                    contentItem: Rectangle {
                        visible: pageScrollBar.size < 1
                        color: pageScrollBar.pressed || pageScrollBar.hovered ? win.accentColor : win.textSecondary
                        radius: 5
                    }
                }

                Item {
                    id: page
                    width: scroll.availableWidth
                    height: win.usesPanelScrolling ? scroll.availableHeight
                        : (win.currentPage === "notepad" ? writingNotebook.height
                           : win.currentPage === "practice" ? exercises.height
                           : win.currentPage === "dashboard" ? dashboard.height + dashboard.y - 8
                           : win.currentPage === "wordmap" ? wordMap.height
                           : win.currentPage === "store" ? store.height
                           : win.sentenceMode ? (win.analyzingSentence ? 0 : analysisResults.height) : contentColumn.height)
                          + 8

                    NotebookView {
                        id: notebook
                        onArrangeRequested: shelfTool.open()
                        deferListRefresh: win.currentPage === "dictionary" && !linkedWordDrawer.visible
                                          && !settingsOpen && win.visible
                        onPreviewRequested: pageId => win.startPreview(pageId)
                        onEssayRequested: {
                            win.currentPage = "practice"
                            exercises.loadIfNeeded()
                            if (exercises.item)
                                exercises.item.section = "essay"
                        }
                        onNoticeRequested: kind => {
                            if (kind === "update") updatePreview.open()
                            else if (kind === "notes" || kind === "next") {
                                notesPreview.nextRelease = kind === "next"
                                notesPreview.open()
                            }
                        }
                        navigationModel: navigation
                        sentenceEditors: sharedSentenceEditors
                        headingSearchGap: win.headingSearchGap
                        viewportHeight: Math.max(0, scroll.availableHeight - y)
                        // Spend spare margin before folding the list. The rail narrows
                        // inside this range, so both sides of its breakpoint still fit.
                        readonly property real contentMargin: Math.max(win.compactPageMargin,
                            Math.min(win.desktopPageMargin, (page.width - sideBySideWidth) / 2))
                        width: Math.min(win.pageWidth, page.width - 2 * contentMargin)
                        x: (page.width - width) / 2
                        y: 8
                        visible: win.currentPage === "wordbook"
                        onLookupRequested: (word) => win.lookup(word)
                        onWordLinkActivated: (word) => notebook.openWord(word)
                        onFamilyRequested: (family) => win.openWordFamily(family)
                        onStartFamilyRequested: (word) => win.startWordFamily(word)
                    }

                    Loader {
                        id: store
                        width: Math.min(win.previewPage === "store" ? 320 : win.pageWidth, page.width - 2 * win.pageMargin)
                        x: (page.width - width) / 2
                        y: 8
                        active: win.currentPage === "store"
                        sourceComponent: DecorationStore {
                            preview: notebook.previewDecorations
                            replay: win.previewPage === "store"
                            motionEnabled: navigationRail.motionEnabled
                        }
                    }

                    Loader {
                        id: wordMap
                        objectName: "wordMapLoader"
                        width: Math.min(win.pageWidth, page.width - 2 * win.pageMargin)
                        x: (page.width - width) / 2
                        y: 8
                        readonly property bool available: navigation.shown("wordmap")
                        visible: available && win.currentPage === "wordmap"
                        // Keep an unfinished family while switching tabs. Disabling
                        // the feature releases its page and all of its bindings.
                        property bool visited: false
                        onAvailableChanged: if (!available) visited = false
                        onVisibleChanged: if (visible) visited = true
                        active: available && (visible || visited)
                        source: "WordMap.qml"
                        onLoaded: item.entries = Qt.binding(() => visible ? Array.from(backend.notebook) : [])

                        Connections {
                            target: wordMap.item
                            function onWordRequested(word) {
                                win.currentPage = "wordbook"
                                notebook.openWord(word)
                            }
                        }
                    }

                    // Resolve the QML files only on first use. Keep ongoing
                    // writing and practice sessions intact across tab changes.
                    component SessionPage: Loader {
                        id: session
                        required property url pageSource
                        width: Math.min(win.pageWidth, page.width - 2 * win.pageMargin)
                        x: (page.width - width) / 2
                        y: 8

                        function loadIfNeeded() {
                            if (visible && status === Loader.Null)
                                setSource(pageSource, { modelSettings: notebook.modelSettings })
                        }
                        Component.onCompleted: loadIfNeeded()
                        onVisibleChanged: loadIfNeeded()
                        Connections {
                            target: session.item
                            function onScrollRequested(position) {
                                const flick = scroll.contentItem
                                flick.contentY = Math.min(session.y + position, Math.max(0, page.height - flick.height))
                            }
                        }
                    }

                    SessionPage {
                        id: writingNotebook
                        objectName: "notepadLoader"
                        pageSource: "WritingNotebook.qml"
                        readonly property bool available: navigation.shown("notepad")
                        visible: available && win.currentPage === "notepad"
                        onAvailableChanged: if (!available && item && !item.refiningDraft && !item.refinement) source = ""
                    }

                    SessionPage {
                        id: exercises
                        objectName: "practiceLoader"
                        pageSource: "Practice.qml"
                        visible: win.currentPage === "practice" && (navigation.shown("practice") || win.previewPage === "practice")
                        onLoaded: {
                            item.preview = Qt.binding(() => win.previewPage === "practice")
                            item.viewportHeight = Qt.binding(() => scroll.availableHeight - 16)
                        }
                        Connections {
                            target: exercises.item
                            function onLookupRequested(term) { win.lookup(term) }
                        }
                    }

                    Loader {
                        id: dashboard
                        width: Math.min(win.pageWidth, page.width - 2 * win.pageMargin)
                        x: (page.width - width) / 2
                        readonly property bool showDashboard: win.previewPage !== "dashboard" && backend.calendarUnlocked && !backend.calendarNotice
                        y: showDashboard ? 8 : Math.max(16, (scroll.availableHeight - height) / 2)
                        visible: win.currentPage === "dashboard"
                        active: visible
                        sourceComponent: showDashboard ? dashboardView : calendarLock
                        Component { id: dashboardView; Dashboard { wordbook: notebook } }
                        Component {
                            id: calendarLock
                            CalendarLock {
                                previewLocked: win.previewPage === "dashboard"
                                motionEnabled: navigationRail.motionEnabled
                            }
                        }
                    }

                    Column {
                        id: analysisResults
                        width: Math.min(win.pageWidth, page.width - 2 * win.pageMargin)
                        x: (page.width - width) / 2
                        y: 8
                        spacing: 8
                        visible: win.currentPage === "dictionary" && win.sentenceMode && !win.analyzingSentence

                        Label {
                            width: parent.width
                            visible: text.length > 0
                            text: win.sentenceError || (win.hasSentenceAnalysis && !win.sentenceTerms.length
                                ? qsTr("No useful terms found.") : "")
                            color: win.sentenceError ? "#ff9ba0" : win.textSecondary
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                        }

                        Repeater {
                            model: win.sentenceTerms

                            ItemDelegate {
                                id: termRow
                                required property var modelData
                                width: analysisResults.width
                                Accessible.name: modelData.term
                                enabled: !win.analyzingSentence
                                ClickCursor {}
                                onClicked: win.lookup(modelData.term, "", modelData.meaning)

                                contentItem: Column {
                                    spacing: 4

                                    Label {
                                        width: parent.width
                                        text: termRow.modelData.term
                                        color: win.accentColor
                                        textFormat: Text.PlainText
                                        wrapMode: Text.Wrap
                                        font.weight: Font.DemiBold
                                    }

                                    Label {
                                        width: parent.width
                                        text: termRow.modelData.meaning
                                        color: win.textSecondary
                                        textFormat: Text.PlainText
                                        wrapMode: Text.Wrap
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        id: contentColumn
                        transformOrigin: Item.TopLeft

                        WordTransition {
                            id: dictionaryTransition
                            surface: contentColumn
                            word: ""
                            readonly property string resultWord:
                                backend.status === "found" || backend.status === "missing" || win.sentenceFallback
                                    ? backend.word : ""

                            onResultWordChanged: Qt.callLater(syncResultWord)

                            function syncResultWord() {
                                dictionaryTransition.word = resultWord
                            }
                        }
                        width: Math.min(win.pageWidth, page.width - 2 * win.pageMargin)
                        x: (page.width - width) / 2
                        y: 8
                        spacing: 24
                        visible: win.currentPage === "dictionary" && !win.sentenceMode

                        Column {
                            width: parent.width
                            spacing: 18
                            visible: backend.status === "idle"

                            Column {
                                width: parent.width
                                spacing: 10
                                visible: backend.history.length > 0

                                Item {
                                    width: parent.width
                                    height: 20

                                    Text {
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: qsTr("Recent")
                                        color: win.accentColor
                                        font.pixelSize: Typography.scaled(Typography.sectionLabelSize, backend.fontSizePercent, Window.window)
                                        font.weight: Font.Medium
                                    }

                                    Text {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: qsTr("Clear")
                                        color: clearMouse.containsMouse ? Qt.lighter(win.textSecondary, 1.15)
                                            : win.textSecondary
                                        font.pixelSize: Typography.scaled(12, backend.fontSizePercent, Window.window)

                                        MouseArea {
                                            id: clearMouse
                                            anchors.fill: parent
                                            anchors.margins: -4
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: backend.clearHistory()
                                        }
                                    }
                                }

                                ScrollView {
                                    id: recentLookups
                                    opacity: placementPicker.visible ? 0.15 : 1
                                    objectName: "recentLookups"
                                    // In short windows, fit the last usable row beside tall decorations.
                                    readonly property point rowBounds: {
                                        const full = parent.width
                                        if (!shelfScene.visible || viewportHeight - reserved >= height)
                                            return Qt.point(0, full)
                                        const limit = viewportHeight - height + mascot.footerSpace
                                        const left = parent.mapToItem(shelfScene, 0, 0).x
                                        let start = full
                                        let end = 0
                                        for (const item of shelfScene.children) {
                                            if (!item.visible || mascot.floorMargin + shelfScene.height - item.y <= limit)
                                                continue
                                            start = Math.min(start, item.x - left - 10)
                                            end = Math.max(end, item.x + item.width - left + 10)
                                        }
                                        if (Math.max(start, full - end) < 80) return Qt.point(0, full)
                                        return start >= full - end ? Qt.point(0, start) : Qt.point(end, full - end)
                                    }
                                    x: rowBounds.x
                                    width: rowBounds.y
                                    // Reserve the part above the footer, keeping a row usable in short windows.
                                    readonly property real viewportHeight: Math.max(0, page.height - contentColumn.y - y - 10)
                                    readonly property real reserved: {
                                        let bottomSpace = mascot.height + mascot.anchors.bottomMargin
                                        if (shelfScene.visible) {
                                            for (const item of shelfScene.children) {
                                                if (item.visible)
                                                    bottomSpace = Math.max(bottomSpace, mascot.floorMargin + shelfScene.height - item.y)
                                            }
                                        }
                                        return Math.max(0, bottomSpace - mascot.footerSpace)
                                    }
                                    height: {
                                        const room = Math.max(40, viewportHeight - reserved)
                                        const row = historyItems.count ? historyItems.itemAt(0)?.height : 0
                                        if (!row) return Math.min(viewportHeight, room)
                                        const gap = recentEntries.spacing
                                        const rows = Math.max(1, Math.floor((room + gap) / (row + gap)))
                                        return Math.min(viewportHeight, rows * (row + gap) - gap)
                                    }
                                    contentWidth: availableWidth
                                    contentHeight: recentEntries.implicitHeight
                                    clip: true
                                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                                    ScrollBar.vertical.policy: ScrollBar.AlwaysOff

                                    Flow {
                                        id: recentEntries
                                        width: recentLookups.availableWidth
                                        spacing: 8

                                        Repeater {
                                            id: historyItems
                                            model: backend.history

                                            delegate: Rectangle {
                                                width: Math.min(parent.width, wordText.implicitWidth + 20)
                                                height: Math.max(28, wordText.implicitHeight + 10)
                                                radius: 6
                                                color: wordMouse.containsMouse ? "#202028" : win.surfaceColor

                                                Text {
                                                    id: wordText
                                                    width: parent.width - 20
                                                    anchors.centerIn: parent
                                                    elide: Text.ElideRight
                                                    textFormat: Text.PlainText
                                                    text: modelData
                                                    color: win.textSecondary
                                                    font.pixelSize: Typography.scaled(13, backend.fontSizePercent, Window.window)
                                                }

                                                MouseArea {
                                                    id: wordMouse
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: win.lookup(modelData)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Row {
                            width: parent.width
                            spacing: 12
                            visible: backend.status === "loading" && !win.sentenceFallback

                            BusyIndicator {
                                width: 22
                                height: 22
                                running: backend.status === "loading"
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: qsTr("Searching…")
                                color: win.textSecondary
                                font.pixelSize: Typography.scaled(15, backend.fontSizePercent, Window.window)
                            }
                        }

                        Column {
                            width: parent.width
                            spacing: 12
                            visible: backend.status === "missing" || !!win.sentenceFallback

                            Text {
                                width: parent.width
                                text: win.sentenceFallback ? backend.word
                                    : qsTr("No definitions found for “%1”.").arg(backend.word)
                                textFormat: Text.PlainText
                                color: win.textPrimary
                                font.pixelSize: Typography.scaled(22, backend.fontSizePercent, Window.window)
                                font.weight: Font.Medium
                                wrapMode: Text.Wrap
                                horizontalAlignment: win.textAlign
                            }

                            Column {
                                width: parent.width
                                visible: win.sentenceFallback.length > 0
                                spacing: 6

                                Text {
                                    width: parent.width
                                    text: qsTr("AI definition in context")
                                    color: win.accentColor
                                    font.pixelSize: Typography.scaled(13, backend.fontSizePercent, Window.window)
                                    font.weight: Font.Medium
                                    wrapMode: Text.Wrap
                                }

                                SentenceNotes {
                                    id: aiDefinitionNotes
                                    onAdditionReady: editor => scroll.revealAddition(editor, 0, 0)
                                    sentenceEditors: sharedSentenceEditors
                                    width: parent.width
                                    word: backend.word
                                    definition: win.sentenceFallback
                                    addBesideDefinition: true
                                    sentenceIndex: notebook.sentenceIndex
                                    linkRevision: notebook.linkRevision
                                    onWordLinkActivated: (word) => linkedWordDrawer.showWord(word)
                                    readonly property var savedSense: backend.dictionarySenses.find(sense =>
                                        !sense.partOfSpeech && sense.definition === definition)
                                    sentences: savedSense?.sentences ?? []
                                    sentenceSources: savedSense?.sentenceSources ?? ({})

                                    definitionContent: SelectableDefinition {
                                        markup: aiDefinitionNotes.linkedDefinition(aiDefinitionNotes.definition)
                                        color: win.textPrimary
                                        font.pixelSize: Typography.scaled(16, backend.fontSizePercent, Window.window)
                                        onLinkActivated: (link) => linkedWordDrawer.showWord(decodeURIComponent(link))
                                    }
                                }
                            }

                            Text {
                                width: parent.width
                                visible: backend.status === "missing" && !backend.spellingHint.length && (!win.sentenceFallback
                                    || backend.phraseMatches.length > 0 || backend.lookingForPhraseMatches)
                                text: backend.phraseMatches.length ? qsTr("Possible matches")
                                    : backend.lookingForPhraseMatches ? qsTr("Looking for possible matches…")
                                    : qsTr("Check the spelling, or try another source.")
                                color: win.textSecondary
                                font.pixelSize: Typography.scaled(15, backend.fontSizePercent, Window.window)
                                wrapMode: Text.Wrap
                                horizontalAlignment: win.textAlign
                            }

                            Text {
                                width: parent.width
                                visible: backend.status === "missing" && backend.spellingHint.length > 0
                                text: qsTr("Did you mean: %1").arg(
                                    '<a href="correction"><i>' + backend.spellingHint + '</i></a>')
                                textFormat: Text.StyledText
                                color: win.textSecondary
                                linkColor: win.accentColor
                                wrapMode: Text.Wrap
                                onLinkActivated: win.lookup(backend.spellingHint, backend.source)
                                HoverHandler {
                                    cursorShape: parent.hoveredLink ? Qt.PointingHandCursor : Qt.ArrowCursor
                                }
                            }

                            Repeater {
                                model: backend.status === "missing" ? backend.phraseMatches : []
                                delegate: ItemDelegate {
                                    ClickCursor {}
                                    id: phraseMatch
                                    required property string modelData
                                    width: parent.width
                                    text: modelData
                                    contentItem: Text {
                                        text: phraseMatch.text
                                        textFormat: Text.PlainText
                                        color: win.textPrimary
                                        font.pixelSize: Typography.scaled(16, backend.fontSizePercent, Window.window)
                                        wrapMode: Text.Wrap
                                    }
                                    onClicked: win.lookup(modelData, "wiktionary")
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width
                            implicitHeight: errorColumn.implicitHeight + 40
                            visible: backend.status === "error" && !win.sentenceFallback
                            radius: Math.min(10, theme.radius)
                            color: win.surfaceColor
                            border.width: 1
                            border.color: win.lineColor

                            Column {
                                id: errorColumn
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.margins: 20
                                spacing: 16

                                Text {
                                    width: parent.width
                                    text: backend.error
                                    color: win.textPrimary
                                    font.pixelSize: Typography.scaled(15, backend.fontSizePercent, Window.window)
                                    wrapMode: Text.Wrap
                                    horizontalAlignment: win.textAlign
                                }

                                Rectangle {
                                    width: retryLabel.implicitWidth + 28
                                    height: 34
                                    radius: Math.min(6, theme.radius)
                                    color: retryMouse.containsMouse ? Qt.lighter(win.accentColor, 1.12) : win.accentColor

                                    Text {
                                        id: retryLabel
                                        anchors.centerIn: parent
                                        text: qsTr("Try again")
                                        color: theme.accentForeground
                                        font.pixelSize: Typography.scaled(13, backend.fontSizePercent, Window.window)
                                        font.weight: Font.Medium
                                    }

                                    MouseArea {
                                        id: retryMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: backend.retry()
                                    }
                                }
                            }
                        }

                        Column {
                            width: parent.width
                            spacing: win.compact ? 18 : 30
                            visible: backend.status === "found" && !win.sentenceFallback

                            Column {
                                width: parent.width
                                spacing: 4
                                visible: backend.correctedFrom.length > 0

                                Text {
                                    width: parent.width
                                    text: qsTr("These are results for %1").arg('<i>' + (backend.correctedFrom.length ? backend.word : '') + '</i>')
                                    textFormat: Text.StyledText
                                    color: win.textSecondary
                                    wrapMode: Text.Wrap
                                }

                                Text {
                                    width: parent.width
                                    text: qsTr("Search instead for %1").arg(
                                        '<a href="original">' + backend.correctedFrom + '</a>')
                                    textFormat: Text.StyledText
                                    color: win.textSecondary
                                    linkColor: win.accentColor
                                    wrapMode: Text.Wrap
                                    onLinkActivated: {
                                        search.setText(backend.correctedFrom)
                                        backend.searchOriginalSpelling()
                                    }
                                    HoverHandler {
                                        cursorShape: parent.hoveredLink ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    }
                                }
                            }

                            ResultView {
                                id: dictionaryResult
                                objectName: "dictionaryResult"
                                onAdditionReady: (editor, header, footer) => scroll.revealAddition(editor, header, footer)
                                readonly property real pageOffset: contentColumn.y + parent.y + y
                                viewportTop: scroll.contentItem.contentY - pageOffset
                                viewportHeight: scroll.availableHeight
                                onSectionFolded: top => {
                                    const flick = scroll.contentItem
                                    const start = pageOffset + top - pinnedHeight
                                    if (start < flick.contentY) {
                                        flick.cancelFlick()
                                        flick.contentY = Math.max(0, start - 8)
                                    }
                                }
                                sentenceEditors: sharedSentenceEditors
                                modelSettings: notebook.modelSettings
                                width: parent.width
                                compact: win.compact
                                word: backend.word
                                entries: backend.entries
                                contextMeaning: win.sentenceLookup?.term === backend.word
                                    ? win.sentenceLookup.meaning : ""
                                contextSentence: win.sentenceLookup?.sentence ?? ""
                                linkRevision: notebook.linkRevision
                                onWordLinkActivated: (word) => linkedWordDrawer.showWord(word)
                                foreground: win.textPrimary
                                hint: win.textSecondary
                                surface: win.surfaceColor
                                line: win.lineColor
                                onLookupRequested: (word) => win.lookup(word)
                            }

                            Button {
                                ClickCursor {}
                                flat: true
                                visible: dictionaryResult.canFocusDefinition
                                text: dictionaryResult.showAllDefinitions ? qsTr("Show closest definition")
                                    : qsTr("Show all definitions")
                                onClicked: dictionaryResult.showAllDefinitions = !dictionaryResult.showAllDefinitions
                            }

                            Text {
                                width: parent.width
                                text: qsTr("Definitions from %1").arg(qsTr(backend.sourceName))
                                color: sourceMouse.containsMouse ? win.accentColor : win.textSecondary
                                font.pixelSize: Typography.scaled(13, backend.fontSizePercent, Window.window)
                                font.underline: sourceMouse.containsMouse
                                wrapMode: Text.Wrap
                                horizontalAlignment: win.textAlign

                                MouseArea {
                                    id: sourceMouse
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Qt.openUrlExternally(backend.sourcePage)
                                }
                            }
                        }
                    }
                }
            }

            Row {
                id: versionFooter
                objectName: "versionFooter"
                visible: win.currentPage !== "wordbook" || win.height >= 400
                Layout.alignment: Qt.AlignRight
                Layout.rightMargin: win.pageMargin
                Layout.topMargin: win.shortWindow ? 26 : 34
                Layout.bottomMargin: win.footerMargin
                spacing: 6

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "LEXICAT"
                    color: Qt.alpha(win.textSecondary, 0.65)
                    font.pixelSize: Typography.scaled(11, backend.fontSizePercent, Window.window)
                    font.weight: Font.Medium
                    font.letterSpacing: 1.6
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Qt.application.version
                    font.family: lexiconCountDigitFamily
                    color: Qt.alpha(win.textSecondary, 0.55)
                    font.pixelSize: Typography.scaled(10, backend.fontSizePercent, Window.window)
                }
            }
        }

    }

    StorageNotice {
        id: storageNotice
        onClosed: {
            if (backend.whatsNew) whatsNewDialog.open()
            else dialogue.welcome()
        }
    }

    Component.onCompleted: {
        if (!navigation.shown(currentPage))
            currentPage = navigation.visiblePages[0].page
        if (backend.storageUpgraded || backend.backupWarning)
            Qt.callLater(() => storageNotice.open())
        else if (backend.whatsNew)
            Qt.callLater(() => whatsNewDialog.open())
        else if (currentPage === "dictionary") {
            search.focusField()
            Qt.callLater(dialogue.welcome)
        }
        backend.enableAutomaticWordForms()
    }
}
