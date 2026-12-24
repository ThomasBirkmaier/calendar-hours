---
id: 94fb5487-bf0d-4df0-af14-3c76a3eac20e
type: system-requirement
status: draft
title: Soll je freiem Tag senken
rationale: Gearbeitet wird von Montag bis Freitag, also entfällt auf jeden dieser fünf Tage ein Fünftel des Wochensolls.
requirement-type: functional
acceptance-criteria:
  - key: ncry
    text: Gegeben ein Wochensoll von 40 h und kein freier Tag, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 40,0 h Soll.
  - key: yvnr
    text: Gegeben ein Wochensoll von 40 h und ein freier Tag am Mittwoch, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 32,0 h Soll.
  - key: xtqh
    text: Gegeben ein Wochensoll von 40 h und fünf freie Tage von Montag bis Freitag, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 0,0 h Soll.
verification-method: test
refines:
  - { id: 4a846519-3e17-49cf-a62e-ad44f9c6bfe1, version: n2:625303cd47b02ceb, title: Urlaub und Feiertage senken das Soll }
based-on:
  - { id: 3f591129-28d7-4884-b19f-887e842d48d0, version: n2:8e8d240b0c2f276c, title: Erkennung freier Tage }
---

Das System muss das Soll je freiem Tag um ein Fünftel des Wochensolls senken.
