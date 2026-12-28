import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl as ControlsImpl
import QtQuick.Layouts
import "Typography.js" as Typography

Column {
    id: menu
    readonly property var exercises: [
        { id: "match", title: qsTr("Meaning Match"), icon: "list",
          description: qsTr("Match a definition to a Wordbook word using your saved sentences.") },
        { id: "sentence", title: qsTr("Sentence Writing"), icon: "spell-check",
          description: qsTr("Use a Wordbook word in context and get feedback.") },
        { id: "essay", title: qsTr("Essay Writing"), icon: "edit",
          description: qsTr("Build an essay in stages with guided questions.") }
    ]
    property int previewCount: -1
    readonly property bool preview: previewCount >= 0
    readonly property int recorded: preview ? previewCount : status.recorded
    signal chosen(string section)
    readonly property PracticeStatus status: PracticeStatus {}
    readonly property int maximumGoal: status.matchGoal
    readonly property bool sentenceUnlocked: recorded >= status.sentenceGoal
    readonly property bool matchUnlocked: recorded >= status.matchGoal
    spacing: 16

    component ExerciseLock: MilestoneLock {
        width: parent.width
        instruction: qsTr("Record %1 distinct words").arg(goal)
    }

    component ExerciseOption: ItemDelegate {
        id: option
        required property string exerciseId
        readonly property var modelData: menu.exercises.find(item => item.id === exerciseId)
        width: parent.width
        padding: 16
        hoverEnabled: true
        readonly property bool fresh: menu.preview ? exerciseId !== "essay"
            : exerciseId === "sentence" ? status.newSentence : exerciseId === "match" && status.newMatch
        Accessible.name: fresh ? qsTr("%1, new").arg(modelData.title) : modelData.title
        Accessible.description: modelData.description
        enabled: !menu.preview
        onClicked: {
            if (menu.preview || !visible) return
            if (fresh) backend.markPracticeOpened(exerciseId)
            menu.chosen(exerciseId)
        }
        text: modelData.title
        Keys.onReturnPressed: click()
        ClickCursor {}

        background: Rectangle {
            radius: Window.window.searchRadius
            color: option.hovered || option.down || option.visualFocus
                ? Qt.tint(Window.window.surfaceColor, Qt.alpha(theme.accent, 0.09))
                : Window.window.surfaceColor
            border.color: option.visualFocus ? theme.accent : "transparent"
        }

        contentItem: RowLayout {
            spacing: 14
            ControlsImpl.IconImage {
                source: "qrc:/icons/" + option.modelData.icon + ".svg"
                sourceSize: Qt.size(22, 22)
                color: theme.accent
            }
            Label {
                text: option.modelData.title
                color: Window.window.textPrimary
                font.pixelSize: Typography.scaled(17, backend.fontSizePercent, Window.window)
                wrapMode: Text.Wrap
            }
            Label {
                objectName: option.exerciseId + "NewBadge"
                visible: option.fresh
                text: qsTr("NEW")
                font.pixelSize: Typography.scaled(13, backend.fontSizePercent, Window.window)
                color: theme.accent
                Layout.minimumWidth: implicitWidth
            }
            Item { Layout.fillWidth: true }
            ControlsImpl.IconImage {
                source: "qrc:/icons/chevron-right.svg"
                sourceSize: Qt.size(17, 17)
                color: Window.window.textSecondary
                mirror: Qt.application.layoutDirection === Qt.RightToLeft
            }
        }
    }

    ExerciseLock {
        objectName: "sentenceWritingLock"
        visible: !menu.sentenceUnlocked
        goal: status.sentenceGoal
        progress: menu.recorded
        title: qsTr("Sentence Writing")
        progressName: "sentenceProgress"
    }
    ExerciseLock {
        objectName: "meaningMatchLock"
        visible: menu.sentenceUnlocked && !menu.matchUnlocked
        goal: status.matchWords
        progress: Math.max(0, menu.recorded - status.sentenceGoal)
        title: qsTr("Meaning Match")
        progressName: "matchProgress"
    }
    ExerciseOption {
        exerciseId: "match"
        visible: menu.matchUnlocked
    }
    ExerciseOption {
        exerciseId: "sentence"
        visible: menu.sentenceUnlocked
    }
    ExerciseOption { exerciseId: "essay" }
}
