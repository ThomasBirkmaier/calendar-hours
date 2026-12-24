---
id: 6556e959-5dde-4d85-b761-a12787a3bdfc
type: system-requirement
status: draft
title: Stundensummen weiterer Kalender anzeigen
rationale: Die anderen Kalender enthalten ebenfalls gepflegte Zeiten, etwa für Training, deren Umfang sonst nirgends sichtbar ist.
requirement-type: functional
acceptance-criteria:
  - key: zbfw
    text: Gegeben im Kalender „Training“ liegen Termine am Dienstag 18:00–19:30 und am Samstag 09:00–12:00, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 4,5 h für „Training“.
  - key: jvz5
    text: Gegeben im Kalender „Training“ liegen Termine am Dienstag 18:00–19:00 und 18:30–19:30, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 1,5 h für „Training“.
  - key: x8nn
    text: Gegeben in den Kalendern „Training“ und „Haushalt“ liegt am Dienstag je ein Termin von 1 h, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 1,0 h für „Training“ und 1,0 h für „Haushalt“.
  - key: xtm2
    text: Gegeben im Kalender „Training“ liegt in der Woche nur ein Ganztagestermin, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie keine Summe für „Training“.
  - key: khbm
    text: Gegeben Termine liegen nur in den Kalendern „Arbeit“ und „Urlaub“ und in einem Feiertagskalender, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie keine Summe eines weiteren Kalenders.
  - key: sj23
    text: Gegeben im Kalender „Training“ liegen im Februar 2027 Termine von zusammen 20 h, wenn die Monatsansicht für Februar 2027 angezeigt wird, dann zeigt sie 20,0 h für „Training“.
  - key: jt55
    text: Gegeben im Kalender „Training“ liegen im Jahr 2027 Termine von zusammen 250 h, wenn die Jahresansicht für 2027 angezeigt wird, dann zeigt sie 250,0 h für „Training“.
verification-method: test
refines:
  - { id: 42b4c459-872a-4088-8f07-0862dd596291, version: n2:781162344aa99b27, title: Stunden anderer Kalender sehen }
based-on:
  - { id: 43b53da7-4855-4cfc-abbb-f3a8c13c0b2f, version: n2:f7e7d38f4315a7e9, title: Stundensummen weiterer Kalender }
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:42b2d9d0cb256d8b, title: Inhalt der Ansichten }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:634eaa7a8987111d, title: Zuordnung der Kalender }
---

Das System muss in jeder Ansicht je weiterem Kalender die Kalenderstunden des gewählten Zeitraums anzeigen.
