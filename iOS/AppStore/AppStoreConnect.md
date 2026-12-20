# Indoor Softball – App Store Connect & TestFlight

## Identity

| Item | Value |
|---|---|
| Publisher / seller | NetTek Ltd |
| Team ID | BWY5VL5Y24 |
| iOS bundle ID | `uk.nettek.IndoorSoftball` |
| watchOS bundle ID | `uk.nettek.IndoorSoftball.watchkitapp` |
| SKU | `uk.nettek.indoorsoftball` |
| Version / build | 1.0 (5) is next. Builds 1–4 have been uploaded; build 4 (teams, location, results document and Share results) was uploaded on 9 Nov 2026. The project always holds the next unused build number, so bump it straight after each confirmed upload. The iPhone and Watch apps must have the same build number. |
| Copyright | © 2026 NetTek Ltd |
| Primary category | Sports |
| Secondary category | Utilities |
| Age rating | 4+ (answer "None" to every content question) |
| Price | Free |
| Devices | iPhone, iPad, Apple Watch (iOS 17+, watchOS 10+) |

## URLs (nettek.uk)

| Item | URL |
|---|---|
| Support URL | https://nettek.uk/indoor-softball/ |
| Marketing URL | https://nettek.uk/indoor-softball/ |
| Privacy Policy URL | https://nettek.uk/indoor-softball/privacy/ |
| Feedback / contact email | support@nettek.uk |

Upload `Website/indoor-softball/` to the web root so both pages resolve before you submit for external TestFlight review. The same URLs and email are in `Shared/Model/AppInfo.swift` (Settings → About in the app).

## App Privacy (App Store Connect → App Privacy)

**Data Not Collected.** The app has no accounts, analytics, ads or network calls. Finished games are saved as text documents on the device, in the Files app under On My iPhone → Indoor Softball. "Share results", which uses the standard share sheet, sends them only when the user chooses, and only to the people or apps the user picks. Apple doesn't count that as collection, because NetTek never receives the data. Games and settings stay on the device; the only transfer is between the user's own iPhone and Apple Watch via WatchConnectivity. `PrivacyInfo.xcprivacy` is in both targets: no tracking, no collected data, no required-reason APIs.

## Export compliance

`ITSAppUsesNonExemptEncryption = NO` is set in both targets, so TestFlight won't ask.

## Name & subtitle

- **Name:** Indoor Softball Scorer. ("Indoor Softball" may already be taken; the home-screen name stays "Indoor Softball".)
- **Subtitle (30):** Timed innings, points scoring

## Promotional text (170)

Score indoor softball the easy way: big timer per half inning and three big buttons – +1, −1 and Home Run – on iPhone, iPad and Apple Watch.

## Description

Indoor Softball Scorer keeps score and time for indoor softball, where half innings are timed and every point counts.

TIMED HALF INNINGS
• Big, colour-coded countdown: green while running, amber near the end, flashing red at TIME
• Haptic and sound alerts, plus notifications if the app is in the background
• After time is up you can still enter the last scores until you start the next half

INDOOR AND OUTDOOR SCORING
• Choose the scoring type when you start a game
• Indoor: +1, −1, HR for a home run off the back wall (+5) and OC for an out by the catcher at home (−2); both values are adjustable
• Outdoor: runs only, with +1 and HR+1, HR+2 and HR+3 for home runs worth 2, 3 or 4 runs
• Live tallies for every half inning, right above the buttons

RESULTS YOU CAN SHARE
• Enter home and away teams and the location for each game
• Every game saved as a simple results document named with the teams, location, date and time
• Share results to Mail, Messages, WhatsApp, AirDrop or Files in one tap
• Find past games in the Files app or in History

CLEAR RESULTS
• A plus and minus tally for every half inning; scores can go negative
• Running score at the end of each inning, final score and winner (−5 beats −10)
• History of finished games, shareable as text

