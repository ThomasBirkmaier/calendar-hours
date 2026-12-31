---
id: 373c6802-d438-411b-b346-ffd7e36d99bb
type: system-requirement
status: approved
title: Show the time with the commute
rationale: The actual hours alone do not say how much time the work takes together with the way there. The screen stays calm at rest, so this time stands only with the opened hours. Without a commute event it would only repeat the actual hours.
requirement-type: functional
acceptance-criteria:
  - key: s75s
    text: Given the work event “Project work” 08:00–12:00 and the commute events “Train” 07:15–08:00 and 12:00–12:45 on Monday as the only events of the week, when the user opens the actual hours of this week, then the app shows 4 h of actual hours and 5.5 h with the commute.
  - key: zjn7
    text: Given a commute event 07:00–08:00 and a work event 07:30–09:00 on Monday as the only events of the week, when the user opens the target hours of this week, then the app shows 2 h with the commute.
  - key: nkn3
    text: Given a work event 08:00–12:00 and a commute event 09:00–10:00 on Monday as the only events of the week, when the user opens the actual hours of this week, then the app shows 4 h with the commute.
  - key: x8v8
    text: Given a week with work events and no commute event, when the user opens the actual hours of this week, then the app shows no time with the commute.
  - key: j4bj
    text: Given a week with a commute event and no open number, when its week view is shown outside a wide window, then it shows no time with the commute.
  - key: xkd3
    text: Given a wide window and a week with a work event 08:00–12:00 and a commute event 07:00–08:00 on Monday, when its week view is shown with no number open or with the actual hours of a month open, then it shows 5 h with the commute.
  - key: xnf1
    text: Given February 2027 has 150 h of actual hours and commute events of 18 h that overlap no work event, when the user opens the actual hours of February 2027, then the app shows 168 h with the commute.
  - key: myyt
    text: Given 2027 has 1,400 h of actual hours and commute events of 150 h that overlap no work event, when the user opens the actual hours of 2027, then the app shows 1,550 h with the commute.
  - key: fhtg
    text: Given a commute event from Sunday 23:30 to Monday 00:30 and a work event on this Monday 08:00–12:00, when the user opens the actual hours of the week of this Monday, then the app shows 4.5 h with the commute.
  - key: zd4t
    text: Given five days off from Monday to Friday, no work event and a commute event on Wednesday, when the user opens the actual hours of this week, then the app shows that the week is off and no time with the commute.
  - key: knxf
    text: Given “Vacation” has the calendar role vacation and is missing in the device calendar and a week has a work event 08:00–12:00 and a commute event 07:00–08:00 on Monday, when the user opens the actual hours of this week, then the app shows 5 h with the commute.
  - key: rsjr
    text: Given “Commute” and “Car” have the calendar role commute and “Car” is missing in the device calendar, when the user opens the actual hours of a week with an event in “Commute”, then the app shows no time with the commute.
  - key: ggfm
    text: Given February 2027 has 168 h with the commute, when the user opens the titles of work in this month outside a wide window, then the app shows no time with the commute until the user closes them.
verification-method: test
refines:
  - { id: 8c348f77-ae7e-4651-a23d-96190bcfc579, version: n2:7a0ce75ed9b1b258, title: See the time with the commute }
based-on:
  - { id: e54624a4-52fa-4db1-97df-2ccdc3026727, version: n2:fd7119b0ef6f4bc0, title: How working hours are counted }
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:31a09453ce42bd06, title: What the views contain }
  - { id: c82b21cb-934c-4037-9637-b0fe0d490e6a, version: n2:b11c4aca83bcb97b, title: What a wide window on a Mac shows }
  - { id: 43b53da7-4855-4cfc-abbb-f3a8c13c0b2f, version: n2:b39ea59c1e956e2c, title: Hour totals of other calendars }
status-version: n2:7c6a07f1a5ca2a33
---

While the actual hours or the target hours of a week, a month or a year are open, the system shall show the time with the commute of this period, if a commute event touches it and the system does not show that it is off. In a wide window it shows that of the selected week also while another number or none is open. Outside a wide window it makes room while the hours of titles are open.
