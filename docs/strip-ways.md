# Ways of the strip

How the strip moves on its own, and what the app has to tell `Screen` for it. How it looks stands in
[Strip](design/strip.md), [Settings](design/settings.md) and [Home](design/home.md).

## Each week holds the cursor

The strip has a place, which a hand moves evenly, and is seen a little beside it. `Dial` goes from one to
the other and back. `Screen.pose(at:)` and all that follows from it is what is seen; `Motion` has the place.

- The faster the strip goes on its own, the less a week holds it, otherwise the weeks would shake. That
  counts for its own ways and for the momentum after a flick.
- Under a hand the strip has no speed of its own, so each week holds it as much as at rest, however fast the
  hand is. That counts for a finger on the strip, a swipe above it, a trackpad and a wheel. So nothing moves
  under a finger that rests, and nothing goes against one that slows down.
- Whoever takes hold of the strip or lets it go leaves it where it is seen.

## Three ways without a hand

`Journey` says which one the strip is on. The figures then do not follow the cursor, see
[Rules that keep the figures true](architecture.md#rules-that-keep-the-figures-true).

| Way | What the app does | What the screen does |
| --- | --- | --- |
| start | gives the first `StripPicture` to `fit(_:at:)` with the moment of now | the strip glides in, and the line of the week fills |
| first start | calls `openSettingsAtFirstStart` before that | the columns grow from their line, and nothing glides |
| a change of a setting | calls `show(_:in:_:at:)` once, with the settings and the facts from before | the strip goes to the week of the first working day that the change counts for, stays there and goes home |
| the settings close | takes the step | the strip goes to the present week |

- The way home is planned together with the way to the week, so nothing has to wake the screen for it.
- A change that belongs to no week, one that comes while a hand holds the strip, and each one with Reduce
  Motion is seen in place.
- A hand on the strip ends each way at once, and all that is known is seen at once.

## A new reading

It never replaces the columns at once.

1. `StripPicture(…).replacing(last, on: screen.scale(at: now))` takes over the columns that are seen.
2. `screen.fit(picture, at: now)` lets them go evenly to the new ones. On the way to a changed week they
   set out when the strip arrives there. Columns that are on their way from the change before go on to
   its end meanwhile, because the figures already tell of it.
3. As long as `screen.tellsOfLastFacts(at:)` is true, `HomePage` is made of the facts from before the
   change. Then all figures turn in one frame.
