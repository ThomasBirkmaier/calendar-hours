---
id: f6c1e1d7-6ed7-4ffb-a195-bbfacb6796b7
type: system-requirement
status: approved
title: Lead from the settings to the commute calendars
rationale: "Assumed: Without this sentence nobody would learn that the app can count days on site. A statement does not ask for an answer from somebody who does not need them. The names of the calendars alone do not show what a choice does."
requirement-type: functional
acceptance-criteria:
  - key: pp6f
    text: Given no calendar has the calendar role commute, when the user opens the settings, then they say that days on site are not counted.
  - key: v94n
    text: Given no calendar has the calendar role commute and the settings are open, when the user taps “not counted”, then the app offers the selection of the commute calendars.
  - key: qnh6
    text: Given “Commute” has the calendar role commute, when the user opens the settings, then they do not say that days on site are not counted.
  - key: ds82
    text: Given no calendar has the calendar role commute and “Trips” has no calendar role, when the user opens the selection of the commute calendars, then the app says that commutes in a calendar of their own do not count as work and that a day with one is on site.
  - key: syxc
    text: Given “Commute” has the calendar role commute, when the user opens the selection of the commute calendars, then the app does not say what a commute calendar does.
  - key: r4hj
    text: Given no calendar has the calendar role commute and every calendar has another one, when the user opens the selection of the commute calendars, then the app says that commutes in a calendar of their own do not count as work, that a day with one is on site and that all calendars are in use.
verification-method: test
refines:
  - { id: c2d2455a-150b-43ad-9f1f-af837fe64252, version: n2:669b48c02e47eb78, title: See days on site only when I use them }
based-on:
  - { id: 5f0262f6-47f7-4ffc-af08-a6aed3f50d45, version: n2:642704b475a902db, title: Days on site are optional }
status-version: n2:6a2aca38468cd1ff
---

As long as no calendar has the calendar role commute, the system shall lead from a sentence in the settings, which says that days on site are not counted, to the selection of the commute calendars, which says what a commute calendar does.
