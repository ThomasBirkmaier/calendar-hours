---
id: aba5a310-05e4-4243-854c-d0bae7c1d078
type: system-requirement
status: draft
title: Jede Woche mit ihrem damaligen Wochensoll auswerten
rationale: Eine Änderung des Wochensolls darf die Auswertung früherer Wochen nicht nachträglich verändern.
requirement-type: functional
acceptance-criteria:
  - key: gw3k
    text: Gegeben 40 h gelten ab der Woche vom 4. Januar 2027 und 32 h ab der Woche vom 1. März 2027, wenn die Woche vom 22. Februar 2027 ohne freie Tage angezeigt wird, dann zeigt sie 40,0 h Soll.
  - key: w2w7
    text: Gegeben 40 h gelten ab der Woche vom 4. Januar 2027 und 32 h ab der Woche vom 1. März 2027, wenn die Woche vom 1. März 2027 ohne freie Tage angezeigt wird, dann zeigt sie 32,0 h Soll.
  - key: cff5
    text: Gegeben das früheste Wochensoll gilt ab der Woche vom 4. Januar 2027, wenn die Woche vom 28. Dezember 2026 angezeigt wird, dann zeigt sie kein Soll.
verification-method: test
refines:
  - { id: 98e46c89-0e64-44ec-9b0a-36fa9418bfc0, version: n2:e6906768169a9892, title: Wochensoll kann sich ändern }
based-on:
  - { id: 30dc40df-4eee-4611-b77a-1415cee6f29e, version: n2:9da2054af7a1a44d, title: Festlegen des Wochensolls }
---

Das System muss für jede Woche das Wochensoll verwenden, dessen Startwoche von allen Startwochen, die nicht nach dieser Woche liegen, die späteste ist.
