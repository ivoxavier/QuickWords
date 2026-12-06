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

Page {
    id: playPage
    focus: true

    property var activePool: []
    property int totalWords: 0
    property string currentWord: ""
    property int lastIndex: -1
    property bool isSpinning: false
    property bool roundComplete: false

    readonly property bool timerEnabled: root.settings.roundTimerSeconds > 0
    property int remainingSeconds: root.settings.roundTimerSeconds
    property bool countdownRunning: false
    property bool timeUp: false

    function formatTime(secs) {
        var clamped = Math.max(0, secs)
        var mins = Math.floor(clamped / 60)
        var rem = clamped % 60
        return (mins < 10 ? "0" : "") + mins + ":" + (rem < 10 ? "0" : "") + rem
    }

    function timerAccentColor() {
        if (timeUp || remainingSeconds <= 5) {
            return root.appTheme.deleteColor
        }
        if (remainingSeconds <= 10) {
            return root.appTheme.warningColor
        }
        return root.appTheme.confirmColor
    }

    function resetCountdown() {
        countdownTimer.stop()
        remainingSeconds = root.settings.roundTimerSeconds
        countdownRunning = false
        timeUp = false
    }

    function startCountdownIfReady() {
        if (timerEnabled && !countdownRunning && !timeUp && remainingSeconds > 0) {
            countdownRunning = true
            countdownTimer.start()
        }
    }

    function toggleCountdown() {
        if (!timerEnabled) {
            return
        }
        if (timeUp || remainingSeconds <= 0) {
            resetCountdown()
            countdownRunning = true
            countdownTimer.start()
            return
        }
        if (countdownRunning) {
            countdownTimer.stop()
            countdownRunning = false
        } else {
            countdownRunning = true
            countdownTimer.start()
        }
    }

    function pauseAll() {
        if (isSpinning) {
            spinTimer.stop()
            isSpinning = false
        }
        if (countdownRunning) {
            countdownTimer.stop()
            countdownRunning = false
        }
    }

    function initRound() {
        spinTimer.stop()
        resetCountdown()
        activePool = root.getWordsArray()
        totalWords = activePool.length
        lastIndex = -1
        roundComplete = false

        if (totalWords === 0) {
            currentWord = ""
            isSpinning = false
            return
        }

        if (totalWords === 1) {
            currentWord = activePool[0]
            isSpinning = false
            return
        }

        startSpinning()
    }

    function pickNextWord() {
        if (activePool.length === 0) {
            spinTimer.stop()
            isSpinning = false
            return
        }

        if (activePool.length === 1) {
            lastIndex = 0
            currentWord = activePool[0]
            return
        }

        var nextIndex = Math.floor(Math.random() * activePool.length)
        if (nextIndex === lastIndex) {
            nextIndex = (nextIndex + 1 + Math.floor(Math.random() * (activePool.length - 1))) % activePool.length
        }
        lastIndex = nextIndex
        currentWord = activePool[nextIndex]
    }

    function startSpinning() {
        if (totalWords <= 1 || isSpinning) {
            return
        }

        if (timeUp) {
            resetCountdown()
        }

        if (roundComplete || activePool.length === 0) {
            initRound()
            return
        }

        if (root.settings.noRepeatRound && activePool.length === 1) {
            currentWord = activePool[0]
            activePool = []
            lastIndex = -1
            isSpinning = false
            roundComplete = true
            startCountdownIfReady()
            lockAnimation.restart()
            return
        }

        pickNextWord()
        isSpinning = true
        spinTimer.start()
    }

    function stopSpinning() {
        if (!isSpinning) {
            return
        }

        spinTimer.stop()
        isSpinning = false

        if (root.settings.noRepeatRound && lastIndex >= 0 && lastIndex < activePool.length) {
            var remaining = activePool.slice()
            remaining.splice(lastIndex, 1)
            activePool = remaining
            lastIndex = -1
            if (activePool.length === 0) {
                roundComplete = true
            }
        }

        startCountdownIfReady()
        lockAnimation.restart()
    }

    function handlePrimaryAction() {
        if (totalWords <= 1) {
            return
        }

        if (timeUp) {
            resetCountdown()
            startSpinning()
            return
        }

        if (roundComplete) {
            initRound()
        } else if (isSpinning) {
            stopSpinning()
        } else {
            startSpinning()
        }
    }

    function statusHintText() {
        if (timeUp) {
            return i18n.tr("Time's up! Tap to play again")
        }
        if (totalWords <= 1) {
            return i18n.tr("Only 1 word in list")
        }
        if (roundComplete) {
            return i18n.tr("Round complete! Tap to start a new round")
        }
        if (root.settings.tapToToggle) {
            return isSpinning ? i18n.tr("Tap anywhere to stop") : i18n.tr("Paused — tap to spin again")
        }
        return isSpinning ? i18n.tr("Hold to stop") : i18n.tr("Release to spin again")
    }

    Keys.onSpacePressed: {
        handlePrimaryAction()
        event.accepted = true
    }

    Keys.onReturnPressed: {
        handlePrimaryAction()
        event.accepted = true
    }

    Timer {
        id: spinTimer
        repeat: true
        interval: root.settings.spinInterval
        onTriggered: pickNextWord()
    }

    Timer {
        id: countdownTimer
        repeat: true
        interval: 1000
        onTriggered: {
            if (remainingSeconds > 1) {
                remainingSeconds -= 1
                if (remainingSeconds <= 5) {
                    timerPulseAnimation.restart()
                }
            } else {
                remainingSeconds = 0
                countdownTimer.stop()
                countdownRunning = false
                timeUp = true
                if (isSpinning) {
                    spinTimer.stop()
                    isSpinning = false
                }
                timerPulseAnimation.restart()
            }
        }
    }

    Connections {
        target: Qt.application
        function onStateChanged() {
            if (Qt.application.state !== Qt.ApplicationActive) {
                pauseAll()
            }
        }
    }

    Connections {
        target: root.settings
        function onNoRepeatRoundChanged() {
            initRound()
        }
        function onRoundTimerSecondsChanged() {
            resetCountdown()
        }
    }

    Component.onCompleted: initRound()
    Component.onDestruction: {
        spinTimer.stop()
        countdownTimer.stop()
    }

    header: PageHeader {
        id: playHeader
        title: root.activeDeckName.length > 0 ? root.activeDeckName : i18n.tr("Play")

        trailingActionBar.actions: [
            Action {
                iconName: "settings"
                text: i18n.tr("Settings")
                onTriggered: {
                    pauseAll()
                    PopupUtils.open(settingsDialogComponent)
                }
            },
            Action {
                iconName: "reload"
                text: i18n.tr("New Round")
                visible: (root.settings.noRepeatRound && totalWords > 1 && activePool.length < totalWords)
                    || (timerEnabled && (remainingSeconds < root.settings.roundTimerSeconds || timeUp))
                onTriggered: initRound()
            }
        ]
    }

    ColumnLayout {
        anchors {
            top: playHeader.bottom
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: units.gu(2)
        }
        spacing: units.gu(1.5)

        Rectangle {
            id: timerCard
            visible: timerEnabled
            Layout.fillWidth: true
            height: units.gu(8)
            color: root.appTheme.cardColor
            radius: units.gu(1.2)
            border.width: timeUp ? units.dp(2) : units.dp(1)
            border.color: timeUp ? root.appTheme.deleteColor : root.appTheme.borderColor

            ColumnLayout {
                anchors {
                    fill: parent
                    margins: units.gu(1.2)
                }
                spacing: units.gu(0.75)

                RowLayout {
                    Layout.fillWidth: true
                    spacing: units.gu(1)

                    Icon {
                        name: "clock"
                        width: units.gu(2.4)
                        height: units.gu(2.4)
                        color: timerAccentColor()
                    }

                    Label {
                        id: timerLabel
                        text: formatTime(remainingSeconds)
                        fontSize: "x-large"
                        font.bold: true
                        color: timerAccentColor()

                        SequentialAnimation {
                            id: timerPulseAnimation
                            NumberAnimation {
                                target: timerLabel
                                property: "scale"
                                from: 1.0
                                to: 1.14
                                duration: 100
                                easing.type: Easing.OutQuad
                            }
                            NumberAnimation {
                                target: timerLabel
                                property: "scale"
                                from: 1.14
                                to: 1.0
                                duration: 140
                                easing.type: Easing.InOutQuad
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        fontSize: "small"
                        elide: Text.ElideRight
                        color: timeUp ? root.appTheme.deleteColor : root.appTheme.secondaryTextColor
                        font.bold: timeUp
                        text: timeUp
                            ? i18n.tr("Time's up!")
                            : (countdownRunning ? i18n.tr("Running") : i18n.tr("Ready"))
                    }

                    AbstractButton {
                        width: units.gu(4.2)
                        height: units.gu(4.2)
                        onClicked: toggleCountdown()

                        Icon {
                            anchors.centerIn: parent
                            width: units.gu(2.4)
                            height: units.gu(2.4)
                            name: countdownRunning ? "media-playback-pause" : "media-playback-start"
                            color: root.appTheme.textColor
                        }
                    }

                    AbstractButton {
                        width: units.gu(4.2)
                        height: units.gu(4.2)
                        enabled: remainingSeconds < root.settings.roundTimerSeconds || timeUp
                        opacity: enabled ? 1.0 : 0.35
                        onClicked: resetCountdown()

                        Icon {
                            anchors.centerIn: parent
                            width: units.gu(2.2)
                            height: units.gu(2.2)
                            name: "reload"
                            color: root.appTheme.textColor
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: units.dp(5)
                    radius: height / 2
                    color: root.appTheme.pillBackgroundColor
                    clip: true

                    Rectangle {
                        height: parent.height
                        radius: parent.radius
                        width: root.settings.roundTimerSeconds > 0
                            ? parent.width * (remainingSeconds / root.settings.roundTimerSeconds)
                            : 0
                        color: timerAccentColor()

                        Behavior on width {
                            NumberAnimation { duration: 250; easing.type: Easing.OutQuad }
                        }
                        Behavior on color {
                            ColorAnimation { duration: 200 }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: wordCard
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: root.appTheme.cardColor
            radius: units.gu(2)
            border.width: (timeUp || (!isSpinning && totalWords > 1)) ? units.dp(3) : units.dp(1)
            border.color: timeUp
                ? root.appTheme.deleteColor
                : ((!isSpinning && totalWords > 1) ? root.appTheme.confirmColor : root.appTheme.borderColor)

            Behavior on border.color {
                ColorAnimation { duration: 150 }
            }

            Rectangle {
                id: roundBadge
                visible: root.settings.noRepeatRound && totalWords > 1
                anchors {
                    top: parent.top
                    topMargin: units.gu(2)
                    horizontalCenter: parent.horizontalCenter
                }
                height: units.gu(3.5)
                width: roundBadgeLabel.implicitWidth + units.gu(3)
                radius: height / 2
                color: roundComplete ? root.appTheme.confirmColor : root.appTheme.pillBackgroundColor

                Label {
                    id: roundBadgeLabel
                    anchors.centerIn: parent
                    fontSize: "small"
                    color: roundComplete ? "#FFFFFF" : root.appTheme.secondaryTextColor
                    text: roundComplete
                        ? i18n.tr("All %1 words drawn").arg(totalWords)
                        : i18n.tr("%1 / %2 remaining").arg(activePool.length).arg(totalWords)
                }
            }

            Text {
                id: wordDisplay
                anchors {
                    left: parent.left
                    right: parent.right
                    top: roundBadge.visible ? roundBadge.bottom : parent.top
                    bottom: statusPill.top
                    margins: units.gu(3)
                }
                text: currentWord
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                font.pixelSize: units.gu(8)
                minimumPixelSize: units.gu(2.5)
                fontSizeMode: Text.Fit
                font.bold: true
                color: root.appTheme.textColor

                SequentialAnimation {
                    id: lockAnimation
                    NumberAnimation {
                        target: wordDisplay
                        property: "scale"
                        from: 1.0
                        to: 1.08
                        duration: 90
                        easing.type: Easing.OutQuad
                    }
                    NumberAnimation {
                        target: wordDisplay
                        property: "scale"
                        from: 1.08
                        to: 1.0
                        duration: 120
                        easing.type: Easing.InOutQuad
                    }
                }
            }

            Rectangle {
                id: statusPill
                anchors {
                    bottom: parent.bottom
                    bottomMargin: units.gu(2.5)
                    horizontalCenter: parent.horizontalCenter
                }
                height: units.gu(4)
                width: Math.min(parent.width - units.gu(4), statusLabel.implicitWidth + units.gu(3))
                radius: height / 2
                color: timeUp ? root.appTheme.deleteColor : root.appTheme.pillBackgroundColor

                Label {
                    id: statusLabel
                    anchors.centerIn: parent
                    width: parent.width - units.gu(2)
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    fontSize: "small"
                    color: timeUp ? "#FFFFFF" : root.appTheme.secondaryTextColor
                    font.bold: timeUp
                    text: statusHintText()
                }
            }

            MouseArea {
                anchors.fill: parent
                onPressed: {
                    if (root.settings.tapToToggle) {
                        return
                    }
                    if (timeUp) {
                        resetCountdown()
                        startSpinning()
                    } else if (roundComplete) {
                        initRound()
                    } else {
                        stopSpinning()
                    }
                }
                onReleased: {
                    if (root.settings.tapToToggle) {
                        return
                    }
                    if (!roundComplete && !timeUp) {
                        startSpinning()
                    }
                }
                onCanceled: {
                    if (!root.settings.tapToToggle && !roundComplete && !timeUp) {
                        startSpinning()
                    }
                }
                onClicked: {
                    if (root.settings.tapToToggle) {
                        handlePrimaryAction()
                    }
                }
            }
        }
    }
}
