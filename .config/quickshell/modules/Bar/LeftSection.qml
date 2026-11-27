// The bar's left section

import "./widgets/"
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

Item {
    id: root

    property alias rect: rect
    property var monitor
    property bool shouldShow: row.children.length > 0

    visible: shouldShow
    onShouldShowChanged: {
        if (!shouldShow)
            animTimer.running = true;
        else
            root.visible = true;
        root.opacity = shouldShow ? 1 : 0;
    }

    Timer {
        id: animTimer

        interval: Config.duration.animations
        onTriggered: {
            root.visible = root.shouldShow;
        }
    }

    Corner {
        anchors.left: parent.left
        y: parent.height
        angle: 90
    }

    Rectangle {
        id: rect

        anchors.left: parent.left
        width: row.implicitWidth + Config.spacing.barHPadding * 2
        height: parent.height
        bottomRightRadius: Config.size.rounding
        color: Config.clr.bg

        Behavior on width {
            NumberAnimation {
                duration: Config.duration.animations
                easing.type: Easing.InOutQuad
            }

        }

    }

    RowLayout {
        id: row

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Config.spacing.barHPadding
        height: parent.height - Config.spacing.barVPadding * 2
        spacing: Config.spacing.barComp

        Text {
            id: clock

            text: Clock.fmtTime("hh:mm")
        }

        Stopwatch {
        }

        Focus {
        }

    }

    Corner {
        anchors.top: parent.top
        x: rect.width
        angle: 90
    }

    Behavior on opacity {
        NumberAnimation {
            duration: Config.duration.animations
        }

    }

}
