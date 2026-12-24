---
id: 437fc9e9-98ec-4d40-8a88-c8bce72a41d5
type: system-requirement
status: draft
title: Kalender nur lesen
rationale: "Die Zeiten werden im Kalender gepflegt. Angenommen: Ein Schreibzugriff der Auswertung könnte sie verfälschen."
requirement-type: constraint
acceptance-criteria:
  - key: k7ch
    text: Gegeben der Quellcode der App, wenn er auf Aufrufe geprüft wird, die Kalendertermine anlegen, ändern oder löschen, dann findet die Prüfung keinen solchen Aufruf.
verification-method: inspection
refines:
  - { id: de9cab5a-d794-47e5-bbbc-3e4faff24c0f, version: n2:71f582bcd8f5b340, title: Zeiten nur im Kalender pflegen }
based-on:
  - { id: 43f73d3f-dc47-4b51-aca5-aa77f865bbb7, version: n2:d44425988b2650c9, title: "Kalender ist die Wahrheit, die Statistik liest nur" }
---

Das System darf keinen Termin im Gerätekalender anlegen, ändern oder löschen.
