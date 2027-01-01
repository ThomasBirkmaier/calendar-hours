# Glossary

These terms have exactly one meaning in the requirements under `spec/`. Numbers stand there in the format of the region United States, dates as “13 January 2027” and times of day in the 24-hour format; the app shows them as the device does.

| Term | Meaning |
| --- | --- |
| Actual hours | The time within a period that is covered by at least one work event, whether past or future. |
| Attendance day | A recorded day that counts as on site for the attendance rate. The requirements state which days these are. |
| Attendance rate | The share of attendance days in the recorded days of a period, in percent. There is none as long as no calendar has the calendar role commute. |
| Calendar access | The permission of the operating system for the app to read the device calendar. |
| Calendar hours | The time within a period that is covered by at least one event of a calendar. All-day events do not count. |
| Calendar role | What a calendar holds for the evaluation: work, vacation, holidays or commute. A calendar has at most one calendar role. |
| Cause | Why the app cannot determine a number: the calendar access is missing, no calendar has the calendar role work, or a calendar with a calendar role is a missing calendar. |
| Commute calendar | A calendar with the calendar role commute. “The commute calendar” means all of them, if there are several. |
| Commute event | A timed event in a commute calendar. |
| Day at home | A recorded day that is neither a day on site nor a day off. |
| Day off | A weekday on which no work has to be done because of vacation, sickness or a non-working holiday. |
| Day on site | A weekday on which a commute event starts, also if it is a day off. A day off without a commute event is no day on site, but an attendance day. |
| Device calendar | The calendars that are set up in the Calendar app on the iPhone or Mac, in the state that has reached the device. |
| Difference | The shown actual hours minus the shown target hours of a week. |
| Holiday | An all-day event in a holiday calendar. |
| Holiday calendar | A calendar with the calendar role holidays. |
| Hours of a title | The time within a period that is covered by at least one event of a calendar with this title; for the work calendar, by at least one work event with it. All-day events do not count. |
| Hours summary | The actual hours and the target hours of a period side by side. |
| Large widget | The widget with a list of weeks in the large square size that the operating system offers for the Home Screen of the iPhone. |
| Left-out calendar | A calendar in the device calendar without a calendar role that the user has left out. The app shows it only in the settings. |
| Medium widget | The widget in the medium of the sizes that the operating system offers. |
| Missing calendar | A calendar with a calendar role that the device calendar does not hold. The requirements state by what the app finds it on a device. |
| Non-working holiday | A holiday whose title the user has selected as non-working. |
| On-site goal | The attendance rate that the user wants to reach in every month, in whole percent. It counts as long as at least one calendar has the calendar role commute. |
| Open a number | Let the app show in place what the number is made of: the actual hours and the target hours of a week open its days, those of a month its weeks, those of a year its months, an attendance rate its days, the remaining on-site days the weekdays of the month, and the hours of a title its events. The requirements state what the calendar hours of an other calendar open. In a wide window the actual hours and the target hours of the selected week are open as long as the user has opened no other number; there, “no number is open” means that no other one is. |
| Open day | A weekday from today on that is not a recorded day. |
| Other calendar | A calendar in the device calendar without a calendar role that the user has not left out. |
| Period | A week, a month or a year. |
| Recorded day | A weekday on which a work event or a commute event starts or that is a day off. |
| Rectangular widget | The widget in the wide size that the operating system offers for the Lock Screen of the iPhone. |
| Remaining on-site days | The smallest number of further attendance days with which the attendance rate of a month, rounded to whole percent, reaches the on-site goal when all its open days have become recorded days. |
| Role word | A whole word in the name of a calendar, in upper or lower case, that points to a calendar role: “work”, “job” or “Arbeit” to work, “vacation” or “Urlaub” to vacation, “holidays” or “Feiertage” to holidays, “commute”, “commutes”, “commuting”, “Pendeln” or “Arbeitsweg” to commute. “Office”, “business”, “Büro” and “beruflich” point to work as well, but only in a name without any other word, and only when no calendar is suggested for work by the words above. |
| Round widget | A widget in the round size that the operating system offers for the Lock Screen of the iPhone. The app has three of them: of the week, of the month and the year, and of all three periods. |
| Setting | What the user sets in the app: calendar roles, left-out calendars, weekly targets, sick titles, non-working holidays and on-site goal. Each calendar role, each choice to leave a calendar out, each start month and each title is a setting of its own. |
| Sick day | A weekday on which an all-day event with a sick title in the work calendar falls. |
| Sick title | A title that the user has selected as sickness. |
| Small widget | The widget in the smallest of the sizes that the operating system offers for the Home Screen of the iPhone and the desktop of the Mac. |
| Start month | The month from whose first day a weekly target applies. The earliest weekly target also applies before it, so the app shows no start month for it. |
| Strip | The weeks side by side at the bottom of the screen. The week under its cursor is the selected week. |
| Target hours | The hours to be worked in a period. Each weekday contributes one fifth of the weekly target that applies on that day; days off lower the target hours. |
| Target hours up to today | The target hours of all days of a period up to and including today. |
| Text size | The size of the text that the user has set in the operating system, from the smallest to the largest of the sizes for accessibility. |
| Time with the commute | The time within a period that is covered by at least one work event or commute event, whether past or future. |
| Timed event | An event with a start time and an end time, so not an all-day event. |
| Title | The title of an event in the device calendar. Titles that differ only in upper and lower case or in spaces at either end are the same title. All events without a title have the same title. |
| Vacation calendar | A calendar with the calendar role vacation. “The vacation calendar” means all of them, if there are several. |
| View | Week view, month view or year view: the part of the screen with the numbers of the selected week, month or year. All three stand together on one screen. |
| VoiceOver | The screen reader of the operating system: it speaks what stands on the screen and lets the user operate it without seeing it. |
| Week | Monday 00:00 to Sunday 24:00. |
| Weekday | A day from Monday to Friday. |
| Weekly target | The hours that the user sets as the working time of a week without days off. |
| Widget of seven weeks | The calm widget in the large square size that the operating system offers for the Home Screen of the iPhone. It shows the current week and the six weeks before it as columns. |
| Wide window | A window of the app on a Mac that has room for the days of the selected week, whatever number is open. Only the open settings can take their place. The [design](design/mac.md#rule) states from which width on. |
| Work calendar | A calendar with the calendar role work. “The work calendar” means all of them, if there are several. |
| Work event | A timed event in the work calendar. |
