---
id: 99865d8a-bf5a-412f-a785-de43ea6f3d3f
type: system-requirement
status: draft
title: Tage vor Ort am Pendeltermin erkennen
rationale: "Angenommen: Wer vor Ort arbeitet, trägt den Weg als Pendeltermin ein, sodass keine zusätzliche Angabe nötig ist."
requirement-type: functional
acceptance-criteria:
  - key: j348
    text: Gegeben eine Woche mit Arbeitsterminen von Montag bis Freitag und einem Pendeltermin am Montag, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie eine Anwesenheitsquote von 20 %.
  - key: qrpd
    text: Gegeben eine Woche mit Arbeitsterminen von Montag bis Freitag und zwei Pendelterminen am Montag, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie eine Anwesenheitsquote von 20 %.
  - key: rx18
    text: Gegeben eine Woche mit Arbeitsterminen von Montag bis Freitag und ohne Pendeltermin, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie eine Anwesenheitsquote von 0 %.
verification-method: test
refines:
  - { id: aa88fcc7-7cf6-40a8-979d-07873d3b0a8d, version: n2:51dfd297a08372b2, title: Homeoffice- und Vor-Ort-Quote auswerten }
based-on:
  - { id: 44c52642-34c4-474b-a504-f16e854e8596, version: n2:23b047b95692a42f, title: Berechnung der Anwesenheitsquote }
  - { id: 2d58c751-cecf-4899-9cb7-2afdb4ba72df, version: n2:95d61a5eaef91039, title: Erkennung der Pendelzeit }
---

Das System muss einen Tag von Montag bis Freitag, an dem ein Pendeltermin beginnt, als Anwesenheitstag werten.
