---
id: f6c1e1d7-6ed7-4ffb-a195-bbfacb6796b7
type: system-requirement
status: draft
title: Lead from the settings to the commute titles
rationale: "Assumed: Without this sentence nobody would learn that the app can count days on site. A statement does not ask for an answer from somebody who does not need them."
requirement-type: functional
acceptance-criteria:
  - key: pp6f
    text: Given no title is a commute title, when the user opens the settings, then they say that days on site are not counted.
  - key: v94n
    text: Given no title is a commute title and the settings are open, when the user taps “not counted”, then the app offers the selection of the commute titles.
  - key: qnh6
    text: Given “Office commute” is a commute title, when the user opens the settings, then they do not say that days on site are not counted.
verification-method: test
refines:
  - { id: c2d2455a-150b-43ad-9f1f-af837fe64252, version: n2:4d39739d3b5a192c, title: See days on site only when I use them }
based-on:
  - { id: 5f0262f6-47f7-4ffc-af08-a6aed3f50d45, version: n2:27591947c088bea3, title: Days on site are optional }
---

As long as no title is a commute title, the system shall lead from a sentence in the settings, which says that days on site are not counted, to the selection of the commute titles.
