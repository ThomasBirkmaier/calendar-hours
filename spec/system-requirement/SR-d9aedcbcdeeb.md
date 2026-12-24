---
id: d924adc4-d708-4522-8222-d9aedcbcdeeb
type: system-requirement
status: draft
title: Als App auf dem iPhone laufen
rationale: "Angenommen: Der Gerätekalender auf dem iPhone enthält die Termine, sodass die Auswertung dort ohne weitere Datenquelle auskommt."
requirement-type: constraint
acceptance-criteria:
  - key: jcbh
    text: Gegeben ein iPhone mit iOS 26 und erlaubtem Kalenderzugriff, wenn die App installiert und gestartet wird, dann zeigt sie die Wochenansicht mit den Ist-Stunden aus dem Gerätekalender.
  - key: j90z
    text: Gegeben ein iPhone mit der neuesten veröffentlichten Version von iOS und erlaubtem Kalenderzugriff, wenn die App installiert und gestartet wird, dann zeigt sie die Wochenansicht mit den Ist-Stunden aus dem Gerätekalender.
verification-method: demonstration
refines:
  - { id: 82f64e47-6873-4641-833c-8eb0cc5241c8, version: n2:4a099c996b6e445a, title: "Auf iPhone, Mac und im Widget" }
based-on:
  - { id: 92492a17-abd1-4e4b-8e21-8b5fb9595e74, version: n2:b2c063345acaeae7, title: Native Swift-App für iPhone und Mac mit Widget }
  - { id: 97aaa25b-cfd3-4188-8d05-e0161ea32ae3, version: n2:aed7378b459e28f4, title: Unterstützte Systemversionen }
---

Das System muss als App auf einem iPhone mit iOS 26 oder neuer laufen.
