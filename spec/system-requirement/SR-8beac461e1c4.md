---
id: a2aa0e59-c4f8-4f33-9a6e-8beac461e1c4
type: system-requirement
status: draft
title: Stundenbilanz des Jahres anzeigen
rationale: "Angenommen: Erst das Jahr zeigt, ob sich Monate mit viel Urlaub und Monate mit vielen Stunden ausgleichen."
requirement-type: functional
acceptance-criteria:
  - key: p0nx
    text: Gegeben ein Wochensoll von 40 h ab der Woche vom 28. Dezember 2026, kein freier Tag und Arbeitstermine von zusammen 1.700 h im Jahr 2027, wenn die Jahresansicht für 2027 mit seinen 261 Tagen von Montag bis Freitag angezeigt wird, dann zeigt sie 1.700,0 h Ist-Stunden und 2.088,0 h Soll.
  - key: r248
    text: Gegeben Arbeitstermine von je 8 h am 31. Dezember 2026 und am 1. Januar 2027 und kein weiterer im Jahr 2027, wenn die Jahresansicht für 2027 angezeigt wird, dann zeigt sie 8,0 h Ist-Stunden.
verification-method: test
refines:
  - { id: 6d5a5c54-006b-4013-ad91-e0b45259c9d7, version: n2:f696cdeb9894e141, title: "Wenige feste Ansichten Woche, Monat, Jahr" }
based-on:
  - { id: 748e7814-dbff-4ea3-af7d-62d1d9727b52, version: n2:30b2ca052a7617f6, title: Inhalt der Ansichten }
---

Das System muss eine Jahresansicht mit der Stundenbilanz des gewählten Jahres anbieten.
