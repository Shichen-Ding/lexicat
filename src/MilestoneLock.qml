import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl as ControlsImpl
import QtQuick.Layouts
import "Typography.js" as Typography

Rectangle {
    id: lock
    required property int goal
    required property int progress
    required property string title
    required property string instruction
    property bool compact: false
    property string progressName
    implicitWidth: details.implicitWidth + (compact ? 0 : 32)
    implicitHeight: details.implicitHeight + (compact ? 6 : 26)
    radius: Window.window.searchRadius
    color: compact ? "transparent" : Window.window.surfaceColor
    Accessible.role: Accessible.StaticText
    Accessible.name: qsTr("%1 locked. %2. %3").arg(title).arg(instruction).arg(count.text)

    RowLayout {
        id: details
        anchors.fill: parent
        anchors.leftMargin: lock.compact ? 0 : 16
        anchors.rightMargin: lock.compact ? 0 : 16
        spacing: lock.compact ? 7 : 14
        ControlsImpl.IconImage {
            source: "qrc:/icons/lock.svg"
            sourceSize: lock.compact ? Qt.size(16, 16) : Qt.size(20, 20)
            color: Qt.alpha(Window.window.textSecondary, 0.7)
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 7
            Label {
                id: requirement
                Layout.fillWidth: true
                horizontalAlignment: lock.compact ? Text.AlignHCenter : Text.AlignLeft
                text: lock.instruction
                font.pixelSize: Typography.scaled(lock.compact ? 14 : 15, backend.fontSizePercent, Window.window)
                color: Window.window.textSecondary
                wrapMode: Text.Wrap
            }
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 4
                radius: 2
                color: Qt.alpha(Window.window.textSecondary, 0.16)
                Rectangle {
                    objectName: "milestoneFill"
                    width: parent.width * Math.min(1, lock.progress / lock.goal)
                    height: parent.height
                    radius: parent.radius
                    color: Qt.alpha(Window.window.textSecondary, 0.65)
                }
            }
        }
        Label {
            id: count
            objectName: lock.progressName
            text: lock.progress + "/" + lock.goal
            font: requirement.font
            color: Window.window.textSecondary
        }
    }
}
