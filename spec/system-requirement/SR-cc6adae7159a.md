---
id: 7cea089c-0c1c-4edb-8838-cc6adae7159a
type: system-requirement
status: draft
title: Als App auf dem iPhone laufen
rationale: "Angenommen: Der Gerätekalender auf dem iPhone enthält die Termine, sodass die Auswertung dort ohne weitere Datenquelle auskommt."
requirement-type: constraint
acceptance-criteria:
  - key: n5gt
    text: Gegeben ein iPhone mit iOS 26 und erlaubtem Kalenderzugriff, wenn die App installiert und gestartet wird, dann zeigt sie die Wochenansicht mit den Ist-Stunden aus dem Gerätekalender.
  - key: jcxw
    text: Gegeben ein iPhone mit der neuesten veröffentlichten Version von iOS und erlaubtem Kalenderzugriff, wenn die App installiert und gestartet wird, dann zeigt sie die Wochenansicht mit den Ist-Stunden aus dem Gerätekalender.
verification-method: demonstration
refines:
  - { id: b3279607-486d-4554-90b1-4a8559522c0c, version: n2:4a099c996b6e445a, title: "Auf iPhone, Mac und im Widget" }
based-on:
  - { id: fc20ba40-7e4a-409f-8143-2b996689c307, version: n2:b2c063345acaeae7, title: Native Swift-App für iPhone und Mac mit Widget }
  - { id: 5031cdd9-7d2d-4524-9380-dcb8a9de8861, version: n2:aed7378b459e28f4, title: Unterstützte Systemversionen }
---

Das System muss als App auf einem iPhone mit iOS 26 oder neuer laufen.
