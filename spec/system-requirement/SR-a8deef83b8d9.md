---
id: c469377e-7a3e-4b20-9cf9-a8deef83b8d9
type: system-requirement
status: draft
title: Stundenbilanz des Monats anzeigen
rationale: "Angenommen: Über einen Monat gleichen sich Wochen über und unter dem Soll aus, was keine einzelne Woche zeigt."
requirement-type: functional
acceptance-criteria:
  - key: cf7k
    text: Gegeben ein Wochensoll von 40 h, kein freier Tag und Arbeitstermine von zusammen 150 h im Februar 2027, wenn die Monatsansicht für Februar 2027 angezeigt wird, dann zeigt sie 150,0 h Ist-Stunden und 160,0 h Soll.
  - key: txrj
    text: Gegeben ein Wochensoll von 40 h ab der Woche vom 28. Dezember 2026 und kein freier Tag, wenn die Monatsansicht für Januar 2027 mit seinen 21 Tagen von Montag bis Freitag angezeigt wird, dann zeigt sie 168,0 h Soll.
  - key: q3rt
    text: Gegeben Arbeitstermine von je 8 h am 31. Dezember 2026 und am 1. Januar 2027 und kein weiterer im Januar 2027, wenn die Monatsansicht für Januar 2027 angezeigt wird, dann zeigt sie 8,0 h Ist-Stunden.
verification-method: test
refines:
  - { id: a46fcc7d-926b-4390-9326-66cf70020f4e, version: n2:f696cdeb9894e141, title: "Wenige feste Ansichten Woche, Monat, Jahr" }
based-on:
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:42b2d9d0cb256d8b, title: Inhalt der Ansichten }
---

Das System muss eine Monatsansicht mit der Stundenbilanz des gewählten Monats anbieten.
