---
name: text-size-cap
description: Which simctl content_size equals the app's 135% Dynamic Type cap, and how to prove the cap holds
metadata:
  type: reference
---

The app caps Dynamic Type at `...DynamicTypeSize.accessibility1` (`Tithe/TitheApp.swift`, grep `dynamicTypeSize(`). That is simctl `accessibility-medium`: `xcrun simctl ui <udid> content_size accessibility-medium`. Applies live, no relaunch. Restore with `content_size large`.

Proof the cap holds (2026-09-19): screenshots at `accessibility-medium` and `accessibility-large` were byte-identical (md5), while `extra-extra-extra-large` differed — so the comparison is sensitive. Repeat that three-way md5 when a claim about the cap matters.

Bottom-anchored statement screens grow UPWARD at the cap. First place to look for collisions is the headline against the status bar / nav row (the fork did exactly this). See [[release-build-driving]].
