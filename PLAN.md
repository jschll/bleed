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
- Monospace-Schrift, 16,5 pt in Zeilen von 26 pt. Fett und kursiv sind die gleich breiten Schnitte der Systemschrift.
  Fehlt einer oder ist er anders breit, bleibt alles im normalen Schnitt.
- Markdown wird direkt im Text formatiert. Die Zeichen `#` und `**` bleiben blass sichtbar.
- Überschriften der Ebenen 1 bis 3 sind 1,30-, 1,18- und 1,08-mal so groß, die Zeilen bleiben 26 pt hoch.
  Den Faktor trägt jede Bildschirmzeile (`Row.zoom`). Orte in der Zeile zählen in Zellen normaler Größe.
  In Listen und Zitaten sind Überschriften nur fett.
- `mark.blood` formatiert jede Zeile für sich. Eigener Code, weil `pkg/md` keine Positionen im Quelltext
  liefert. Von den Zeilen darüber zählt nur, ob ein Codeblock offen ist. Der ganze Text wird dafür nur
  neu gelesen, wenn eine Änderung eine Zeile mit ``` oder ~~~ berührt
  oder das Ende eines Listenpunkts mit Codeblock.
- `file.blood` hält fest, wie der Text zur Festplatte steht (`Disk`: Entwurf, gleich, bearbeitet, Konflikt,
  fehlgeschlagen). `Disk.act` entscheidet ohne Zugriff auf die Platte, was zu tun ist, `State.sync` führt es über
  `std.sys.Fs` aus. Was seine Datei nicht aufnehmen kann, wird zum Entwurf.
- Geschrieben wird im UI-Thread. 1 MB dauert mit Sperre gegen Stromausfall (`SyncMode.Ordered`) etwa 5 ms. Der Autosave
  wartet deshalb, bis sich 0,4 s nichts bewegt hat.
- Ob sich die Datei geändert hat, wird bei Fokuswechsel und vor jedem Schreiben geprüft: erst Größe, Zeit und Inode,
  bei einem Unterschied der Inhalt.
- Einen Entwurf hält das Fenster, das seine Sperrdatei (`.<name>.lock`) gesperrt hat.
- Blood ist auf 0.0.24 festgelegt, die Version des Prototyps.

## Schritte

1. Editor-Kern: Tippen, Cursor, Auswahl, Umbruch an Wortgrenzen, Undo, Kopieren und Einfügen.
   Tottasten prüfen, denn der Backtick ist auf deutschem Layout eine.
2. Animation: die Werte oben, dazu Zeilenumbruch. Eingefügter Text animiert als Block.
   „Bewegung reduzieren“ wird beachtet.
3. Markdown (gebaut): Überschriften, fett, kursiv, durchgestrichen, Code, Listen, Aufgaben, Links, Zitate.
   Offen: Codeblöcke in Zitaten.
4. Dateien (gebaut): Öffnen, Sichern, Autosave, Entwürfe, `bleed notiz.md` im Terminal.
   Offen: Ein Entwurf aus einem Konflikt kennt seine Datei nicht mehr.
5. Abnahme: 10.000 Zeilen bei mindestens 120 fps.

Nicht in v1: Tabs, Dateibaum, Export, Plugins, Tippgeräusche.
