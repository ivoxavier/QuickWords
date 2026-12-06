/*
 * 2023  Ivo Xavier
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; version 3.
 *
 * QuickWords is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.12
import QtQuick.Layouts 1.12
import Lomiri.Components 1.3
import Lomiri.Components.Popups 1.3

Dialog {
    id: settingsDialog
    title: i18n.tr("Settings")

    RowLayout {
        width: parent.width
        spacing: units.gu(1)

        Column {
            Layout.fillWidth: true
            spacing: units.gu(0.25)

            Label {
                width: parent.width
                text: i18n.tr("Tap to stop/spin")
                color: root.appTheme.textColor
                wrapMode: Text.WordWrap
            }

            Label {
                width: parent.width
                text: i18n.tr("Off: hold screen to pause")
                fontSize: "small"
                color: root.appTheme.secondaryTextColor
                wrapMode: Text.WordWrap
            }
        }

        Switch {
            checked: root.settings.tapToToggle
            onCheckedChanged: root.settings.tapToToggle = checked
        }
    }

    RowLayout {
        width: parent.width
        spacing: units.gu(1)

        Column {
            Layout.fillWidth: true
            spacing: units.gu(0.25)

            Label {
                width: parent.width
                text: i18n.tr("No repeats per round")
                color: root.appTheme.textColor
                wrapMode: Text.WordWrap
            }

            Label {
                width: parent.width
                text: i18n.tr("Eliminate each word after it is drawn")
                fontSize: "small"
                color: root.appTheme.secondaryTextColor
                wrapMode: Text.WordWrap
            }
        }

        Switch {
            checked: root.settings.noRepeatRound
            onCheckedChanged: root.settings.noRepeatRound = checked
        }
    }

    Column {
        width: parent.width
        spacing: units.gu(1)

        Label {
            text: i18n.tr("Spin speed")
            color: root.appTheme.textColor
        }

        RowLayout {
            width: parent.width
            spacing: units.gu(0.75)

            Button {
                Layout.fillWidth: true
                text: i18n.tr("Fast")
                color: root.settings.spinInterval <= 35 ? root.appTheme.actionColor : theme.palette.normal.base
                onClicked: root.settings.spinInterval = 30
            }

            Button {
                Layout.fillWidth: true
                text: i18n.tr("Medium")
                color: (root.settings.spinInterval > 35 && root.settings.spinInterval <= 85) ? root.appTheme.actionColor : theme.palette.normal.base
                onClicked: root.settings.spinInterval = 60
            }

            Button {
                Layout.fillWidth: true
                text: i18n.tr("Slow")
                color: root.settings.spinInterval > 85 ? root.appTheme.actionColor : theme.palette.normal.base
                onClicked: root.settings.spinInterval = 120
            }
        }
    }

    Column {
        width: parent.width
        spacing: units.gu(1)

        Label {
            text: i18n.tr("Round timer")
            color: root.appTheme.textColor
        }

        RowLayout {
            width: parent.width
            spacing: units.gu(0.5)

            Button {
                Layout.fillWidth: true
                text: i18n.tr("Off")
                color: root.settings.roundTimerSeconds === 0 ? root.appTheme.actionColor : theme.palette.normal.base
                onClicked: root.settings.roundTimerSeconds = 0
            }

            Button {
                Layout.fillWidth: true
                text: i18n.tr("30s")
                color: root.settings.roundTimerSeconds === 30 ? root.appTheme.actionColor : theme.palette.normal.base
                onClicked: root.settings.roundTimerSeconds = 30
            }

            Button {
                Layout.fillWidth: true
                text: i18n.tr("60s")
                color: root.settings.roundTimerSeconds === 60 ? root.appTheme.actionColor : theme.palette.normal.base
                onClicked: root.settings.roundTimerSeconds = 60
            }

            Button {
                Layout.fillWidth: true
                text: i18n.tr("90s")
                color: root.settings.roundTimerSeconds === 90 ? root.appTheme.actionColor : theme.palette.normal.base
                onClicked: root.settings.roundTimerSeconds = 90
            }
        }
    }

    Button {
        text: i18n.tr("Done")
        color: root.appTheme.confirmColor
        onClicked: PopupUtils.close(settingsDialog)
    }
}
