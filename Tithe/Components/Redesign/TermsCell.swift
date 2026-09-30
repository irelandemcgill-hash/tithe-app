import Foundation

// MARK: - TermsCell
//
// A `commitReview` terms row. `Identifiable` so the cell list can be a plain
// `ForEach` over the table rather than an index dance.
//
// Moved out of `ScreenFixtures` by the Release-compile boundary work
// (integration plan Part 1, Task 1): `ScreenFixtures` is `#if DEBUG` in its
// entirety, so a nested TYPE of it cannot appear in a screen's parameter
// signature (`CommitReviewScreen.cells`) without taking that screen out of the
// Release build with it. The fields are the fixture's own, unchanged —
// `ScreenFixtures.commitReviewCells` now returns `[TermsCell]` and remains the
// only place the calibration values live.
struct TermsCell: Identifiable, Equatable {
    let key: String
    let value: String
    /// S3 (step 3, Task 5): the board draws a figure (an app count, an amount, a goal) at Bold 30
    /// on one line, and text (a time range, a destination) at Bold 22, wrapping.
    var isFigure: Bool = false
    /// S3: the 3px red edge, on the shielded cell only (the shield and its schedule).
    var marksShield: Bool = false
    var id: String { key }
}
