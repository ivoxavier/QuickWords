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
import Lomiri.Components 1.3
import QtQuick.Controls.Suru 2.2

QtObject {
    readonly property bool isDarkTheme: Suru.theme === Suru.Dark

    readonly property color backgroundColor: isDarkTheme ? LomiriColors.jet : LomiriColors.porcelain
    readonly property color cardColor: isDarkTheme ? "#232323" : "#FFFFFF"
    readonly property color borderColor: isDarkTheme ? "#3D3D3D" : "#DCDCDC"
    readonly property color textColor: isDarkTheme ? theme.palette.normal.foregroundText : theme.palette.normal.backgroundText
    readonly property color secondaryTextColor: isDarkTheme ? "#B0B0B0" : "#5D5D5D"
    readonly property color pillBackgroundColor: isDarkTheme ? "#2E2E2E" : "#ECECEC"

    readonly property color confirmColor: LomiriColors.green
    readonly property color actionColor: LomiriColors.blue
    readonly property color deleteColor: LomiriColors.red
    readonly property color warningColor: LomiriColors.orange
}