IPHONE, IPAD AND APPLE WATCH
• Score from your wrist with the full Apple Watch app
• Settings and finished games sync between your iPhone and Apple Watch
• Large-screen iPad layout for the scorer's table

No accounts, no ads, no tracking.

## Keywords (100)

softball,indoor,scorer,scoreboard,umpire,timer,innings,points,league,scorekeeper,watch,baseball

## TestFlight

**Beta App Description**
Score keeper and half-inning timer for indoor softball on iPhone, iPad and Apple Watch. +1 / −1 / Home Run scoring with plus, minus and total tallies; each half inning is timed.

**What to Test (build 5)**
- Start a game (Game → New Game), set the team names and check the default settings: Indoor scoring, 2 innings, 5:00 halves, HR +5, OC −2.
- New in build 5: New Game has an Indoor / Outdoor scoring choice. Indoor adds an OC button (out by the catcher at home, −2 by default, set in Settings) next to HR. Outdoor shows +1, HR+1, HR+2 and HR+3 (2, 3 and 4 runs) and a single runs tally. Please test both on iPhone and Watch.
- Build 4: enter the home and away teams and the location at New Game. The time play starts is recorded when the clock is first started. Finished games are saved as text documents named home-away-location-date&time (inning-by-inning plus, minus and total for each team, then the end-game totals) (Files → On My iPhone → Indoor Softball). Share results opens the share sheet with the document attached and its text in the message. History can edit the teams and location and share a game again. Watch games are Away v Home.
- Build 3: the layout is chosen from the screen space (please test iPhone Duo folded/unfolded, iPad mini/11″/13″ and rotation), and the HR row has a fixed height so +1 / −1 are always the biggest buttons.
- Since build 1: the About screen (Settings → About), the larger iPad clock, and the clock stopping at 0:00.
- Start the clock and score with +1, −1 and HR. Check the Plus, Minus and Total tallies and Undo.
- Let the clock run out. You should get the red flashing TIME, haptics and a sound, and you should still be able to enter scores until you tap "Start Bottom 1" on the clock, which locks the half and starts the next clock.
- Lock the phone while the clock runs and check that the 1-minute and TIME notifications arrive.
- Finish the game and check the final screen: each inning's tallies, the end-of-inning scores and the winner. A tie stands as a tie.
- Score a game on the Apple Watch and check that it appears in History on the iPhone. Change a setting on one device and check that it changes on the other.
- On iPad, try portrait and landscape.

**Feedback email:** support@nettek.uk

**Beta App Review contact:** Steve Karmeinsky, NetTek Ltd. No sign-in is needed, so leave the demo account blank.

## Screenshots & icon (`iOS/AppStore/screenshots/`)

The screenshots are real app screens. `iOS/AppStore/capture_screenshots.sh` runs the Debug build in the simulators, using `IS_DEMO` demo data (`Shared/Engine/DemoMode.swift`, DEBUG only), and saves the screens to `iOS/AppStore/captures/`. `python3 iOS/AppStore/compose_screenshots.py` then frames them with the headlines at every size and writes `IndoorSoftball-AppStore-Screenshots.zip`, labelled by device.

For the iPhone Duo, set the pose in Device Hub first. For the inner screen, choose Open, then run `IS_ONLY=duo IS_DUO_POSE=open`. For the outer screen, choose Closed, then run `IS_DUO_POSE=closed`. Rotate until the inner screen is upright. Fonts are bundled in `iOS/AppStore/fonts/`; Inter and Nunito are both SIL OFL.

