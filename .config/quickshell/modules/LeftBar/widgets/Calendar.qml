import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import qs.components
import qs.services

pragma ComponentBehavior: Bound

Item {
    id: root

    property real padding: 8
    property real spacing: 8
    property real cellSize: (root.width - root.spacing * 7) / 8
    // calendar position
    property date datePos: new Date()
    property int startWeekNum: weekOfTheYear(new Date(datePos.getFullYear(), datePos.getMonth(), 1))
    property ListModel daysModel: ListModel {
        // ListElement {
        //     num: {Number}
        //     date: {Date}
        //     focusDurationMsec: {Number}
        // }
    }
    property real prevDaysMaxFocusMsec: 0 // the highest focus time (per day) up to today (exclusive)
    property real maxFocusMsec: Math.max(prevDaysMaxFocusMsec, Clock.todayFocusTimeMsec)

    /** Produce 42 day of the month (6 weeks) entries enveloping the given date's month.
      * @param {Date} date The date to load (default: today's date).
      * @return {Null}.
      */
    function loadDays(date) {
        const d = date || new Date();
        const year = d.getFullYear();
        const month = d.getMonth();
        // special days
        const prevMonthLastday = new Date(year, month, 0);
        const curMonthDayOne = new Date(year, month, 1);
        const curMonthLastDay = new Date(year, month + 1, 0);
        // fill previous week days until day one
        for (let i = curMonthDayOne.getDay(); i > 0; i--) {
            let dNum = prevMonthLastday.getDate() - i;
            let d = new Date(Date.UTC(year, month - 1, dNum));
            daysModel.append({
                "num": dNum,
                "date": d,
                "focusDurationMsec": Clock.calcFocusTimeOnDay(d)
            });
        }
        const missingDays = 42 - curMonthDayOne.getDay();
        for (let i = 1; i <= missingDays; i++) {
            let d = new Date(Date.UTC(year, month, i));
            daysModel.append({
                "num": d.getDate(),
                "date": d,
                "focusDurationMsec": Clock.calcFocusTimeOnDay(d)
            });
        }
    }

    /** Produce the week of the year for the given date.
     * @param {Date} date The date (default: today's date).
     * @return {Number} Week of the year.
     */
    function weekOfTheYear(date) {
        const d = date || new Date();
        const yearDayOne = new Date(d.getFullYear(), 0, 1);
        return Math.ceil((dayOfTheYear(d) + yearDayOne.getDay()) / 7);
    }

    /** Produce the day of the year for the given date.
     * @param {Date} date The date (default: today's date).
     * @return {Number} Day of the year.
     */
    function dayOfTheYear(date) {
        // Source (tweaked) - https://stackoverflow.com/a/40975730
        const d = date || new Date();
        const now = Date.UTC(d.getFullYear(), d.getMonth(), d.getDate());
        const start = Date.UTC(d.getFullYear(), 0, 0);
        const oneDayMs = 24 * 60 * 60 * 1000;
        return Math.ceil((now - start) / oneDayMs);
    }

    implicitHeight: container.height + root.padding * 2

    Component.onCompleted: {
        loadDays(root.datePos);
        for (let i = 0; i < root.daysModel.count; i++) {
            const entry = root.daysModel.get(i);
            if (Clock.isEquivDate(entry.date, new Date())) return;
            let f = entry.focusDurationMsec;
            if (f > root.prevDaysMaxFocusMsec) {
                root.prevDaysMaxFocusMsec = f;
            }
        }
    }

    Rectangle {
        id: rect

        anchors.fill: parent
        color: Config.clr.bgLt
        radius: Config.size.rounding
    }

    RowLayout {
        id: container

        anchors.fill: parent
        anchors.margins: root.padding
        spacing: root.spacing

        ColumnLayout {
            Layout.fillHeight: true
            spacing: root.spacing

            Repeater {
                model: 6 // num of weeks
                delegate: Rectangle {
                    required property int modelData

                    Layout.fillHeight: true
                    Layout.minimumWidth: weekDelegateText.width + 2
                    Layout.minimumHeight: weekDelegateText.height + 2
                    color: "transparent"

                    Text {
                        id: weekDelegateText

                        anchors.centerIn: parent
                        text: `${root.startWeekNum + parent.modelData}`
                        color: Config.clr.fgDrk
                    }
                }

            }
        }

        GridLayout {
            id: daysGrid

            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 7
            rowSpacing: root.spacing
            columnSpacing: 0

            Repeater {
                model: root.daysModel
                delegate: Clickable {
                    required property var model
                    required property var index
                    property bool isToday: Clock.isEquivDate(model.date, new Date())
                    property bool isThisMonth: model.date.getMonth() === root.datePos.getMonth()
                    property real focusDurationMsec: isToday ? Clock.todayFocusTimeMsec : model.focusDurationMsec

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumWidth: dayDelegateText.width + 2
                    Layout.minimumHeight: dayDelegateText.height + 2
                    ToolTip.delay: 1200
                    ToolTip.visible: area.containsMouse
                    ToolTip.text: `Focused for ${Clock.fmtHumanDuration(focusDurationMsec)}`
                    area.hoverEnabled: true

                    Rectangle {
                        anchors.fill: parent
                        color: isThisMonth ? Config.clr.bgLt : Config.clr.bg
                        border.width: Config.size.borderWidth
                        border.color: isToday ? Config.clr.fg : Config.clr.bg
                    }

                    // heatmap
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width - Config.size.borderWidth*2
                        height: parent.height - Config.size.borderWidth*2
                        opacity: focusDurationMsec / root.maxFocusMsec
                        color: Config.clr.success
                    }

                    Text {
                        id: dayDelegateText

                        anchors.centerIn: parent
                        text: parent.model.num
                        color: isThisMonth ? Config.clr.fg : Config.clr.fgDrk
                    }
                }
            }
        }
    }

}
