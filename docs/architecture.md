# Lexicat architecture

Lexicat is a Qt 6 application. C++17 owns persistent state, dictionary requests and integration with the operating system. QML owns navigation, the controls and their transient state. For a first change, follow one action from a QML handler to a backend method, then follow the signals back to the view.

## Entry points and build

| Concern | Starting point | Responsibility |
| --- | --- | --- |
| Desktop | [lexicon.pro](../lexicon.pro), [bin/build](../bin/build) | qmake builds the desktop executable. [storage.pri](../storage.pri) supplies the storage dependencies. |
| Android | [CMakeLists.txt](../CMakeLists.txt), [Mobile.qml](../src/Mobile.qml) | CMake builds a separate mobile interface with the shared backend. |
| Startup | [main.cpp](../src/main.cpp) | Registers fonts, theme, translator and backend with the QML engine, then loads the platform root. |
| Client API | [backend.h](../src/backend.h) | Properties expose state, invokable methods handle commands and signals notify views. Check the notification path before adding another binding. |
| Resources | [resources.qrc](../src/resources.qrc) | Bundles QML, scripts, icons and release text. Add new runtime resources here. |

[Main.qml](../src/Main.qml) owns the desktop window and its shared scrolling area. [NavigationModel.qml](../src/NavigationModel.qml) supplies navigation choices. Optional pages use loaders. Check both first activation and a return visit when changing those pages. Keeping an editor draft or an exercise alive can matter more than the memory saved by unloading it.

## Dictionary mascot and desktop icon

### Dictionary scene

[Main.qml](../src/Main.qml) shows [DictionaryMascot.qml](../src/DictionaryMascot.qml) and `shelfScene` while `win.recentPage` is true — the idle Dictionary outside sentence mode. Both sit outside the scroll view. Recent searches scroll independently so wrapping another row cannot resize the scene.

The mascot scales from 90 to 155 logical pixels as the window grows from 360 to 820 pixels wide. Available width and a quarter of the window height cap its size. The Developer position slider defaults to 100%. The book and all six floor slots share a baseline 10 logical pixels above the version label. Keep the footer visible and the mascot stationary while dragging or filling the rightmost slot.

The QML Canvas uses a shared 155 × 115 coordinate system. The lamp, book and sleep marks use the live accent. A one-shot timer follows local midnight, 07:00 (reading), noon (greeting), 19:00 (lamp on) and 22:00 (sleep). Showing the scene or reactivating the app refreshes the clock. The Developer test clock pauses the timer for the Dictionary mascot and its settings preview until disabled or restarted. Fixed-colour holiday decorations appear December 24–31. January 1 overrides the usual time-of-day greeting. A tap while reading or sleeping triggers two ear wiggles over 850 ms when animations are enabled. Three separate text items drift upward during sleep without repainting the Canvas. Hiding the mascot or disabling motion restores the resting pose. See [idleDictionaryMascot](../tests/lexicon_tests.cpp).

[SearchBar.qml](../src/SearchBar.qml) recognises a trimmed, case-insensitive `lexicat` query. It emits `mascotCalled` so `Main.qml` can clear the search and cycle through local replies.

### Shelves and floor slots

[DeveloperSettings.qml](../src/DeveloperSettings.qml) opens [ShelfTool.qml](../src/ShelfTool.qml) over the idle Dictionary. The floating tool edits both shelves in place. The independent `showShelf1` and `showShelf2` switches hide each board, attached items and drop targets together. Their placements survive hiding and restarting.

[DictionaryShelf.qml](../src/DictionaryShelf.qml) maps saved percentage pairs to a 997 × 450 reference scene at a mascot width of 155. The defaults are `(100, 82)` and `(100, 55)`. X ranges from 0 to 120 and Y from 0 to 100. At X = 120 the shelf's left edge aligns with the mascot's left edge when space permits. Scale offsets with the mascot and clamp to the scene edges. [ShelfDecoration.qml](../src/ShelfDecoration.qml) positions each item as a sibling of its board so removing an item cannot move the board.

[ShelfSlots.js](../src/ShelfSlots.js) maps visual order to saved IDs. Preserve these IDs when extending the layout. Both boards always use five equal columns, including while dragging and choosing a destination from the chest. All window sizes reserve space for the highest visible decoration or board below Recent.

| Surface | Slot IDs in visual order | Accepted items |
| --- | --- | --- |
| Shelf 1 | `0, 1, 2, 3, 8` | Standing above, hanging below |
| Shelf 2 | `4, 5, 6, 7, 9` | Standing above, hanging below |
| Floor | `10–14` plus `15` immediately right of Lexicat | Standing only |

