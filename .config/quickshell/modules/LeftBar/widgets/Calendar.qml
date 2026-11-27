import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

pragma ComponentBehavior: Bound

Item {
    id: root

    property real padding: 8
    property real spacing: 8
    property real cellSize: (root.width - root.spacing * 7) / 8
    // calendar position
    property date now: new Date()
    property date datePos: now // not necessarily equal to now
    property int startWeekNum: weekOfTheYear(new Date(datePos.getFullYear(), datePos.getMonth(), 1))
    property ListModel daysModel: ListModel {
        // ListElement {
        //     num: {Number}
        //     date: {Date}
        // }
    }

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
            let dateNum = prevMonthLastday.getDate() - i;
            daysModel.append({
                "num": dateNum,
                "date": new Date(year, month, dateNum)
            });
        }
        const missingDays = 42 - curMonthDayOne.getDay();
        for (let i = 1; i <= missingDays; i++) {
            let d = new Date(year, month, i);
            daysModel.append({
                "num": d.getDate(),
                "date": d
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
                delegate: Rectangle {
                    required property var model
                    required property var index
                    property bool isToday: model.date.getFullYear() === root.now.getFullYear() &&
                                           model.date.getMonth() === root.now.getMonth() &&
                                           model.date.getDate() === root.now.getDate()

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumWidth: dayDelegateText.width + 2
                    Layout.minimumHeight: dayDelegateText.height + 2
                    color: isToday ? Config.clr.primary : Config.clr.bg

                    Text {
                        id: dayDelegateText

                        anchors.centerIn: parent
                        text: parent.model.num
                        color: parent.model.date.getMonth() !== root.datePos.getMonth() ? Config.clr.fgDrk : Config.clr.fg
                    }
                }
            }
        }
    }

}
