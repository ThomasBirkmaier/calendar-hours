---
id: 62568332-bad7-467f-827b-f0da1184faff
type: decision
status: approved
title: How days off are recognised
status-version: n2:6b63b68987102345
---

Decided:

- Holidays come from a holiday calendar.
- The user selects the non-working holidays once by title; the selection applies to all years. The description is not enough: Apple gives none for Good Friday nor for Carnival Monday, and Google lists International Women's Day as a holiday in Bavaria, although it is none there.
- There are no half days of vacation.
- A sick day is not in the vacation calendar. It is an all-day event in the work calendar and is recognised by its title.
- A sick day lowers the target hours like a day of vacation.
- A weekday lowers the target hours once, even if it is a day off for several reasons.

Open:

1. How does the app know the titles for sickness? Assumed: The user selects them from the titles of the all-day events in the work calendar.
2. Which reason does the app name when a weekday is a day off for several reasons? Assumed: The holiday before the sickness and the sickness before the vacation.
3. How exactly must a title match a sick title or a non-working holiday? Assumed: Completely; upper and lower case and spaces at either end make no difference.
4. How does the user learn that the non-working holidays still have to be selected? Assumed: The app asks for them as long as there are holidays and none of them is non-working: in the settings, in the week view of this week, and when the user confirms the suggestions. It selects none itself, because the device calendar does not say which holidays are off.
5. How does the user say that no holiday is off? Assumed: With “None” as the holiday calendar. An empty selection means that nobody has answered yet.
6. Does the app tell of a new title in a later year? Assumed: No. The selection offers the titles of the last, the current and the next year and those of the year on show, whenever the user opens it.