The six floor targets share one pitch. Five use the side with more room. Standing and hanging items have independent occupancy, so one object can stand above another at the same column. [SlotGuide.qml](../src/SlotGuide.qml) supplies the target geometry for dragging and chest placement.

### Decoration state and inventory

[backend.cpp](../src/backend.cpp) reads local `appearance.ini` values in `Backend::reloadAppearanceSettings()`. `Backend.unlockedDecorations` lists earned toggle IDs. `Backend.decorations` records which items are currently placed, their slots and appearance. Collection, shelf placement and chest inventory all use these two sources.

**Collection.** The sidebar loads [DecorationStore.qml](../src/DecorationStore.qml) on demand. Locked cards show `???`, a silhouette and a centered clue. The figure’s clue stays hidden until earned, including during Developer preview. Unlocked cards show the name, story, optional contributor credit and unlock condition. The story describes the object without implying a second requirement. Cards have no placement switches. Click the artwork or focus it and press Space to expand [DecorationAppearance.qml](../src/DecorationAppearance.qml), also used by the floating shelf tool. Left and Right on focused artwork move an already placed item among available slots.

**Unlocks.** `decorationMilestone()` maps each kind to a persistent setting. The legacy `booksUnlocked` key covers first-word rewards. Desktop startup checks seasonal and time-of-day milestones using local time. The alarm clock unlocks from 05:00 up to but excluding 07:00. Opening Lexicat from March through May unlocks the eucalyptus vase. June through August unlocks the fan. December through February unlocks the snowman. The egg unlocks on Gregorian Easter Sunday. Trophy uses Wordbook’s per-word Gold threshold. Books, Book stack and Bookworm unlock at 30, 200 and 777 recorded sentences respectively. Their progress bars use the same sentence total as Dashboard. Earned milestones survive deletions. `newDecorations` stores newly earned kinds until the user taps a card or opens its appearance controls. Preview leaves badges alone.

**Progress and replay.** The Books card and Practice use [MilestoneLock.qml](../src/MilestoneLock.qml). Developer replay drives the Books progress bar with a sample slider from 0 to 30. Scrubbing changes only the preview. The real sentence count, ownership and placement are preserved.

**Placement.** The chest starts on the floor in slot 11 on a fresh profile. Its empty milestone key makes it available and placed from the start, regardless of the legacy `shelfChest` flag. Existing profiles retain their saved `chestSlot`, size and opacity. The chest has no unlock condition or NEW badge.

- Each kind has an activation key such as `shelfBooks` and separate `bookSlot`, `bookSize` and `bookOpacity` keys. Sizes range from 25% to 150%. Opacity ranges from 0% to 100% and defaults to 60%.
- **Set as default** saves the size and opacity together as a `QPoint` under the kind plus `Default`. **Reset** clears the slider overrides and uses that pair or the built-in values. Neither changes placement.
- [ShelfDrag.qml](../src/ShelfDrag.qml) distinguishes clicks from drags using the platform drag threshold. A valid drop calls `setDecoration`, which swaps occupied slots within the same placement type. Inactive items retain slot assignments and can trade places with active items. An invalid drop leaves the layout unchanged.
- The chest can move but cannot be put away. Approaching it with another item opens the lid. Releasing over the chest takes priority over a slot swap and turns the dragged item off. Moving away closes the lid.
- Clicking the chest toggles [ChestPicker.qml](../src/ChestPicker.qml), a four-column sprite grid with at least three rows of inactive unlocked items from the shelf tool catalog. Selecting a sprite opens [ChestPlacement.qml](../src/ChestPlacement.qml). Only empty compatible slots on visible surfaces are offered. Choosing one saves the slot and activates the item. Escape or clicking away cancels placement.

**Developer preview scope.** `NotebookView.previewDecorations` and `shelfScene.previewStored` temporarily override visibility in one window. Storing and retrieving items in preview leaves saved activation flags unchanged. Slot changes, including a destination chosen from the chest, still use the persistent backend setter. Use an isolated profile for layout tests.

### Decoration interactions

[DecorationArt.qml](../src/DecorationArt.qml) shares the SVG artwork across the Dictionary, Collection, inventory and drag preview. [ShelfDrag.qml](../src/ShelfDrag.qml) handles pointer and keyboard activation. Respect the app's animation switch and system reduced-motion preference.

