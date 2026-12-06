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
import Qt.labs.settings 1.0

MainView {
    id: root
    objectName: "mainView"
    applicationName: "quickwords.ivoxavier"
    automaticOrientation: true
    anchorToKeyboard: true

    width: units.gu(45)
    height: units.gu(75)
    backgroundColor: appStyle.backgroundColor

    property alias wordsModel: wordsListModel
    property alias decksModel: decksListModel
    property alias settings: appSettings
    property alias appTheme: appStyle

    property var decksStore: []
    property string activeDeckId: ""
    property string activeDeckName: ""

    Style {
        id: appStyle
    }

    Settings {
        id: appSettings
        property string savedWordsJson: "[]"
        property string savedDecksJson: ""
        property string activeDeckId: ""
        property int spinInterval: 60
        property bool tapToToggle: true
        property bool noRepeatRound: false
        property int roundTimerSeconds: 0
    }

    ListModel {
        id: decksListModel
    }

    ListModel {
        id: wordsListModel
    }

    function generateDeckId() {
        return "deck-" + Date.now() + "-" + Math.floor(Math.random() * 100000)
    }

    function sanitizeWords(list) {
        var result = []
        var seen = {}
        if (!Array.isArray(list)) {
            return result
        }
        for (var i = 0; i < list.length; i++) {
            var cleaned = String(list[i]).trim()
            if (cleaned.length === 0) {
                continue
            }
            var key = cleaned.toLowerCase()
            if (!seen[key]) {
                seen[key] = true
                result.push(cleaned)
            }
        }
        return result
    }

    function buildStarterDecks() {
        return [
            {
                "id": "starter-animals",
                "name": i18n.tr("Animals"),
                "words": [
                    i18n.tr("Elephant"),
                    i18n.tr("Penguin"),
                    i18n.tr("Kangaroo"),
                    i18n.tr("Octopus"),
                    i18n.tr("Chameleon"),
                    i18n.tr("Dolphin"),
                    i18n.tr("Flamingo"),
                    i18n.tr("Hedgehog"),
                    i18n.tr("Giraffe"),
                    i18n.tr("Owl"),
                    i18n.tr("Crocodile"),
                    i18n.tr("Butterfly")
                ]
            },
            {
                "id": "starter-movies",
                "name": i18n.tr("Movies & Fantasy"),
                "words": [
                    i18n.tr("Superhero"),
                    i18n.tr("Time Travel"),
                    i18n.tr("Pirate"),
                    i18n.tr("Astronaut"),
                    i18n.tr("Vampire"),
                    i18n.tr("Detective"),
                    i18n.tr("Dinosaur"),
                    i18n.tr("Wizard"),
                    i18n.tr("Zombie"),
                    i18n.tr("Ninja"),
                    i18n.tr("Robot"),
                    i18n.tr("Alien")
                ]
            },
            {
                "id": "starter-charades",
                "name": i18n.tr("Charades"),
                "words": [
                    i18n.tr("Swimming"),
                    i18n.tr("Cooking"),
                    i18n.tr("Surfing"),
                    i18n.tr("Brushing Teeth"),
                    i18n.tr("Driving"),
                    i18n.tr("Dancing"),
                    i18n.tr("Fishing"),
                    i18n.tr("Skiing"),
                    i18n.tr("Playing Guitar"),
                    i18n.tr("Photography"),
                    i18n.tr("Gardening"),
                    i18n.tr("Climbing")
                ]
            }
        ]
    }

    function findDeckIndex(deckId) {
        for (var i = 0; i < decksStore.length; i++) {
            if (decksStore[i].id === deckId) {
                return i
            }
        }
        return -1
    }

    function persistDecks() {
        appSettings.savedDecksJson = JSON.stringify(decksStore)
        appSettings.activeDeckId = activeDeckId
    }

    function syncDecksModel() {
        decksListModel.clear()
        for (var i = 0; i < decksStore.length; i++) {
            var d = decksStore[i]
            decksListModel.append({
                "deckId": d.id,
                "name": d.name,
                "wordCount": d.words.length
            })
        }
    }

    function syncActiveWordsModel() {
        wordsListModel.clear()
        var idx = findDeckIndex(activeDeckId)
        if (idx < 0) {
            activeDeckName = ""
            return
        }
        var deck = decksStore[idx]
        activeDeckName = deck.name
        for (var i = 0; i < deck.words.length; i++) {
            wordsListModel.append({ "word": deck.words[i] })
        }
    }

    function loadDecks() {
        var loaded = []
        if (appSettings.savedDecksJson && appSettings.savedDecksJson.length > 0) {
            try {
                var parsed = JSON.parse(appSettings.savedDecksJson)
                if (Array.isArray(parsed)) {
                    for (var i = 0; i < parsed.length; i++) {
                        var item = parsed[i]
                        if (item && typeof item.name === "string") {
                            loaded.push({
                                "id": item.id ? String(item.id) : generateDeckId(),
                                "name": item.name.trim() || i18n.tr("My Words"),
                                "words": sanitizeWords(item.words)
                            })
                        }
                    }
                }
            } catch (e) {
                console.warn("QuickWords: Failed to parse saved decks:", e)
            }
        }

        if (loaded.length === 0) {
            var legacyWords = []
            try {
                var legacyParsed = JSON.parse(appSettings.savedWordsJson)
                legacyWords = sanitizeWords(legacyParsed)
            } catch (e2) {
                legacyWords = []
            }

            loaded.push({
                "id": "default-my-words",
                "name": i18n.tr("My Words"),
                "words": legacyWords
            })

            var starters = buildStarterDecks()
            for (var s = 0; s < starters.length; s++) {
                loaded.push(starters[s])
            }
        }

        decksStore = loaded

        var targetId = appSettings.activeDeckId
        if (findDeckIndex(targetId) < 0) {
            targetId = decksStore[0].id
        }
        activeDeckId = targetId

        syncDecksModel()
        syncActiveWordsModel()
        persistDecks()
    }

    function selectDeck(deckId) {
        if (findDeckIndex(deckId) < 0) {
            return
        }
        activeDeckId = deckId
        syncActiveWordsModel()
        persistDecks()
    }

    function createDeck(rawName) {
        var cleaned = String(rawName).trim()
        if (cleaned.length === 0) {
            return ""
        }
        var newId = generateDeckId()
        decksStore.push({
            "id": newId,
            "name": cleaned,
            "words": []
        })
        activeDeckId = newId
        syncDecksModel()
        syncActiveWordsModel()
        persistDecks()
        return newId
    }

    function renameDeck(deckId, rawName) {
        var cleaned = String(rawName).trim()
        var idx = findDeckIndex(deckId)
        if (cleaned.length === 0 || idx < 0) {
            return false
        }
        decksStore[idx].name = cleaned
        if (deckId === activeDeckId) {
            activeDeckName = cleaned
        }
        syncDecksModel()
        persistDecks()
        return true
    }

    function deleteDeck(deckId) {
        var idx = findDeckIndex(deckId)
        if (idx < 0) {
            return
        }
        decksStore.splice(idx, 1)

        if (decksStore.length === 0) {
            decksStore.push({
                "id": generateDeckId(),
                "name": i18n.tr("My Words"),
                "words": []
            })
        }

        if (activeDeckId === deckId || findDeckIndex(activeDeckId) < 0) {
            activeDeckId = decksStore[0].id
        }

        syncDecksModel()
        syncActiveWordsModel()
        persistDecks()
    }

    function restoreStarterDecks() {
        var starters = buildStarterDecks()
        var restored = 0
        for (var i = 0; i < starters.length; i++) {
            if (findDeckIndex(starters[i].id) < 0) {
                decksStore.push(starters[i])
                restored++
            }
        }
        if (restored > 0) {
            syncDecksModel()
            persistDecks()
        }
        return restored
    }

    function getWordsArray() {
        var idx = findDeckIndex(activeDeckId)
        if (idx < 0) {
            return []
        }
        return decksStore[idx].words.slice()
    }

    function hasWord(candidate) {
        var lower = candidate.toLowerCase()
        for (var i = 0; i < wordsListModel.count; i++) {
            if (wordsListModel.get(i).word.toLowerCase() === lower) {
                return true
            }
        }
        return false
    }

    function updateActiveDeckWordsFromModel() {
        var idx = findDeckIndex(activeDeckId)
        if (idx < 0) {
            return
        }
        var arr = []
        for (var i = 0; i < wordsListModel.count; i++) {
            arr.push(wordsListModel.get(i).word)
        }
        decksStore[idx].words = arr
        if (idx < decksListModel.count) {
            decksListModel.setProperty(idx, "wordCount", arr.length)
        }
        persistDecks()
    }

    function addWords(rawText) {
        var parts = String(rawText).split(/[,\n]/)
        var added = 0
        var duplicates = 0

        for (var i = 0; i < parts.length; i++) {
            var cleaned = parts[i].trim()
            if (cleaned.length === 0) {
                continue
            }
            if (hasWord(cleaned)) {
                duplicates++
            } else {
                wordsListModel.append({ "word": cleaned })
                added++
            }
        }

        if (added > 0) {
            updateActiveDeckWordsFromModel()
        }

        return { "added": added, "duplicates": duplicates }
    }

    function removeWordAt(index) {
        if (index >= 0 && index < wordsListModel.count) {
            wordsListModel.remove(index)
            updateActiveDeckWordsFromModel()
        }
    }

    function clearWords() {
        wordsListModel.clear()
        updateActiveDeckWordsFromModel()
    }

    Component {
        id: wordsPageComponent
        WordsPage {}
    }

    Component {
        id: decksPageComponent
        DecksPage {}
    }

    Component {
        id: playPageComponent
        PlayPage {}
    }

    Component {
        id: settingsDialogComponent
        SettingsDialog {}
    }

    PageStack {
        id: pageStack
        anchors.fill: parent
    }

    Component.onCompleted: {
        loadDecks()
        pageStack.push(wordsPageComponent)
    }
}
