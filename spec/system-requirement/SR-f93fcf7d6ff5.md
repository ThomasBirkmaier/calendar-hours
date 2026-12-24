---
id: 6fff808a-3edf-416d-ae03-f93fcf7d6ff5
type: system-requirement
status: draft
title: Pendeltermine erkennen
rationale: "Der Kalender „Arbeit“ enthält Arbeitszeit und Pendelzeit, und Pendelzeit ist keine Arbeitszeit. Angenommen: Der Titel genügt als Merkmal, sodass die Trennung ohne weitere Pflege auskommt."
requirement-type: functional
acceptance-criteria:
  - key: k59z
    text: Gegeben im Kalender „Arbeit“ liegen am Montag „Pendeln“ 07:15–08:00 und „Projektarbeit“ 08:00–12:00, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 4,0 h Ist-Stunden.
  - key: x16q
    text: Gegeben im Kalender „Arbeit“ liegt am Montag „pendeln nach Hause“ 17:00–17:45 als einziger Termin der Woche, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 0,0 h Ist-Stunden.
  - key: fv90
    text: Gegeben im Kalender „Arbeit“ liegt am Montag „Bericht zum Pendeln“ 09:00–10:00 als einziger Termin der Woche, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 1,0 h Ist-Stunden.
verification-method: test
refines:
  - { id: 13465ca1-edb5-47dd-bd89-baad09f788a5, version: n2:e9438d5a92828e47, title: Pendelzeit von Arbeitszeit trennen }
based-on:
  - { id: 2d58c751-cecf-4899-9cb7-2afdb4ba72df, version: n2:95d61a5eaef91039, title: Erkennung der Pendelzeit }
---

Das System muss einen Termin im Kalender „Arbeit“, dessen Titel mit „Pendeln“ beginnt, als Pendeltermin statt als Arbeitstermin werten.
