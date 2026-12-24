---
id: e1febbc3-74c3-4814-b4eb-bf6a1a07eceb
type: system-requirement
status: draft
title: Pendeltitel auswählen
rationale: Der Titel einer Pendelzeit kann beliebig lauten, deshalb kann die App ihn nicht vorgeben.
requirement-type: functional
acceptance-criteria:
  - key: mzc6
    text: Gegeben im Kalender „Arbeit“ liegen „Fahrt Büro“, „Projektarbeit“ und ein zweiter Termin „Fahrt Büro“, wenn der Nutzer die Auswahl öffnet, dann bietet sie „Fahrt Büro“ und „Projektarbeit“ je einmal an.
  - key: xchn
    text: Gegeben im Kalender „Arbeit“ liegt „Fahrt Büro“ und ein Termin „Laufen“ nur in einem anderen Kalender, wenn der Nutzer die Auswahl öffnet, dann bietet sie „Laufen“ nicht an.
  - key: v4nd
    text: Gegeben „Fahrt Büro“ und „Projektarbeit“ stehen zur Auswahl, wenn der Nutzer beide wählt, dann sind beide Pendeltitel.
  - key: b2b1
    text: Gegeben „Fahrt Büro“ ist ein Pendeltitel, wenn der Nutzer die Auswahl aufhebt, dann ist „Fahrt Büro“ kein Pendeltitel mehr.
  - key: k399
    text: Gegeben der Nutzer hat noch nichts ausgewählt, wenn er die Auswahl öffnet, dann ist kein Titel ein Pendeltitel.
  - key: d9q7
    text: Gegeben „Fahrt Büro“ ist ein Pendeltitel, wenn die App beendet und neu gestartet wird, dann ist „Fahrt Büro“ weiterhin ein Pendeltitel.
verification-method: test
refines:
  - { id: 86c9aca3-e3ef-4443-9f8f-80fc82bfa823, version: n2:969fc15b9438c7bc, title: Pendelzeit von Arbeitszeit trennen }
based-on:
  - { id: fc3160f4-1ed7-4e8a-afd3-743ff047f9a6, version: n2:a193f82a3922f5a1, title: Erkennung der Pendelzeit }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:634eaa7a8987111d, title: Zuordnung der Kalender }
---

Das System muss den Nutzer aus den Titeln der Termine im Kalender „Arbeit“ die Pendeltitel auswählen lassen.
