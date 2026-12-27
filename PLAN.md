# bleed

Ein kleiner nativer Markdown-Editor in Blood. Jeder Anschlag landet animiert, flüssig bei mindestens 120 fps.

## Festgelegte Animation

Am 2026-12-27 im Prototyp abgenommen. Grundlage sind die Standardeffekte von
[Metalterm](https://github.com/pioner92/metalterm) (MIT), abgeschwächt. Die Formeln stehen in
`fx.blood`.

| Effekt | Wert |
|---|---|
| Tippen: Dauer | 138 ms, `cubic-bezier(0.2, 0.85, 0.25, 1)` |
| Tippen: Weg | 60 % von 5/24 der Zeilenhöhe, etwa 3,3 pt bei 26 pt Zeilenhöhe |
| Tippen: Deckkraft | startet bei 15 %, endet bei 100 % |
| Löschen: Splitter | 7 pro Zeichen |
| Löschen: Deckkraft | 55 % von Metalterm |
| Löschen: Starttempo der Splitter | 60 % von Metalterm |
| Löschen: Dauer | 65 % von Metalterm |
| Cursor | nähert sich dem Ziel exponentiell mit Rate 26/s |

## Aufbau

- Fenster und Zeichnen: `pkg/ui` (Metal).
- Text, Undo und Auswahl: `ui.doc`. Die Textansicht ist eigener Code, weil `v.editor` nur eine Schrift
  annimmt und keine einzelnen Zeichen animiert.
- Nur Zeichen, die sich gerade bewegen, sind einzelne Elemente. Der übrige Text besteht aus normalen Zeilen.
- Monospace-Schrift.
- Markdown wird direkt im Text formatiert. Die Zeichen `#` und `**` bleiben blass sichtbar.
- Blood ist auf 0.0.24 festgelegt, die Version des Prototyps.

## Schritte

1. Editor-Kern: Tippen, Cursor, Auswahl, Umbruch an Wortgrenzen, Undo, Kopieren und Einfügen.
   Tottasten prüfen, denn der Backtick ist auf deutschem Layout eine.
2. Animation: die Werte oben, dazu Zeilenumbruch. Eingefügter Text animiert als Block.
   „Bewegung reduzieren“ wird beachtet.
3. Markdown: Überschriften, fett, kursiv, Code, Listen, Links, Zitate.
4. Dateien: Öffnen, Sichern, Autosave, `bleed notiz.md` im Terminal.
5. Abnahme: 10.000 Zeilen bei mindestens 120 fps.

Nicht in v1: Tabs, Dateibaum, Export, Plugins, Tippgeräusche.
