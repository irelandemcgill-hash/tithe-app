# The shield's logo — one-line fix plan (2026-09-17)

**Founder instruction, verbatim:** "fix the shield logo now" (device pass, build 29, finding F-14).

**Defect (verified):** `ShieldConfigurationProvider.swift:148` asks for `UIImage(named: "TitheLogo")`. The extension's own `ShieldConfigExtension/Assets.xcassets/TitheLogo.imageset/Contents.json` lists three slots with no filename, so the lookup returns nil and iOS draws its hourglass. The built `.appex` carries no `Assets.car`.

**Change (resources only, no Swift):**
- `ShieldConfigExtension/Assets.xcassets/TitheLogo.imageset/`: copy `tithe-wordmark-cream.png` from the app's imageset and a `Contents.json` naming it at 1x. Rendering intent `original`, not `template`: the shield draws the icon as given, and the cream wordmark is designed for the dark ground.
- **Pin:** `ShieldCopyTests.test_theShieldLogoImagesetIsNotEmpty` reads the extension imageset's `Contents.json` from source, asserts at least one `filename`, and that the file exists beside it. **Mutant:** blank the filename → the pin fails by name.
- **Proof:** build the extension for the simulator and confirm `Assets.car` is present inside `ShieldConfigExtension.appex`; the founder's device rebuild is the picture.

**Out of scope:** the icon's size and placement (Apple's), the strings (P-17, P-25), FD-98's brief.
