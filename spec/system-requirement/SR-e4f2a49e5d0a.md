---
id: be1be9f6-b912-49f9-b3ff-e4f2a49e5d0a
type: system-requirement
status: draft
title: Urlaubstage als freie Tage werten
rationale: Urlaub steht als Ganztagestermin im Kalender „Urlaub“.
requirement-type: functional
acceptance-criteria:
  - key: b832
    text: Gegeben ein Wochensoll von 40 h und ein Ganztagestermin im Kalender „Urlaub“ am Mittwoch, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 32,0 h Soll.
  - key: vmm4
    text: Gegeben ein Wochensoll von 40 h und ein mehrtägiger Ganztagestermin im Kalender „Urlaub“ von Donnerstag bis Sonntag, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 24,0 h Soll.
  - key: khnj
    text: Gegeben ein Wochensoll von 40 h und zwei Ganztagestermine im Kalender „Urlaub“ am selben Mittwoch, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 32,0 h Soll.
  - key: qz99
    text: Gegeben ein Wochensoll von 40 h und ein Ganztagestermin im Kalender „Urlaub“ am Samstag, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 40,0 h Soll.
  - key: gn47
    text: Gegeben ein Wochensoll von 40 h und ein Termin im Kalender „Urlaub“ am Mittwoch 08:00–12:00, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 40,0 h Soll.
  - key: qkd0
    text: Gegeben ein Wochensoll von 40 h und ein Ganztagestermin am Mittwoch in einem Kalender, der weder „Urlaub“ heißt noch ein Feiertagskalender ist, wenn die Wochenansicht dieser Woche angezeigt wird, dann zeigt sie 40,0 h Soll.
verification-method: test
refines:
  - { id: fb401b1c-1b74-41df-9801-e579925d4638, version: n2:e6a29963768c43a7, title: Urlaub und Feiertage senken das Soll }
based-on:
  - { id: 295796ba-02ae-4f7b-aed4-04c3e56146b3, version: n2:95e6a0f3ae585d20, title: Erkennung freier Tage }
---

Das System muss einen Tag von Montag bis Freitag, auf den ein Ganztagestermin im Kalender „Urlaub“ fällt, als freien Tag werten.