| App Store Connect slot | Files (upload in order) |
|---|---|
| iPhone 6.9" Display (1320 × 2868) | `iphone69_1_scoring` … `iphone69_6_history` (6) |
| iPhone 6.5" Display (1242 × 2688), optional if 6.9" is supplied | `iphone65_1` … `_6` |
| iPhone 6.3" Display (1206 × 2622) | `iphone63_1` … `_6` |
| iPhone 6.1" Display (1179 × 2556) | `iphone61_1` … `_6` |
| iPhone 886 × 1920 | `iphone_preview_1` … `_6` |
| **iPhone Duo, outer screen** (1398 × 2034) | `duo_outer_1_scoring`, `duo_outer_2_timeup`, `duo_outer_3_result` |
| **iPhone Duo, inner screen** (2007 × 2853) | `duo_inner_1_scoring`, `duo_inner_2_timeup`, `duo_inner_3_result` |
| iPad 13" Display (2064 × 2752) | `ipad13_1_scoring`, `ipad13_2_result`, `ipad13_3_history` |
| Apple Watch (422 × 514, Ultra) | `watch_1_scoring`, `watch_2_timeup`, `watch_3_result` |
| App icon (1024 × 1024, opaque) | `appstore_icon_1024x1024.png`. It's the same picture as the Xcode AppIcon; App Store Connect and TestFlight take the icon from the build, so this copy is for the website or press. |

`make_screenshots.py` (drawn mock screens) is kept only for its shared layout code and `make_promo.py`.

### Product page header & search results (iOS 27 / iPadOS 27)

Upload these in App Store Connect under **Product Page Information → Header and Search Results**. Regenerate them with `python3 iOS/AppStore/make_promo.py`.

| Placement | Size | File |
|---|---|---|
| Product page header (21:9) | 3840 × 1646 | `header_3840x1646.png` |
| Search results (3:2) | 3840 × 2560 (or 1920 × 1280) | `search_3840x2560.png` / `search_1920x1280.png` |
| One image for both (16:9 PNG) | 5244 × 2950 | `universal_5244x2950.png` |

- Use either the dedicated header and search images, or the universal image with **Use header asset in search results** turned on.
- The universal image keeps the headline, phone and Watch inside the area both crops show.
- All the images are opaque PNGs, which Apple requires.
- The artwork is shared with the app's 4+ age rating and is reviewed with the version, so check it in App Store Connect's product page preview before submitting.

### iPhone Duo

- From **April 2027**, every app submission must include iPhone Duo screenshots. Supplying them now also adds the "optimised for iPhone Duo" badge to the product page.
- Duo App Previews (videos) are 886 × 1920 portrait or 1920 × 886 landscape. Apple currently requires that size even though it doesn't match the shape of either Duo screen.
- To get the app full-screen on the Duo, build with **Xcode 27.1 or later** (iOS 27.1 SDK). Apps built with older Xcode run on the Duo at a smaller, fixed size. Test it in the iPhone Duo simulator in Device Hub: fold and unfold the device, and rotate it.
- The app picks its layout from the space available, so it adjusts as soon as the Duo is folded or unfolded:
  - Outer screen: the compact single column.
  - Inner screen: the regular single column, with large +1 / −1 buttons.
  - On its side: two columns.

## Notes for review (App Store Connect → App Review Information)

> No sign-in is required. To try every feature: Game → New Game → Start clock → tap the scoring buttons (Indoor: +1 / −1 / HR / OC; Outdoor: +1 / HR+1 / HR+2 / HR+3) → when time is up, tap Start Bottom 1, and so on → End Game. On the final screen, tap **Share results**. It opens the standard share sheet with the results document. Results files are also visible in Files → On My iPhone → Indoor Softball. Nothing is sent anywhere unless the user chooses to.

## Upload checklist

1. In App Store Connect, create the app record (bundle ID `uk.nettek.IndoorSoftball`, SKU above).
2. In Xcode, select the **IndoorSoftball** scheme and Any iOS Device (arm64), then Product → Archive. The watch app is embedded automatically.
3. In Organizer, go to Distribute App → App Store Connect and **untick "Manage Version and Build Number"**.
4. Once the upload is confirmed, bump `CURRENT_PROJECT_VERSION` in both targets to the next number.
5. Add internal testers. For external testers, fill in the TestFlight test information above and submit for Beta App Review.
