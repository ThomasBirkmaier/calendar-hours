---
id: 8db98772-7743-416f-ad04-f196d7dedfcf
type: system-requirement
status: draft
title: Stundensummen weiterer Kalender anzeigen
rationale: Die anderen Kalender enthalten ebenfalls gepflegte Zeiten, etwa für Training, deren Umfang sonst nirgends sichtbar ist.
requirement-type: functional
acceptance-criteria:
  - key: s8zv
    text: Gegeben im Kalender „Training“ liegen Termine am Dienstag 18:00–19:30 und am Samstag 09:00–12:00, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 4,5 h für „Training“.
  - key: gcr0
    text: Gegeben im Kalender „Training“ liegen Termine am Dienstag 18:00–19:00 und 18:30–19:30, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 1,5 h für „Training“.
  - key: zpb4
    text: Gegeben in den Kalendern „Training“ und „Haushalt“ liegt am Dienstag je ein Termin von 1 h, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 1,0 h für „Training“ und 1,0 h für „Haushalt“.
  - key: m1wb
    text: Gegeben im Kalender „Training“ liegt in der Woche nur ein Ganztagestermin, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie keine Summe für „Training“.
  - key: yhfb
    text: Gegeben Termine liegen nur in den Kalendern „Arbeit“, „Urlaub“ und „Feiertage“, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie keine Summe eines weiteren Kalenders.
  - key: p8gq
    text: Gegeben im Kalender „Training“ liegen im Februar 2027 Termine von zusammen 20 h, wenn die Monatsansicht für Februar 2027 angezeigt wird, dann zeigt sie 20,0 h für „Training“.
  - key: smt3
    text: Gegeben im Kalender „Training“ liegen im Jahr 2027 Termine von zusammen 250 h, wenn die Jahresansicht für 2027 angezeigt wird, dann zeigt sie 250,0 h für „Training“.
verification-method: test
refines:
  - { id: 17851e5c-1d3c-4364-9b6c-7be5760629fc, version: n2:781162344aa99b27, title: Stunden anderer Kalender sehen }
based-on:
  - { id: 6f4e5fd0-ef09-4978-9694-668645de9fc9, version: n2:a9fd6b937754aafa, title: Stundensummen weiterer Kalender }
  - { id: d152b330-db5e-483e-a985-f37a42161466, version: n2:42b2d9d0cb256d8b, title: Inhalt der Ansichten }
---

Das System muss in jeder Ansicht je weiterem Kalender die Kalenderstunden des gewählten Zeitraums anzeigen.
