---
id: 7bd6d55b-2ee5-459b-9ee9-eef3bb7f3142
type: system-requirement
status: draft
title: Als App auf dem iPhone laufen
rationale: "Angenommen: Der Gerätekalender auf dem iPhone enthält die Termine, sodass die Auswertung dort ohne weitere Datenquelle auskommt."
requirement-type: constraint
acceptance-criteria:
  - key: hhy7
    text: Gegeben ein iPhone mit iOS 27.0 und erlaubtem Kalenderzugriff, wenn die App installiert und gestartet wird, dann zeigt sie die Wochenansicht mit den Ist-Stunden aus dem Gerätekalender.
  - key: bwqw
    text: Gegeben ein iPhone mit der neuesten veröffentlichten Version von iOS und erlaubtem Kalenderzugriff, wenn die App installiert und gestartet wird, dann zeigt sie die Wochenansicht mit den Ist-Stunden aus dem Gerätekalender.
verification-method: demonstration
refines:
  - { id: 6fa0c002-acad-4fa5-b0ef-77adf8d013bd, version: n2:5943b620039c8f37, title: "Auf iPhone, Mac und im Widget" }
based-on:
  - { id: bf53fd2b-e520-481a-b91e-42cff101ca6a, version: n2:b2c063345acaeae7, title: Native Swift-App für iPhone und Mac mit Widget }
  - { id: fb951988-9178-4bc3-a95a-ccdbe1670945, version: n2:dad11152a4b3af54, title: Unterstützte Systemversionen }
---

Das System muss als App auf einem iPhone mit iOS 27 oder neuer laufen.
