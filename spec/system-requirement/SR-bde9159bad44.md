---
id: 4092c708-8735-4396-8cc1-bde9159bad44
type: system-requirement
status: draft
title: Anwesenheitsquote anzeigen
rationale: "Angenommen: Erst der Anteil macht das Verhältnis von Homeoffice zu vor Ort über verschieden lange Zeiträume vergleichbar."
requirement-type: functional
acceptance-criteria:
  - key: zftc
    text: Gegeben eine Woche mit Anwesenheitstagen am Montag und Dienstag und Arbeitsterminen ohne Pendeltermin von Mittwoch bis Freitag, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie eine Anwesenheitsquote von 40 %.
  - key: b36t
    text: Gegeben eine Woche mit einem Anwesenheitstag am Montag, Arbeitsterminen ohne Pendeltermin am Dienstag und Mittwoch und keinem Termin am Donnerstag und Freitag, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie eine Anwesenheitsquote von 33 %.
  - key: r9mq
    text: Gegeben eine Woche mit einem Anwesenheitstag am Montag, einem Arbeitstermin ohne Pendeltermin am Dienstag und einem Arbeitstermin am Samstag, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie eine Anwesenheitsquote von 50 %.
  - key: x6z0
    text: Gegeben eine Woche ohne erfassten Tag, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie keine Anwesenheitsquote.
  - key: b275
    text: Gegeben ein Monat mit 5 Anwesenheitstagen und 20 erfassten Tagen, wenn die Monatsansicht dieses Monats angezeigt wird, dann zeigt sie eine Anwesenheitsquote von 25 %.
  - key: wqw6
    text: Gegeben ein Jahr mit 110 Anwesenheitstagen und 220 erfassten Tagen, wenn die Jahresansicht dieses Jahres angezeigt wird, dann zeigt sie eine Anwesenheitsquote von 50 %.
verification-method: test
refines:
  - { id: 9435eb3e-65bb-4cb4-8504-0f6a7d3d2625, version: n2:51dfd297a08372b2, title: Homeoffice- und Vor-Ort-Quote auswerten }
based-on:
  - { id: 6586d915-7ed9-48fb-b4a5-2849e158af17, version: n2:889a8c3239e775d0, title: Berechnung der Anwesenheitsquote }
  - { id: d152b330-db5e-483e-a985-f37a42161466, version: n2:42b2d9d0cb256d8b, title: Inhalt der Ansichten }
---

Das System muss in jeder Ansicht die Anwesenheitsquote des gewählten Zeitraums anzeigen. Sie ist der Anteil der Anwesenheitstage an den erfassten Tagen, in Prozent.
