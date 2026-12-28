# bleed

A small native Markdown editor for macOS, written in [Blood](https://github.com/anomalyco/blood).
Every keystroke lands with a short animation, drawn at the display's refresh rate.

Early work: typing, Markdown styling and files are done. [PLAN.md](PLAN.md) (German) has the next steps.

## What works

- Typed characters rise into place, erased ones fall apart, and the caret glides
- Word wrap that follows the window while you resize it
- Markdown styled as you type: headings in three sizes, bold, italic, strikethrough, code, lists,
  tasks, links and quotes. The markup itself stays visible in grey, and the text is never changed
- Selection by mouse and keyboard, copy, cut and paste, undo and redo with typing grouped by word
- Dead keys and Option characters, such as the backtick on a German keyboard
- No animation when Reduce Motion is on in System Settings
- Files that save themselves, and drafts for text without one

Not styled: tables, underlined headings, reference links, indented code and code blocks inside quotes.
Emphasis ends with the line it starts in. A code block left open under a list item runs past the end of
the list when its fence is indented by less than four spaces. Fences indented by four or more count as
code blocks outside lists too. Links cannot be clicked.

VoiceOver does not recognise the text field yet.

## Files

`bleed notes.md` opens a file, or a new one that the first save creates. ⌘O opens another file in the
same window, ⌘S gives a text without a file a name and a place.

**Autosave** writes one second after your last edit, every ten seconds while you type without a pause,
and at once when the window closes or loses the focus. A file you did not edit is never written. Each write replaces the file in one step, so a crash
leaves the old version or the new one. Permissions, Finder tags and other extended attributes, the
creation date, symlinks, a byte order mark and CRLF line endings stay. In a file with mixed line
endings, the lines before your first and after your last change since the previous write keep their own.
The lines in between get the more common one.

**Drafts** hold text without a file, in `~/Library/Application Support/bleed/drafts`. Closing never
asks. `bleed` without a file brings back the newest draft that is not open in another window. Saving a
draft as a file removes it, and so does emptying it.

**When another program changes the file**, bleed loads the new version if you have no unsaved edits, and
undo brings yours back. Otherwise the window says so and leaves the file alone: ⌘S overwrites it, and
until then your version is kept as a draft. A ⌘S within a second of the message, or of another ⌘S that came
too early, does not count. If the file changes once
more, the window asks once more. The same goes for a deleted file. If a write fails, the
window shows why, keeps the text as a draft and tries again with the next autosave. If even the draft
cannot be written, the window stays open.

Limits: bleed opens UTF-8 text only. It looks at the disk when the window gains or loses the focus and
right before a write, not in between. A hard link to the file keeps the old version, and a file that
belongs to another user belongs to you after a write. A draft kept because of a conflict no longer knows
its file. A file in a folder you must not write to cannot be saved, even if the file itself can be.

## Build

Needs macOS 15 or later on Apple Silicon, Xcode Command Line Tools and Blood 0.0.24.

```sh
blood build -o bleed
./bleed notes.md
```

`./bleed --auto` types, erases and pastes a Markdown sample on its own without touching the disk, then
quits. To see frame timings, set `BLOOD_UI_METAL_TRACE=60`.

## Test

```sh
blood check && blood lint && blood test
```

## License

MIT. The animation is based on [Metalterm](https://github.com/pioner92/metalterm), copyright Alex
Shumihin. See [LICENSE](LICENSE).
