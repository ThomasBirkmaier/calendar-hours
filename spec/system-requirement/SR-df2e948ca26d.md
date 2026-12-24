---
id: 21c94d0e-67ba-40e6-b10d-df2e948ca26d
type: system-requirement
status: draft
title: Beim Start die aktuelle Woche zeigen
rationale: "Die Woche ist die Standardansicht. Angenommen: Meist geht es um die laufende Woche."
requirement-type: functional
acceptance-criteria:
  - key: vh71
    text: Gegeben heute ist Mittwoch, der 13. Januar 2027, wenn die App gestartet wird, dann zeigt sie die Wochenansicht der Woche vom 11. bis 17. Januar 2027.
  - key: cnx3
    text: Gegeben heute ist Sonntag, der 17. Januar 2027, wenn die App gestartet wird, dann zeigt sie die Wochenansicht der Woche vom 11. bis 17. Januar 2027.
  - key: kxcq
    text: Gegeben beim Beenden der App war die Jahresansicht offen, wenn die App erneut gestartet wird, dann zeigt sie die Wochenansicht der aktuellen Woche.
verification-method: test
refines:
  - { id: 6d5a5c54-006b-4013-ad91-e0b45259c9d7, version: n2:f696cdeb9894e141, title: "Wenige feste Ansichten Woche, Monat, Jahr" }
---

Das System muss beim Start die Wochenansicht der aktuellen Woche zeigen.
