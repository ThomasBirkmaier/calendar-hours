---
id: ce9b47f5-b512-4128-a41f-5ccedf27e2d8
type: system-requirement
status: approved
title: Move the strip with two fingers
rationale: "Assumed: On a Mac the pointer lies anywhere while the user looks at the strip, and two fingers rarely begin exactly sideways."
requirement-type: functional
acceptance-criteria:
  - key: dg9n
    text: Given the pointer lies over the numbers of the year on a Mac, when the user moves two fingers sideways by 30 points, then the strip follows them after the first 10 points.
  - key: dtcj
    text: Given the app is open on a Mac, when two fingers begin upwards by 1 point and then go sideways by 24 points, then the strip follows them after the first 10 points.
  - key: jfn6
    text: Given the app is open on a Mac, when the user moves two fingers up and down, then the strip stays in its place.
  - key: tcm4
    text: Given the user has moved the strip with two fingers on a Mac, when the trackpad reports nothing further, then the strip rests on a week and this week is selected.
verification-method: test
refines:
  - { id: 946c971b-867d-4781-8477-34ed9767d8f3, version: n2:8d92f2606aec4952, title: Use the app on a Mac like a Mac app }
based-on:
  - { id: c82b21cb-934c-4037-9637-b0fe0d490e6a, version: n2:b11c4aca83bcb97b, title: What a wide window on a Mac shows }
status-version: n2:682f7e8c49e0f06c
---

On a Mac the system shall move the strip when the user moves two fingers sideways on the trackpad, wherever the pointer lies in the window. Movements up and down leave the strip in its place.
