---
id: dc14e5eb-694e-4849-a643-5dabffee0209
type: system-requirement
status: draft
title: Termine mit Pendeltitel als Pendeltermine werten
rationale: Der Kalender „Arbeit“ enthält Arbeitszeit und Pendelzeit, und Pendelzeit ist keine Arbeitszeit.
requirement-type: functional
acceptance-criteria:
  - key: npkn
    text: Gegeben „Fahrt Büro“ ist ein Pendeltitel und im Kalender „Arbeit“ liegen am Montag „Fahrt Büro“ 07:15–08:00 und „Projektarbeit“ 08:00–12:00, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 4,0 h Ist-Stunden.
  - key: ssj8
    text: Gegeben „Fahrt Büro“ ist ein Pendeltitel und im Kalender „Arbeit“ liegt am Montag „fahrt büro“ 17:00–17:45 als einziger Termin der Woche, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 0,0 h Ist-Stunden.
  - key: ffcf
    text: Gegeben „Fahrt Büro“ ist ein Pendeltitel und im Kalender „Arbeit“ liegt am Montag „Fahrt Büro planen“ 09:00–10:00 als einziger Termin der Woche, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 1,0 h Ist-Stunden.
  - key: sx67
    text: Gegeben kein Titel ist ein Pendeltitel und im Kalender „Arbeit“ liegt am Montag „Fahrt Büro“ 07:00–08:00 als einziger Termin der Woche, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 1,0 h Ist-Stunden.
verification-method: test
refines:
  - { id: 86c9aca3-e3ef-4443-9f8f-80fc82bfa823, version: n2:969fc15b9438c7bc, title: Pendelzeit von Arbeitszeit trennen }
based-on:
  - { id: fc3160f4-1ed7-4e8a-afd3-743ff047f9a6, version: n2:a193f82a3922f5a1, title: Erkennung der Pendelzeit }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:634eaa7a8987111d, title: Zuordnung der Kalender }
---

Das System muss einen Termin im Kalender „Arbeit“, dessen Titel ein Pendeltitel ist, als Pendeltermin statt als Arbeitstermin werten.
