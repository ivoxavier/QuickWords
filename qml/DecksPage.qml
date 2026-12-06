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
    id: decksPage

    property string pendingDeckId: ""
    property string pendingDeckName: ""
    property int pendingDeckWordCount: 0
    property string statusMessage: ""

    function showStatus(msg) {
        statusMessage = msg
        statusTimer.restart()
    }

    Timer {
        id: statusTimer
        interval: 2500
        onTriggered: statusMessage = ""
    }

    header: PageHeader {
        id: decksHeader
        title: i18n.tr("Decks")

        trailingActionBar.actions: [
            Action {
                iconName: "add"
                text: i18n.tr("New Deck")
                onTriggered: PopupUtils.open(newDeckDialogComponent)
            },
            Action {
                iconName: "reset"
                text: i18n.tr("Restore Starter Decks")
                onTriggered: {
                    var count = root.restoreStarterDecks()
                    if (count > 0) {
                        showStatus(i18n.tr("Restored %1 starter deck", "Restored %1 starter decks", count).arg(count))
                    } else {
                        showStatus(i18n.tr("All starter decks are already present"))
                    }
                }
            }
        ]
    }

    Component {
        id: newDeckDialogComponent
        Dialog {
            id: newDeckDialog
            title: i18n.tr("New Deck")

            TextField {
                id: newDeckNameField
                placeholderText: i18n.tr("Deck name (e.g. Sports, Music)")
                hasClearButton: true
                onAccepted: {
                    if (text.trim().length > 0) {
                        root.createDeck(text)
                        PopupUtils.close(newDeckDialog)
                        pageStack.pop()
                    }
                }
                Component.onCompleted: forceActiveFocus()
            }

            Button {
                text: i18n.tr("Create")
                color: root.appTheme.confirmColor
                enabled: newDeckNameField.text.trim().length > 0
                onClicked: {
                    root.createDeck(newDeckNameField.text)
                    PopupUtils.close(newDeckDialog)
                    pageStack.pop()
                }
            }

            Button {
                text: i18n.tr("Cancel")
                onClicked: PopupUtils.close(newDeckDialog)
            }
        }
    }

    Component {
        id: renameDeckDialogComponent
        Dialog {
            id: renameDeckDialog
            title: i18n.tr("Rename Deck")

            TextField {
                id: renameField
                text: decksPage.pendingDeckName
                placeholderText: i18n.tr("Deck name")
                hasClearButton: true
                onAccepted: {
                    if (text.trim().length > 0) {
                        root.renameDeck(decksPage.pendingDeckId, text)
                        PopupUtils.close(renameDeckDialog)
                    }
                }
                Component.onCompleted: {
                    forceActiveFocus()
                    selectAll()
                }
            }

            Button {
                text: i18n.tr("Save")
                color: root.appTheme.confirmColor
                enabled: renameField.text.trim().length > 0
                onClicked: {
                    root.renameDeck(decksPage.pendingDeckId, renameField.text)
                    PopupUtils.close(renameDeckDialog)
                }
            }

            Button {
                text: i18n.tr("Cancel")
                onClicked: PopupUtils.close(renameDeckDialog)
            }
        }
    }

    Component {
        id: deleteDeckDialogComponent
        Dialog {
            id: deleteDeckDialog
            title: i18n.tr("Delete deck?")
            text: i18n.tr("Delete \"%1\" and its %2 word?", "Delete \"%1\" and its %2 words?", decksPage.pendingDeckWordCount)
                .arg(decksPage.pendingDeckName)
                .arg(decksPage.pendingDeckWordCount)

            Button {
                text: i18n.tr("Delete")
                color: root.appTheme.deleteColor
                onClicked: {
                    root.deleteDeck(decksPage.pendingDeckId)
                    PopupUtils.close(deleteDeckDialog)
                }
            }

            Button {
                text: i18n.tr("Cancel")
                onClicked: PopupUtils.close(deleteDeckDialog)
            }
        }
    }

    ColumnLayout {
        anchors {
            top: decksHeader.bottom
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: units.gu(2)
        }
        spacing: units.gu(1.5)

        Label {
            Layout.fillWidth: true
            visible: decksPage.statusMessage.length > 0
            text: decksPage.statusMessage
            fontSize: "small"
            color: root.appTheme.confirmColor
            horizontalAlignment: Text.AlignHCenter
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
                id: decksListView
                anchors.fill: parent
                model: root.decksModel
                clip: true

                delegate: ListItem {
                    id: deckItem
                    width: decksListView.width
                    height: deckLayout.height
                    divider.visible: index < root.decksModel.count - 1

                    readonly property bool isCurrent: model.deckId === root.activeDeckId

                    onClicked: {
                        root.selectDeck(model.deckId)
                        pageStack.pop()
                    }

                    leadingActions: ListItemActions {
                        actions: [
                            Action {
                                iconName: "delete"
                                text: i18n.tr("Delete")
                                onTriggered: {
                                    if (model.wordCount > 0) {
                                        decksPage.pendingDeckId = model.deckId
                                        decksPage.pendingDeckName = model.name
                                        decksPage.pendingDeckWordCount = model.wordCount
                                        PopupUtils.open(deleteDeckDialogComponent)
                                    } else {
                                        root.deleteDeck(model.deckId)
                                    }
                                }
                            }
                        ]
                    }

                    trailingActions: ListItemActions {
                        actions: [
                            Action {
                                iconName: "edit"
                                text: i18n.tr("Rename")
                                onTriggered: {
                                    decksPage.pendingDeckId = model.deckId
                                    decksPage.pendingDeckName = model.name
                                    PopupUtils.open(renameDeckDialogComponent)
                                }
                            }
                        ]
                    }

                    ListItemLayout {
                        id: deckLayout
                        title.text: model.name
                        title.color: deckItem.isCurrent ? root.appTheme.confirmColor : root.appTheme.textColor
                        title.font.bold: deckItem.isCurrent
                        subtitle.text: i18n.tr("%1 word", "%1 words", model.wordCount).arg(model.wordCount)
                        subtitle.color: root.appTheme.secondaryTextColor

                        Row {
                            SlotsLayout.position: SlotsLayout.Trailing
                            spacing: units.gu(0.5)

                            Icon {
                                visible: deckItem.isCurrent
                                anchors.verticalCenter: parent.verticalCenter
                                name: "ok"
                                width: units.gu(2.2)
                                height: units.gu(2.2)
                                color: root.appTheme.confirmColor
                            }

                            AbstractButton {
                                width: units.gu(4)
                                height: units.gu(4)
                                onClicked: {
                                    decksPage.pendingDeckId = model.deckId
                                    decksPage.pendingDeckName = model.name
                                    PopupUtils.open(renameDeckDialogComponent)
                                }

                                Icon {
                                    anchors.centerIn: parent
                                    width: units.gu(2)
                                    height: units.gu(2)
                                    name: "edit"
                                    color: root.appTheme.secondaryTextColor
                                }
                            }
                        }
                    }
                }
            }
        }

        Button {
            Layout.fillWidth: true
            height: units.gu(5.5)
            text: i18n.tr("New Deck")
            color: root.appTheme.actionColor
            onClicked: PopupUtils.open(newDeckDialogComponent)
        }
    }
}
