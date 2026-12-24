---
id: 933b6fe9-512c-4796-b1bd-5d5c0cc1d1f8
type: system-requirement
status: draft
title: Stundenbilanz des Monats anzeigen
rationale: "Angenommen: Über einen Monat gleichen sich Wochen über und unter dem Soll aus, was keine einzelne Woche zeigt."
requirement-type: functional
acceptance-criteria:
  - key: r06s
    text: Gegeben ein Wochensoll von 40 h, kein freier Tag und Arbeitstermine von zusammen 150 h im Februar 2027, wenn die Monatsansicht für Februar 2027 angezeigt wird, dann zeigt sie 150,0 h Ist-Stunden und 160,0 h Soll.
  - key: spbw
    text: Gegeben ein Wochensoll von 40 h ab der Woche vom 28. Dezember 2026 und kein freier Tag, wenn die Monatsansicht für Januar 2027 mit seinen 21 Tagen von Montag bis Freitag angezeigt wird, dann zeigt sie 168,0 h Soll.
  - key: mc75
    text: Gegeben Arbeitstermine von je 8 h am 31. Dezember 2026 und am 1. Januar 2027 und kein weiterer im Januar 2027, wenn die Monatsansicht für Januar 2027 angezeigt wird, dann zeigt sie 8,0 h Ist-Stunden.
verification-method: test
refines:
  - { id: 6d5a5c54-006b-4013-ad91-e0b45259c9d7, version: n2:f696cdeb9894e141, title: "Wenige feste Ansichten Woche, Monat, Jahr" }
based-on:
  - { id: 748e7814-dbff-4ea3-af7d-62d1d9727b52, version: n2:30b2ca052a7617f6, title: Inhalt der Ansichten }
---

Das System muss eine Monatsansicht mit der Stundenbilanz des gewählten Monats anbieten.
