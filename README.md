# bleed

A small native Markdown editor for macOS, written in [Blood](https://github.com/anomalyco/blood).
Every keystroke lands with a short animation, drawn at the display's refresh rate.

Early work: the editor core and Markdown styling are done. Saving files is not, so **text is lost
when you close the window**. [PLAN.md](PLAN.md) (German) has the next steps.

## What works

- Typed characters rise into place, erased ones fall apart, and the caret glides
- Word wrap that follows the window while you resize it
- Markdown styled as you type: headings in three sizes, bold, italic, strikethrough, code, lists,
  tasks, links and quotes. The markup itself stays visible in grey, and the text is never changed
- Selection by mouse and keyboard, copy, cut and paste, undo and redo with typing grouped by word
- Dead keys and Option characters, such as the backtick on a German keyboard
- No animation when Reduce Motion is on in System Settings

Not styled: tables, underlined headings, reference links, indented code and code blocks inside quotes.
Emphasis ends with the line it starts in. A code block left open under a list item runs past the end of
the list when its fence is indented by less than four spaces. Fences indented by four or more count as
code blocks outside lists too. Links cannot be clicked.

VoiceOver does not recognise the text field yet.

## Build

Needs macOS 15 or later on Apple Silicon, Xcode Command Line Tools and Blood 0.0.24.

```sh
blood build -o bleed
./bleed
```

`./bleed auto` types, erases and pastes a Markdown sample on its own, then quits. To see frame timings, set
`BLOOD_UI_METAL_TRACE=60`.

## Test

```sh
blood check && blood lint && blood test
```

## License

MIT. The animation is based on [Metalterm](https://github.com/pioner92/metalterm), copyright Alex
Shumihin. See [LICENSE](LICENSE).
