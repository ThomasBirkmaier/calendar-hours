---
id: e90984f8-8c98-4584-b0a6-fe5adc101f1a
type: system-requirement
status: draft
title: Krankheitstitel auswählen
rationale: "Krankheit ist nur am Titel zu erkennen. Angenommen: Der Titel kann wie beim Pendeln beliebig lauten."
requirement-type: functional
acceptance-criteria:
  - key: c1dt
    text: Gegeben im Kalender „Arbeit“ liegen die Ganztagestermine „Krank“ und „Messe“ und ein zweiter Ganztagestermin „Krank“, wenn der Nutzer die Auswahl öffnet, dann bietet sie „Krank“ und „Messe“ je einmal an.
  - key: skm8
    text: Gegeben im Kalender „Arbeit“ liegt „Projektarbeit“ nur als Termin mit Uhrzeit, wenn der Nutzer die Auswahl öffnet, dann bietet sie „Projektarbeit“ nicht an.
  - key: vf8t
    text: Gegeben „Krank“ und „Kind krank“ stehen zur Auswahl, wenn der Nutzer beide wählt, dann sind beide Krankheitstitel.
  - key: f5n9
    text: Gegeben „Krank“ ist ein Krankheitstitel, wenn der Nutzer die Auswahl aufhebt, dann ist „Krank“ kein Krankheitstitel mehr.
  - key: r9cp
    text: Gegeben der Nutzer hat noch nichts ausgewählt, wenn er die Auswahl öffnet, dann ist kein Titel ein Krankheitstitel.
  - key: cddt
    text: Gegeben „Krank“ ist ein Krankheitstitel, wenn die App beendet und neu gestartet wird, dann ist „Krank“ weiterhin ein Krankheitstitel.
verification-method: test
refines:
  - { id: 4b1fa676-2649-4136-968f-7c472f4f7ead, version: n2:839ddeeb47b95262, title: Urlaub und Feiertage senken das Soll }
based-on:
  - { id: 62568332-bad7-467f-827b-f0da1184faff, version: n2:1c3e01329f010a21, title: Erkennung freier Tage }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:634eaa7a8987111d, title: Zuordnung der Kalender }
---

Das System muss den Nutzer aus den Titeln der Ganztagestermine im Kalender „Arbeit“ die Krankheitstitel auswählen lassen.
