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
    id: wordsPage

    property string feedbackText: ""
    property color feedbackColor: root.appTheme.secondaryTextColor

    function showFeedback(message, color) {
        feedbackText = message
        feedbackColor = color
        feedbackTimer.restart()
    }

    function submitWord() {
        var result = root.addWords(wordField.text)
        if (result.added > 0 && result.duplicates > 0) {
            showFeedback(
                i18n.tr("Added %1, skipped %2 duplicate", "Added %1, skipped %2 duplicates", result.duplicates)
                    .arg(result.added).arg(result.duplicates),
                root.appTheme.warningColor
            )
            wordField.text = ""
        } else if (result.added > 0) {
            showFeedback(
                i18n.tr("Added %1 word", "Added %1 words", result.added).arg(result.added),
                root.appTheme.confirmColor
            )
            wordField.text = ""
        } else if (result.duplicates > 0) {
            showFeedback(
                i18n.tr("Word already in list", "Words already in list", result.duplicates),
                root.appTheme.warningColor
            )
        }
        wordField.forceActiveFocus()
    }

    Timer {
        id: feedbackTimer
        interval: 2500
        onTriggered: feedbackText = ""
    }

    header: PageHeader {
        id: pageHeader
        title: i18n.tr("QuickWords")

        trailingActionBar.actions: [
            Action {
                iconName: "settings"
                text: i18n.tr("Settings")
                onTriggered: PopupUtils.open(settingsDialogComponent)
            },
            Action {
                iconName: "delete"
                text: i18n.tr("Clear All")
                enabled: root.wordsModel.count > 0
                onTriggered: PopupUtils.open(clearConfirmDialog)
            }
        ]
    }

    Component {
        id: clearConfirmDialog
        Dialog {
            id: confirmDialog
            title: i18n.tr("Clear all words?")
            text: i18n.tr("This will remove %1 word from \"%2\".", "This will remove all %1 words from \"%2\".", root.wordsModel.count)
                .arg(root.wordsModel.count)
                .arg(root.activeDeckName)

            Button {
                text: i18n.tr("Clear All")
                color: root.appTheme.deleteColor
                onClicked: {
                    root.clearWords()
                    PopupUtils.close(confirmDialog)
                }
            }

            Button {
                text: i18n.tr("Cancel")
                onClicked: PopupUtils.close(confirmDialog)
            }
        }
    }

    ColumnLayout {
        anchors {
            top: pageHeader.bottom
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: units.gu(2)
        }
        spacing: units.gu(1.5)

        Rectangle {
            id: deckSelectorCard
            Layout.fillWidth: true
            height: units.gu(6.5)
            color: root.appTheme.cardColor
            border.color: root.appTheme.borderColor
            border.width: units.dp(1)
            radius: units.gu(1)

            MouseArea {
                anchors.fill: parent
                onClicked: pageStack.push(decksPageComponent)
            }

            RowLayout {
                anchors {
                    fill: parent
                    leftMargin: units.gu(1.5)
                    rightMargin: units.gu(1.5)
                }
                spacing: units.gu(1)

                Icon {
                    name: "view-list-symbolic"
                    width: units.gu(2.4)
                    height: units.gu(2.4)
                    color: root.appTheme.actionColor
                }

                Column {
                    Layout.fillWidth: true
                    spacing: units.gu(0.1)

                    Label {
                        width: parent.width
                        text: root.activeDeckName
                        font.bold: true
                        elide: Text.ElideRight
                        color: root.appTheme.textColor
                    }

                    Label {
                        width: parent.width
                        fontSize: "small"
                        color: root.appTheme.secondaryTextColor
                        text: i18n.tr("%1 saved deck — tap to switch", "%1 saved decks — tap to switch", root.decksModel.count)
                            .arg(root.decksModel.count)
                    }
                }

                Icon {
                    name: "go-next"
                    width: units.gu(2)
                    height: units.gu(2)
                    color: root.appTheme.secondaryTextColor
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: units.gu(1)

            TextField {
                id: wordField
                Layout.fillWidth: true
                placeholderText: i18n.tr("Add a word (or comma-separated)")
                hasClearButton: true
                onAccepted: {
                    if (text.trim().length > 0) {
                        submitWord()
                    }
                }
            }

            Button {
                text: i18n.tr("Add")
                color: root.appTheme.actionColor
                enabled: wordField.text.trim().length > 0
                onClicked: submitWord()
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: units.gu(1)

            Label {
                text: i18n.tr("%1 word", "%1 words", root.wordsModel.count).arg(root.wordsModel.count)
                fontSize: "small"
                color: root.appTheme.secondaryTextColor
            }

            Item {
                Layout.fillWidth: true
            }

            Label {
                text: wordsPage.feedbackText
                visible: text.length > 0
                fontSize: "small"
                color: wordsPage.feedbackColor
                elide: Text.ElideRight
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: root.appTheme.cardColor
            border.color: root.appTheme.borderColor
            border.width: units.dp(1)
            radius: units.gu(1)
            clip: true

            ListView {
                id: wordsListView
                anchors.fill: parent
                model: root.wordsModel
                clip: true

                delegate: ListItem {
                    id: wordItem
                    width: wordsListView.width
                    height: wordLayout.height
                    divider.visible: index < root.wordsModel.count - 1

                    leadingActions: ListItemActions {
                        actions: [
                            Action {
                                iconName: "delete"
                                text: i18n.tr("Delete")
                                onTriggered: root.removeWordAt(index)
                            }
                        ]
                    }

                    ListItemLayout {
                        id: wordLayout
                        title.text: model.word
                        title.color: root.appTheme.textColor

                        AbstractButton {
                            SlotsLayout.position: SlotsLayout.Trailing
                            width: units.gu(4)
                            height: units.gu(4)
                            onClicked: root.removeWordAt(index)

                            Icon {
                                anchors.centerIn: parent
                                width: units.gu(2)
                                height: units.gu(2)
                                name: "close"
                                color: root.appTheme.secondaryTextColor
                            }
                        }
                    }
                }
            }

            Column {
                anchors.centerIn: parent
                width: Math.min(parent.width - units.gu(4), units.gu(36))
                spacing: units.gu(1.5)
                visible: root.wordsModel.count === 0

                Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    name: "edit"
                    width: units.gu(6)
                    height: units.gu(6)
                    color: root.appTheme.secondaryTextColor
                    opacity: 0.5
                }

                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: i18n.tr("No words in this deck")
                    fontSize: "large"
                    color: root.appTheme.textColor
                }

                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: i18n.tr("Add words above or pick a ready-to-play deck to start.")
                    color: root.appTheme.secondaryTextColor
                }

                Button {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: i18n.tr("Browse Decks")
                    color: root.appTheme.actionColor
                    onClicked: pageStack.push(decksPageComponent)
                }
            }
        }

        Label {
            Layout.fillWidth: true
            visible: root.wordsModel.count === 1
            horizontalAlignment: Text.AlignHCenter
            fontSize: "small"
            color: root.appTheme.secondaryTextColor
            text: i18n.tr("Tip: add at least 2 words for random draws.")
        }

        Button {
            Layout.fillWidth: true
            height: units.gu(5.5)
            text: i18n.tr("Play")
            color: root.appTheme.confirmColor
            enabled: root.wordsModel.count > 0
            onClicked: pageStack.push(playPageComponent)
        }
    }
}
