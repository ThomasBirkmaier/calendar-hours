---
id: ec578039-3267-41e7-be73-97a3eb9f53ca
type: system-requirement
status: draft
title: Stundenbilanz des Monats anzeigen
rationale: "Angenommen: Über einen Monat gleichen sich Wochen über und unter dem Soll aus, was keine einzelne Woche zeigt."
requirement-type: functional
acceptance-criteria:
  - key: rj9r
    text: Gegeben ein Wochensoll von 40 h, kein freier Tag und Arbeitstermine von zusammen 150 h im Februar 2027, wenn die Monatsansicht für Februar 2027 angezeigt wird, dann zeigt sie 150,0 h Ist-Stunden und 160,0 h Soll.
  - key: hm58
    text: Gegeben ein Wochensoll von 40 h ab der Woche vom 28. Dezember 2026 und kein freier Tag, wenn die Monatsansicht für Januar 2027 mit seinen 21 Tagen von Montag bis Freitag angezeigt wird, dann zeigt sie 168,0 h Soll.
  - key: qkz8
    text: Gegeben Arbeitstermine von je 8 h am 31. Dezember 2026 und am 1. Januar 2027 und kein weiterer im Januar 2027, wenn die Monatsansicht für Januar 2027 angezeigt wird, dann zeigt sie 8,0 h Ist-Stunden.
verification-method: test
refines:
  - { id: 23de8cd8-aeb7-4def-a028-2e8ac06e41cf, version: n2:f696cdeb9894e141, title: "Wenige feste Ansichten Woche, Monat, Jahr" }
based-on:
  - { id: d152b330-db5e-483e-a985-f37a42161466, version: n2:42b2d9d0cb256d8b, title: Inhalt der Ansichten }
---

Das System muss eine Monatsansicht mit der Stundenbilanz des gewählten Monats anbieten.
