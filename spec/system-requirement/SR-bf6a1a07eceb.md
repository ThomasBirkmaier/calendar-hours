---
id: e1febbc3-74c3-4814-b4eb-bf6a1a07eceb
type: system-requirement
status: draft
title: Select commute titles
rationale: The title of a commute can be anything, so the app cannot prescribe it.
requirement-type: functional
acceptance-criteria:
  - key: mzc6
    text: Given the work calendar holds “Office commute”, “Project work” and a second event “Office commute”, when the user opens the selection, then it offers “Office commute” and “Project work” once each.
  - key: xchn
    text: Given the work calendar holds “Office commute” and an event “Running” exists only in another calendar, when the user opens the selection, then it does not offer “Running”.
  - key: v4nd
    text: Given “Office commute” and “Project work” are offered, when the user selects both, then both are commute titles.
  - key: b2b1
    text: Given “Office commute” is a commute title, when the user clears its selection, then “Office commute” is no longer a commute title.
  - key: k399
    text: Given the user has not selected anything yet, when the user opens the selection, then no title is a commute title.
  - key: d9q7
    text: Given “Office commute” is a commute title, when the app is quit and started again, then “Office commute” is still a commute title.
  - key: m3s8
    text: Given the work calendar holds the timed events “Office commute” and “office commute”, when the user opens the selection, then it offers one title for both.
  - key: h8ck
    text: Given “Office commute” is a commute title and no event in the work calendar has this title, when the user opens the selection, then it offers “Office commute” as selected.
verification-method: test
refines:
  - { id: 86c9aca3-e3ef-4443-9f8f-80fc82bfa823, version: n2:e6d5b0d665d841e6, title: Separate commute time from working time }
based-on:
  - { id: fc3160f4-1ed7-4e8a-afd3-743ff047f9a6, version: n2:80855dff8c8b84e0, title: How commute time is recognised }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:733e274da85be561, title: How calendars are assigned }
---

The system shall let the user select the commute titles from the titles of the timed events in the work calendar and the titles that are already commute titles.

This contradicts “Treat events in a commute calendar as commute events”, and the app follows that requirement. Open: Is this requirement obsolete? Assumed: Yes, because no title means commute time any more.
