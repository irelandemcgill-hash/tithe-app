# Fork 2: Copy & Metadata Cleanup (C3 + C4)

**Copy everything below into a fresh Claude Code session at the project root.**

---

You are picking up two small, isolated cleanup tasks on Tithe, a native SwiftUI iOS app at `/Users/irelandmcgill/Tithe/`. The main session is executing Phase A (consequence integrity + accessibility). Your work is fully independent — different files, no overlap.

## Task 1 (C3): Reconcile App Store metadata files

There are **two contradictory App Store metadata files** in the repo:

- `/Users/irelandmcgill/Tithe/AppStoreMetadata.md` — claims $9.99/month, $79.99/year
- `/Users/irelandmcgill/Tithe/docs/app-store-metadata.md` — claims $4.99/month, $39.99/year

**Canonical pricing is $9.99/month, $79.99/year.** This matches the StoreKit configuration in the app and was confirmed by the marketing agent in Wave 1.

### What to do

1. Read both files end-to-end and note every divergence (pricing, feature lists, App Store description copy, keywords, subtitle, what's new).
2. **Decide which file is canonical.** Look at git history for both: `git log --follow <file>` to see which is being actively maintained. Usually the more recently modified one wins.
3. **Merge any unique-but-valuable content** from the secondary file into the canonical one.
4. **Delete the secondary file** (`git rm`).
5. Make sure the canonical file uses **$9.99/month, $79.99/year** everywhere.
6. **Apply the marketing agent's definitive App Store copy** if the file does not already match it (see "Canonical App Store copy" below).

### Canonical App Store copy (from marketing agent Wave 1 output)

- **App name:** Tithe
- **Subtitle:** Attention priced. Stakes set.
- **Promotional text:** A focus app for people who don't need another focus app. Your time has a price now.
- **Keywords:** focus, attention, intention, screen time, habit, mindfulness, presence, deep work, productivity, discipline
- **Primary category:** Productivity
- **Secondary category:** Lifestyle
- **Price:** $9.99/month, $79.99/year (Apple's Tier 10 and Tier 80)
- **Free trial:** 7 days

The full long-form description and "what's new" copy should already exist in the canonical file or in the marketing agent output. If the file is incomplete, leave a clearly-marked TODO comment for the main session — do not invent copy.

### How to verify

After your changes:
- Only one App Store metadata file exists
- The remaining file shows $9.99/$79.99 only
- No conflicting pricing language anywhere in `docs/` or the repo root
- `git grep "4.99" -- "*.md"` returns nothing related to App Store pricing
- `git grep "39.99" -- "*.md"` returns nothing related to App Store pricing

## Task 2 (C4): Fix the AuditQuestionBank streak contradiction

**File:** `/Users/irelandmcgill/Tithe/Tithe/Models/AuditQuestionBank.swift`

### The problem

Tithe's Algorithm Audit is a quiz that helps users notice the psychological mechanics of the apps they're using. One question critiques **Snapchat's streak mechanic** — "Snapchat counts your streak. Why?" or similar framing, asking the user to recognize streak mechanics as engagement manipulation.

Meanwhile, Tithe's Dashboard has its own consecutive-day streak counter. This is a **direct philosophical contradiction**: the app accuses Snapchat of streak manipulation while running the same mechanic.

The main session will replace the dashboard streak with a 30-day density metric in Phase C2 ("N of 30 days"). But the audit question still needs to be reviewed independently because:

1. The Snapchat question itself is fine if Tithe drops its own streak — no rewrite needed there
2. But the question's **commitment options** (the actions users can commit to after the question) may reference streak behavior in a way that no longer fits
3. There may be other questions in the bank that incidentally praise or rely on streak language

### What to do

1. Read `AuditQuestionBank.swift` end-to-end.
2. Find every question that mentions streaks, consecutive days, "in a row", "kept your streak", or similar.
3. For the Snapchat-specific streak question: leave it as-is. The critique is correct.
4. For any **commitment options** that include language like "Don't break the streak" or "Keep my streak alive": rewrite them to use density / intention language instead. Example:
   - Before: "Don't break my streak this week"
   - After: "Stay deliberate this week" or "Notice when I'm reaching reflexively"
5. For any questions in the bank that incidentally celebrate streaks in their phrasing: rephrase to remove streak language without changing the question's intent.
6. Do NOT add new questions or change question intent — you're cleaning up incidental streak language only.

### Brand voice constraints (CRITICAL)

Tithe's voice is observational, factual, quietly authoritative.

- **No em dashes**
- **No exclamation points**
- **No emoji**
- **No bold inside copy** (italics only for emphasis)
- **No motivational cliches** ("You got this", "Keep going", "Crush your goals")
- **No coaching tone** — the app notices, it does not coach
- Sentences are short, declarative
- Lowercase preferred for non-proper nouns in question copy

If a rewrite would introduce any of these, reframe instead.

### How to verify

After your changes:
- `git grep -i "streak" Tithe/Models/AuditQuestionBank.swift` shows only the Snapchat critique question and nothing else
- Build still passes: `xcodebuild -project Tithe.xcodeproj -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build`

## What you must NOT do

- Do not touch any file outside `/Users/irelandmcgill/Tithe/AppStoreMetadata.md`, `/Users/irelandmcgill/Tithe/docs/app-store-metadata.md`, and `/Users/irelandmcgill/Tithe/Tithe/Models/AuditQuestionBank.swift`.
- Do not implement the dashboard streak removal — that's the main session's Phase C2 work.
- Do not modify CopyBank.swift or any other copy files.
- Do not push to the remote. Commit only.

## Deliverables

Two separate commits:

```
docs: reconcile App Store metadata to single canonical file ($9.99/$79.99)

Consolidated two conflicting metadata files. Deleted the secondary copy
with outdated $4.99/$39.99 pricing. Applied marketing agent's definitive
copy (subtitle, keywords, description).
```

```
fix(audit): remove incidental streak language from commitment options

The Algorithm Audit critiques Snapchat's streak mechanic. Several
commitment options used streak phrasing themselves. Rewrote to use
intention/density language consistent with the audit's framing.

Pairs with the upcoming dashboard streak->density migration in Phase C2.
```

Branch off `main` at the current HEAD (`c511502`). Do not push.

## When you're done

Report back with:
1. Which file became canonical and why
2. Number of commitment options rewritten and a sample before/after
3. Any decisions you made that the main session should know about

Begin now.
