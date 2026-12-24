---
id: 9dec9c33-3c15-43aa-a7e6-b59a8dc1b66a
type: system-requirement
status: draft
title: Stundenbilanz des Jahres anzeigen
rationale: "Angenommen: Erst das Jahr zeigt, ob sich Monate mit viel Urlaub und Monate mit vielen Stunden ausgleichen."
requirement-type: functional
acceptance-criteria:
  - key: nbg6
    text: Gegeben ein Wochensoll von 40 h ab der Woche vom 28. Dezember 2026, kein freier Tag und Arbeitstermine von zusammen 1.700 h im Jahr 2027, wenn die Jahresansicht für 2027 mit seinen 261 Tagen von Montag bis Freitag angezeigt wird, dann zeigt sie 1.700,0 h Ist-Stunden und 2.088,0 h Soll.
  - key: pffk
    text: Gegeben Arbeitstermine von je 8 h am 31. Dezember 2026 und am 1. Januar 2027 und kein weiterer im Jahr 2027, wenn die Jahresansicht für 2027 angezeigt wird, dann zeigt sie 8,0 h Ist-Stunden.
verification-method: test
refines:
  - { id: 15392b4b-2346-471d-a502-fe1cfd560422, version: n2:f696cdeb9894e141, title: "Wenige feste Ansichten Woche, Monat, Jahr" }
based-on:
  - { id: 9c580b97-d93b-48f1-9a15-e84a25843265, version: n2:42b2d9d0cb256d8b, title: Inhalt der Ansichten }
---

Das System muss eine Jahresansicht mit der Stundenbilanz des gewählten Jahres anbieten.
