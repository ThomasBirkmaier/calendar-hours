---
id: 9308a701-fc58-41cf-a70a-59d7ab86cc7e
type: system-requirement
status: draft
title: Stundenbilanz des Monats anzeigen
rationale: "Angenommen: Über einen Monat gleichen sich Wochen über und unter dem Soll aus, was keine einzelne Woche zeigt."
requirement-type: functional
acceptance-criteria:
  - key: np8h
    text: Gegeben ein Wochensoll von 40 h, kein freier Tag und Arbeitstermine von zusammen 150 h im Februar 2027, wenn die Monatsansicht für Februar 2027 angezeigt wird, dann zeigt sie 150,0 h Ist-Stunden und 160,0 h Soll.
  - key: wwwy
    text: Gegeben ein Wochensoll von 40 h ab der Woche vom 28. Dezember 2026 und kein freier Tag, wenn die Monatsansicht für Januar 2027 mit seinen 21 Tagen von Montag bis Freitag angezeigt wird, dann zeigt sie 168,0 h Soll.
  - key: k7xb
    text: Gegeben Arbeitstermine von je 8 h am 31. Dezember 2026 und am 1. Januar 2027 und kein weiterer im Januar 2027, wenn die Monatsansicht für Januar 2027 angezeigt wird, dann zeigt sie 8,0 h Ist-Stunden.
verification-method: test
refines:
  - { id: 15392b4b-2346-471d-a502-fe1cfd560422, version: n2:f696cdeb9894e141, title: "Wenige feste Ansichten Woche, Monat, Jahr" }
based-on:
  - { id: 9c580b97-d93b-48f1-9a15-e84a25843265, version: n2:42b2d9d0cb256d8b, title: Inhalt der Ansichten }
---

Das System muss eine Monatsansicht mit der Stundenbilanz des gewählten Monats anbieten.
