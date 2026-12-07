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

        delegate: Rectangle {
            required property var model
            readonly property bool isToday: model.today
            implicitHeight: 28
            color: isToday ? Theme.accent : "transparent"

            T {
                anchors.centerIn: parent
                text: parent.model.day
                color: parent.isToday ? Theme.surface : parent.model.month === root.month ? Theme.fg : Theme.muted
                font.bold: parent.isToday
            }
        }

        WheelHandler {
            onWheel: event => root.shift(event.angleDelta.y > 0 ? -1 : 1)
        }
    }
}