| Object | Behaviour and state |
| --- | --- |
| Fan and pinwheel | Click the fan or press Space to toggle `fanPower`. Left and Right change `fanRight`. Escape, a double-click or clicking elsewhere clears focus. The fan drives the pinwheel only when it faces the pinwheel’s horizontal center. The pinwheel shares the window's paused `pinwheelAngle` across views and resumes at its previous angle. |
| Vase | The leaves pivot behind the stationary rim and settle after one short animation. Keep the foliage and ceramic SVGs aligned. |
| Carved pumpkin | Click to toggle the yellow face overlay. The local `pumpkinLit` setting survives restart. |
| Clock and weather charm | The clock has a selectable colour. The charm's ribbon knot follows the theme accent. |
| Chest | The closed and open SVGs share a baseline. Hit testing uses the open silhouette independently of animation progress. Left and Right move the focused chest. |

### Adding a decoration

[Issue #10](https://github.com/Shichen-Ding/lexicat/issues/10) collects design ideas, SVG states and proposed unlock milestones. Standing and hanging are the two implemented placement types. Wall decorations remain a proposal.

1. Register the kind, toggle, initial slot and size in `Backend::reloadAppearanceSettings()`. Update `hangingSlot()` for hanging objects. Preserve existing saved assignments when resolving collisions.
2. Add SVGs under [src/icons](../src/icons), register them in [resources.qrc](../src/resources.qrc) and set their design dimensions in `DecorationArt.qml`.
3. Add the ornament and drag handler in `Main.qml`, the Collection card in `DecorationStore.qml` and the catalog entry in `ShelfTool.qml`. Add translated labels, stories and clues in [src/i18n](../src/i18n). For a community design, set `contributor` to the verified GitHub login without the @ sign. Check inventory capacity before growing beyond 12 storable items.
4. Extend `idleDictionaryMascot` in [lexicon_tests.cpp](../tests/lexicon_tests.cpp). Check resize, hidden shelves, valid and invalid drops, chest retrieval and cancellation, keyboard access, reduced motion and saved state. Follow [AGENTS.md](../AGENTS.md) for release notes.

### Desktop icon

The [official SVG](../pkgbuild/lexicon.svg) keeps its teal book and original `viewBox="0 0 100 100"`. The [README](../README.md) displays it directly, and the [Arch package](../pkgbuild/PKGBUILD) installs it as `lexicon.svg`. The launcher still uses the stable [desktop entry](../pkgbuild/lexicon.desktop) identifier `Icon=lexicon`.

**Local Omarchy override.** On the development desktop, `~/.local/share/icons/hicolor/scalable/apps/lexicon.svg` uses `viewBox="10 13.25 80 80"`. Cropping transparent padding makes the cat 25% larger at the same launcher size. This change exists only in the user’s icon copy. Preserve the tighter viewBox when refreshing that copy from the official artwork. If the launcher caches the old image, run `gtk-update-icon-cache -ft ~/.local/share/icons/hicolor` and then `omarchy restart shell`.

## Follow a sentence from lookup to disk

1. **Look up a word.** [SearchBar.qml](../src/SearchBar.qml) collects input. [backend.cpp](../src/backend.cpp) coordinates requests. [dictionary.cpp](../src/dictionary.cpp) parses provider responses into entries with parts of speech and senses.
2. **Choose a meaning.** [ResultView.qml](../src/ResultView.qml) groups results and [DictionarySenseOrder.qml](../src/DictionarySenseOrder.qml) matches saved senses. Preserve the displayed order during a save. A later lookup can prioritise saved meanings again.
3. **Open the editor.** [SentenceNotes.qml](../src/SentenceNotes.qml) is shared with [WordCard.qml](../src/WordCard.qml). The Dictionary measures the input after layout. If it fits, focus stays in place. Otherwise Main scrolls, fades the form in and focuses the input on completion. Manual input cancels the transition. Respect the app animation setting and the platform motion preference.
4. **Write the record.** `saveSentence` and `reviseSentence` call `writeSentence`. A source is a user label on a sentence. A dictionary provider is a separate field. Identical sentences share source changes across words. A label change alone preserves encounter order and activity timestamps.
5. **Commit locally.** `updateNotebook` acquires a writer lock, reads the current compressed frame and validates the data. An edit callback works on a temporary list. When required, a safety snapshot must succeed before replacement. [NotebookStore](../src/notebookstore.cpp) writes the new frame atomically. A failure returns to the caller so the editor can keep its draft.
6. **Notify the UI.** `setSavedRecords` produces compact [NotebookRow](../src/notebookrow.h) objects. All saved records include dictionary-only data. The Wordbook projection includes senses with recorded sentences. [NotebookView.qml](../src/NotebookView.qml) uses word names and positions for the list and requests detailed entries on demand. An empty changed-index list signals a full refresh when membership or order changes.

### Why the save path matters

The button calls C++ synchronously. Compression and atomic replacement finish before the editor closes. Network sync is scheduled separately.

- On larger Wordbooks, opening a new sentence editor starts a worker that validates a snapshot and packs its records individually. The worker takes no file lock. Closing the editor releases its preparation. A fast click, a different disk frame or unfinished preparation uses the ordinary save path.
- The writer checks the frame under the lock. Only maps that still share the original storage can reuse packed bytes. Repack every changed row, including other words that share the sentence. Both paths produce the same checksummed MessagePack and Zstandard file.
- During Dictionary additions, the hidden Wordbook list can refresh after the first frame. Opening it sooner flushes pending changes immediately. NEW badges are visible in memory right away. Their settings writes are batched for 100 ms and flushed on normal shutdown.

- The decoded edit cache expires after three seconds. Reuse requires a matching disk frame under the lock and a valid cached representation. Keep sentence arrays compatible with the list type produced by decoding.
- Inserting or promoting a word at the front shifts other rows. Check equality against the previous position as well as the current one. Never reuse a row from an unrelated disk snapshot.
- Sentence counts and owners can use the decoded records while available. Their indices must still align with the filtered Wordbook. Test dictionary-only records, duplicate sentences and changes from a second window.

## Other data flows

| Feature | Code and boundary |
| --- | --- |
| Source management | [SourceDropdown.qml](../src/SourceDropdown.qml) presents active and archived names. Preserve historical labels, including archived ones, when opening a picker. |
| Timeline | [sentencetimeline.cpp](../src/sentencetimeline.cpp) reads historical clues on a worker. [SentenceTimeline.qml](../src/SentenceTimeline.qml) filters local dates and previews changes. Word creation, word update and sentence save times differ. Older sentence dates may be estimates. Bulk edits check the revision and matching labels, then use one backed-up transaction. |
| Practice | [Practice.qml](../src/Practice.qml) selects exercises. [MeaningMatch.js](../src/MeaningMatch.js) builds questions from saved meanings. Preserve unlocks, progress and unfinished sessions. |
| Appearance | [theme.cpp](../src/theme.cpp), [translator.cpp](../src/translator.cpp) and [Typography.js](../src/Typography.js) provide dynamic appearance, translations and scaling. Use shared controls and theme tokens in previews as well as production views. Lab stores an optional interface language in appearance.ini. An empty code follows the desktop. Keep dictionary IDs and saved data independent of translated labels. |
| Updates and sync | [githubsync.cpp](../src/githubsync.cpp) handles public release checks separately from private user sync. GitHub CLI provides authentication. Git transfers incremental Wordbook changes when available, with an API fallback. Recent lookups have their own sync path. |

## Storage and compatibility

The public project is [Shichen-Ding/lexicat](https://github.com/Shichen-Ding/lexicat). **Lexicon was the previous display name.** Existing installations depend on several stable identifiers.

- Keep the Qt application name `lexicon`, Linux profile path `~/.local/state/lexicon`, platform IDs, keyring identifiers and private `lexicon-notebook` repository stable. Changing one requires an explicit migration and rollback plan.
- Existing updaters recognise versioned package names and asset names such as `Lexicon-Windows-x64.zip`. Check both installed and incoming updater versions before changing those names.
- The v2 profile uses `notebook.json` as a format descriptor and `notebook.msgpack.zst` for the actual records. [NotebookBackup](../src/notebookbackup.cpp) creates verified Brotli JSON snapshots. Backups, the remote history and local sync cache serve different purposes. See [storage and recovery](storage-v2.md) before changing any of them.
- Settings, practice data, provider credentials and recent lookups have separate lifecycles. A Wordbook export alone cannot recreate a complete profile.

## Verification

Run the following from the checkout root on Linux. The subshell keeps the test profile separate from the running application.

```sh
(
    set -eu
    profile=$(mktemp -d)
    trap 'rm -rf -- "$profile"' EXIT
    export HOME="$profile" XDG_CONFIG_HOME="$profile/config" XDG_DATA_HOME="$profile/data"
    export XDG_CACHE_HOME="$profile/cache" XDG_STATE_HOME="$profile/state"
    export QT_QUICK_CONTROLS_STYLE=Material
    bin/build
    bin/test
)
```

[The tests](../tests/lexicon_tests.cpp) cover backend behaviour and offscreen UI interactions. For performance work, record the word and sentence counts, window size, sort mode and prior page visits. Compare cold and repeated edits separately. Measure from the button click to the first rendered frame as well as the C++ call duration. Check longer pauses during later sync and backup activity independently. Never publish a user profile or its credentials with benchmark results.
