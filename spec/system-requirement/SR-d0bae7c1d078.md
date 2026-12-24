---
id: aba5a310-05e4-4243-854c-d0bae7c1d078
type: system-requirement
status: draft
title: Jeden Tag mit seinem damaligen Wochensoll auswerten
rationale: Eine Änderung des Wochensolls darf die Auswertung früherer Monate nicht nachträglich verändern.
requirement-type: functional
acceptance-criteria:
  - key: fsw4
    text: Gegeben 40 h gelten ab Januar 2027 und 32 h ab März 2027, wenn die Monatsansicht für Februar 2027 mit 20 Tagen von Montag bis Freitag ohne freie Tage angezeigt wird, dann zeigt sie 160,0 h Soll.
  - key: mmbr
    text: Gegeben 40 h gelten ab Januar 2027 und 32 h ab März 2027, wenn die Woche vom 1. März 2027 ohne freie Tage angezeigt wird, dann zeigt sie 32,0 h Soll.
  - key: bnq3
    text: Gegeben 40 h gelten ab Januar 2027 und 30 h ab April 2027, wenn die Woche vom 29. März bis 4. April 2027 ohne freie Tage angezeigt wird, dann zeigt sie 36,0 h Soll, die Summe aus dreimal 8 h und zweimal 6 h.
  - key: ts0m
    text: Gegeben das früheste Wochensoll sind 40 h ab Januar 2027, wenn die Woche vom 28. Dezember 2026 bis 3. Januar 2027 ohne freie Tage angezeigt wird, dann zeigt sie 8,0 h Soll, weil nur am Freitag ein Wochensoll gilt.
  - key: fdcn
    text: Gegeben das früheste Wochensoll gilt ab Januar 2027, wenn die Woche vom 21. bis 27. Dezember 2026 angezeigt wird, dann zeigt sie kein Soll.
verification-method: test
refines:
  - { id: 98e46c89-0e64-44ec-9b0a-36fa9418bfc0, version: n2:e6906768169a9892, title: Wochensoll kann sich ändern }
based-on:
  - { id: 30dc40df-4eee-4611-b77a-1415cee6f29e, version: n2:9da2054af7a1a44d, title: Festlegen des Wochensolls }
---

Das System muss für jeden Tag das Wochensoll verwenden, dessen Startmonat von allen Startmonaten, die nicht nach dem Monat dieses Tages liegen, der späteste ist.
