---
id: fd7a4a1e-c8c3-4ca5-b924-acaee3fba97e
type: system-requirement
status: draft
title: Wochensoll ab einer Woche festlegen
rationale: Das Wochensoll bleibt nicht über die ganze Zeit gleich.
requirement-type: functional
acceptance-criteria:
  - key: xq3d
    text: Gegeben kein Wochensoll ist festgelegt, wenn der Nutzer 40 h ab der Woche vom 4. Januar 2027 festlegt, dann zeigt die Wochenansicht dieser Woche ohne freie Tage 40,0 h Soll.
  - key: j0v1
    text: Gegeben 40 h sind ab der Woche vom 4. Januar 2027 festgelegt, wenn der Nutzer 32 h ab derselben Woche festlegt, dann zeigt die Wochenansicht dieser Woche ohne freie Tage 32,0 h Soll.
  - key: hrhv
    text: Gegeben kein Wochensoll ist festgelegt, wenn der Nutzer 0 h oder 168 h festlegt, dann übernimmt das System den Wert.
  - key: fj97
    text: Gegeben 40 h sind festgelegt, wenn der Nutzer −1 h oder 169 h festlegen will, dann lehnt das System den Wert mit einer Meldung ab und die 40 h gelten weiter.
verification-method: test
refines:
  - { id: f304b2d2-15e5-409f-9a5a-feb761d603c1, version: n2:e6906768169a9892, title: Wochensoll kann sich ändern }
based-on:
  - { id: f8cdc323-744e-42b0-bf7f-bc8098cf2798, version: n2:9da2054af7a1a44d, title: Festlegen des Wochensolls }
---

Das System muss den Nutzer ein Wochensoll von mindestens 0 h und höchstens 168 h festlegen lassen, das ab einer gewählten Woche gilt.
