---
id: 84e4ad5e-4282-40c8-b7cc-e04c9ba8cdb0
type: system-requirement
status: draft
title: Stundenbilanz der Woche im Widget anzeigen
rationale: Das Widget zeigt den Stand auf einen Blick, ohne dass die App geöffnet werden muss.
requirement-type: functional
acceptance-criteria:
  - key: smj7
    text: Gegeben die aktuelle Woche hat 22,5 h Ist-Stunden und 40,0 h Soll, wenn das Widget auf dem Home-Bildschirm des iPhone aufgefrischt wird, dann zeigt es 22,5 h Ist-Stunden und 40,0 h Soll.
  - key: rd50
    text: Gegeben die aktuelle Woche hat 22,5 h Ist-Stunden und 40,0 h Soll, wenn das Widget auf dem Schreibtisch des Mac aufgefrischt wird, dann zeigt es 22,5 h Ist-Stunden und 40,0 h Soll.
  - key: wy13
    text: Gegeben für die aktuelle Woche gilt kein Wochensoll und sie hat 22,5 h Ist-Stunden, wenn das Widget aufgefrischt wird, dann zeigt es 22,5 h Ist-Stunden und kein Soll.
verification-method: test
refines:
  - { id: bfe64d58-2966-46c9-8fe4-97991ed353ef, version: n2:4a099c996b6e445a, title: "Auf iPhone, Mac und im Widget" }
based-on:
  - { id: d0431e81-6e3e-4c2a-b04e-e4c096df3c9c, version: n2:b2c063345acaeae7, title: Native Swift-App für iPhone und Mac mit Widget }
  - { id: 0a793482-2b22-4302-a3f0-c7b82a0db6f1, version: n2:8058df75fe1a4864, title: Inhalt und Ort des Widgets }
---

Das System muss ein Widget mit der Stundenbilanz der aktuellen Woche anbieten.
