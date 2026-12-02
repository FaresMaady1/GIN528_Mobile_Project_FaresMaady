# PocketPantry

**Name:** Fares Maady
**Student ID:** 202300360
**Course:** GIN528 – Mobile Programming, Final Exam Part 1

PocketPantry lets a student record the food they have at home and shows what expires soon, so they use it in time.

## My three rules (from my student ID 202300360)

| Rule | How I got it from my ID | My value |
|---|---|---|
| A. Soon threshold | The last digit is **0**. The table maps 0 or 5 to 2 days. | **2 days** |
| B. Sort order | The second-to-last digit is **6**, which is even. | **By expiry date**: fewest days left first; same days left → A–Z by name |
| C. Extra field | 2+0+2+3+0+0+3+6+0 = **16**. 16 ÷ 3 = 5 remainder **1**. | **Storage location**: Fridge, Freezer or Pantry, chosen from a list |

Status rule with my threshold:

- `daysLeft < 0` → **Expired** (red)
- `0 ≤ daysLeft ≤ 2` → **Soon** (orange)
- `daysLeft > 2` → **OK** (green)

`daysLeft` = expiry date minus today, in calendar days (the time of day is ignored).

## Framework: Flutter (3.47.0)

I chose Flutter because:

- One codebase runs on both Android and iOS.
- Hot reload shows UI changes in about a second, which is fast for building screens.
- Material widgets give me forms with validation, a date picker, dropdowns and dialogs for free.
- `flutter test` runs unit tests with no extra setup, and `flutter build apk` makes the APK.

Extra packages (only two):

| Package | Used for |
|---|---|
| `shared_preferences` | Saving the item list on the phone as a JSON string |
| `http` | Calling the Open Food Facts barcode web service |

State is kept with plain `setState`.

## Features

- **List screen**: title `PocketPantry (N)`, each row shows the name, the status label (Expired red / Soon orange / OK green), the days text ("in 3 days", "today", "2 days ago") and the storage location. Sorted by expiry date (tie → A–Z). Shows *Your pantry is empty* when there are no items. The **+** button opens the add screen.
- **Add / Edit screen**: name (required, max 40 characters), expiry date from a date picker (cannot be in the past when adding), storage location from a list (Fridge, Freezer, Pantry). Each invalid field shows its own error message and nothing is saved until the form is valid.
- **Barcode lookup**: optional barcode field + **Look up** button. Calls `https://world.openfoodfacts.org/api/v2/product/<barcode>.json?fields=product_name` and fills the name. Shows a progress indicator and disables the button while waiting. Shows *Product not found* or *No connection, try again*. Test barcode: `3017624010701` (Nutella).
- **Detail screen**: all fields, an **Edit** button and a **Delete** button. Delete asks *Delete &lt;name&gt;?* with Cancel and Delete.
- **Persistence**: items are saved with `shared_preferences` and are still there after the app is restarted.

## Project structure

```
lib/
  main.dart                  App entry point, opens the list screen
  models/item.dart           Item class + JSON conversion + storage locations
  logic/rules.dart           My rules: threshold, daysLeft, status, days text, sort
  services/storage.dart      Save / load items with shared_preferences
  services/barcode_api.dart  Open Food Facts lookup (found / not found / no connection)
  screens/list_screen.dart   List screen
  screens/form_screen.dart   Add / Edit form
  screens/detail_screen.dart Detail screen with Edit and Delete
  widgets/status_label.dart  Colored status label
test/
  rules_test.dart            Status rule and sort rule tests
```

All the rules are plain functions in `lib/logic/rules.dart`, with no widgets, so they can be tested directly.

## How to run the app

Requirements: Flutter 3.47.0 and an Android emulator or phone (or iOS simulator on a Mac).

```bash
flutter pub get
flutter run
```

To build the Android APK:

```bash
flutter build apk --release
```

The APK is created at `build/app/outputs/flutter-apk/app-release.apk`.

## How to run the tests

```bash
flutter test
```

The tests in `test/rules_test.dart` check:

- Status rule: −1 → Expired, 0 → Soon, 2 (my threshold) → Soon, 3 (threshold + 1) → OK
- `daysLeft` ignores the time of day
- Days text: "today", "in 1 day", "in 3 days", "1 day ago", "2 days ago"
- Sort rule: fewest days left first
- Sort tie-break: same days left → A–Z by name

## Screenshots

| List | Add / Edit (with errors) | Barcode lookup | Detail | Delete dialog |
|---|---|---|---|---|
| ![List](screenshots/list.png) | ![Form](screenshots/form.png) | ![Lookup](screenshots/lookup.png) | ![Detail](screenshots/detail.png) | ![Delete](screenshots/delete.png) |

## One thing I would improve

I would add local notifications that remind the user one day before an item expires, so they don't have to open the app to see what is about to expire.
