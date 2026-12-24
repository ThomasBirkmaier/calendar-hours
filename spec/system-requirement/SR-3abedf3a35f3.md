---
id: 37f25701-ea19-4098-a333-3abedf3a35f3
type: system-requirement
status: draft
title: Kalender nur lesen
rationale: "Die Zeiten werden im Kalender gepflegt. Angenommen: Ein Schreibzugriff der Auswertung könnte sie verfälschen."
requirement-type: constraint
acceptance-criteria:
  - key: zctc
    text: Gegeben der Quellcode der App, wenn er auf Aufrufe geprüft wird, die Kalendertermine anlegen, ändern oder löschen, dann findet die Prüfung keinen solchen Aufruf.
verification-method: inspection
refines:
  - { id: 7088ddd6-dbf9-439e-93f3-cf3133b4eb12, version: n2:71f582bcd8f5b340, title: Zeiten nur im Kalender pflegen }
based-on:
  - { id: 34ed9f26-6019-4e41-bcce-361d7b2f101a, version: n2:d44425988b2650c9, title: "Kalender ist die Wahrheit, die Statistik liest nur" }
---

Das System darf keinen Termin im Gerätekalender anlegen, ändern oder löschen.
