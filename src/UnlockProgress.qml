import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Typography.js" as Typography

ColumnLayout {
    id: progress
    required property string label
    required property int recorded
    required property int goal
    spacing: 9
    RowLayout {
        Layout.fillWidth: true
        Label {
            Layout.fillWidth: true
            text: progress.label
            font.pixelSize: Typography.scaled(15, backend.fontSizePercent, Window.window)
            wrapMode: Text.Wrap
        }
        Label {
            text: progress.recorded + "/" + progress.goal
            color: Window.window.textSecondary
            font.pixelSize: Typography.scaled(14, backend.fontSizePercent, Window.window)
        }
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 4
        radius: 2
        color: Window.window.lineColor
        Rectangle {
            height: parent.height
            width: parent.width * Math.min(1, progress.recorded / progress.goal)
            radius: parent.radius
            color: theme.accent
        }
    }
}
