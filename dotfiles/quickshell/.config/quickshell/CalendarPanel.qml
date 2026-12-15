import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts

// Month calendar under the clock; scroll or click the arrows to change month.
Popup {
    id: root
    contentWidth: 280

    readonly property var enLocale: Qt.locale("en_GB")
    property date today: new Date()
    property int month: today.getMonth()
    property int year: today.getFullYear()

    function shift(delta) {
        const d = new Date(year, month + delta, 1)
        month = d.getMonth()
        year = d.getFullYear()
    }

    function reset() {
        today = new Date()
        month = today.getMonth()
        year = today.getFullYear()
    }

    onOpenChanged: if (open) reset()

    RowLayout {
        Layout.fillWidth: true

        T {
            text: root.enLocale.toString(root.today, "dddd d MMMM yyyy")
            font.bold: true
            Layout.fillWidth: true
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4

        BarIcon { text: Theme.glyph(0xF053); height: 20; onClicked: root.shift(-1) }
        T {
            text: root.enLocale.standaloneMonthName(root.month) + " " + root.year
            color: Theme.accent
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.reset()
            }
        }
        BarIcon { text: Theme.glyph(0xF054); height: 20; onClicked: root.shift(1) }
    }

    QQC.DayOfWeekRow {
        locale: root.enLocale
        Layout.fillWidth: true
        delegate: T {
            required property string shortName
            text: shortName.slice(0, 2)
            color: Theme.muted
            font.pixelSize: Theme.fontSize - 2
            horizontalAlignment: Text.AlignHCenter
        }
    }

    QQC.MonthGrid {
        id: grid
        locale: root.enLocale
        month: root.month
        year: root.year
        Layout.fillWidth: true
        // MonthGrid sizes cells from its own height, so it needs one set explicitly.
        Layout.preferredHeight: 6 * 28 + 5 * spacing

        delegate: Rectangle {
            id: cell
            required property int day
            required property int month
            required property int year
            // MonthGrid's own `today` role is fixed when the grid is built, so it goes stale after midnight.
            readonly property bool today: day === root.today.getDate() && month === root.today.getMonth()
                && year === root.today.getFullYear()
            color: today ? Theme.accent : "transparent"

            T {
                anchors.centerIn: parent
                text: cell.day
                color: cell.today ? Theme.surface : cell.month === root.month ? Theme.fg : Theme.muted
                font.bold: cell.today
            }
        }

        WheelHandler {
            onWheel: event => root.shift(event.angleDelta.y > 0 ? -1 : 1)
        }
    }
}
