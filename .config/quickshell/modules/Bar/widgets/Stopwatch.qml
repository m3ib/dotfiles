import QtQuick

import qs.components
import qs.services

Clickable {
  id: root

  implicitWidth: rect.width
  implicitHeight: rect.height

  visible: Clock.stopwatch !== 0

  Rectangle {
    id: rect

    width: row.implicitWidth + Config.spacing.labelHPadding*2
    height: row.implicitHeight
    anchors.fill: parent
    color: Clock.stopwatchRunning ? Config.clr.primary : "transparent"
    radius: Config.size.rounding

    Behavior on color {
      ColorAnimation { duration: Config.duration.animations; easing.type: Easing.InOutQuad }
    }
  }

  area.acceptedButtons: Qt.LeftButton | Qt.RightButton
  area.onClicked: (event) => {
    if (event.button === Qt.LeftButton) {
      Clock.toggleStopwatch()
    } else if (event.button === Qt.RightButton) {
      Clock.resetStopwatch()
    }
  }

  Row {
    id: row

    anchors.centerIn: parent
    spacing: Config.spacing.icon

    Icon {
      id: icon

      text: ""
      anchors.verticalCenter: parent.verticalCenter
    }

    Text {
      id: txt

      text: Clock.fmtDuration(Clock.stopwatch)
      anchors.verticalCenter: parent.verticalCenter
    }
  }
}
