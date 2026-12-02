# PocketPantry – Simple Project Plan

**Student:** Fares Maady · **ID:** 202300360 · **Framework:** Flutter 3.47.0
**Deadline:** Thursday 03/12/2026, 9:30 AM (nothing pushed after that counts)

---

## 1. My 3 rules (from ID 202300360)

| Rule | How I got it | My value |
|---|---|---|
| A. Soon threshold | Last digit = **0** → table says 0 or 5 → | **2 days** |
| B. Sort order | Second-to-last digit = **6** → even → | **By expiry date** (fewest days left first; same days → A–Z by name) |
| C. Extra field | 2+0+2+3+0+0+3+6+0 = **16**, 16 ÷ 3 = 5 remainder **1** → | **Storage location** (Fridge / Freezer / Pantry, picked from a dropdown) |

> Check these on the submission page after signing in. If they differ, use the page's rules.

**Status rule with my threshold (2):**
- `daysLeft < 0` → **Expired** (red)
- `daysLeft` 0, 1 or 2 → **Soon** (orange)
- `daysLeft` ≥ 3 → **OK** (green)

---

## 2. Design: Figma or not?

**Skip Figma.** It is not required, and it adds work without adding points.

- The app has only 3 simple screens, and Flutter's built-in Material widgets (`ListTile`, `TextFormField`, `DropdownButtonFormField`, `AlertDialog`) already look clean.
- You design *in code*: Flutter hot reload shows every change in about a second, so that is faster than drawing it first.
- If you want a sketch, 5 minutes on paper is enough (see the screen sketches below).

---

## 3. The app in one picture

```
 ┌──────────────── List Screen ────────────────┐
 │ PocketPantry (3)                            │
 │ Milk     [Expired]  2 days ago    Fridge    │──tap──►  Detail Screen
 │ Bread    [Soon]     today         Pantry    │            name, date, status,
 │ Peas     [OK]       in 10 days    Freezer   │            storage, barcode
 │                                    (+)      │            [Edit] [Delete]
 └─────────────────────────────────────┬───────┘               │       │
                                       │ (+)                    │       └─► "Delete Milk?" [Cancel] [Delete]
                                       ▼                        ▼
                               Add / Edit Screen  ◄─────────────┘
                               Barcode [______] [Look up]
                               Name    [______]  (required, ≤ 40)
                               Expiry  [pick date] (not in past when adding)
                               Storage [Fridge ▼]
                               [Save]
```

---

## 4. Packages (only 2 extra)

| Package | Why |
|---|---|
| `shared_preferences` | Save the item list on the phone (as a JSON string) |
| `http` | Call the Open Food Facts barcode API |

Everything else comes with Flutter (date picker, dialogs, forms, tests).
State management: plain **`setState`**. No Provider, Riverpod or Bloc, to keep it simple and easy to explain.

---

## 5. File structure

```
lib/
  main.dart                  // starts the app, opens ListScreen
  models/item.dart           // Item class + toJson/fromJson
  logic/rules.dart           // daysLeft, status, daysText, sortItems, threshold = 2
  services/storage.dart      // load/save list with shared_preferences
  services/barcode_api.dart  // lookUp(barcode) → name / not found / no connection
  screens/list_screen.dart
  screens/form_screen.dart   // used for both Add and Edit
  screens/detail_screen.dart
test/
  rules_test.dart            // status + sort tests
README.md
```

**Main idea:** all the rules live in `rules.dart` as plain functions with no widgets. That makes them easy to test and easy to explain in Part 2.

---

## 6. Key pieces of logic (what you must understand)

**Item model**: `id`, `name`, `expiry` (DateTime), `storage` (String: Fridge/Freezer/Pantry), `barcode` (optional).

**daysLeft** (calendar days only, ignore the hours):
```dart
int daysLeft(DateTime expiry, DateTime today) {
  final e = DateTime.utc(expiry.year, expiry.month, expiry.day);
  final t = DateTime.utc(today.year, today.month, today.day);
  return e.difference(t).inDays;
}
```
(Using UTC dates avoids daylight-saving bugs.)

**status**: `< 0` → Expired, `<= 2` → Soon, else OK.

**daysText**: `0` → "today", `1` → "in 1 day", `5` → "in 5 days", `-1` → "1 day ago", `-3` → "3 days ago".

**sort (by expiry)**: compare daysLeft first; if equal, compare names A–Z (lowercase).

**Barcode lookup**:
- GET `https://world.openfoodfacts.org/api/v2/product/<barcode>.json?fields=product_name`
- `status == 1` and the name is not empty → fill the name field
- `status == 0` or empty name → show **"Product not found"**
- exception or timeout → show **"No connection, try again"**
- While loading: `CircularProgressIndicator` and the button is disabled (`onPressed: null`)
- Test barcode: `3017624010701` (Nutella)

**Persistence**: on every add, edit or delete → convert the list to JSON → `prefs.setString('items', json)`. On app start → read it back.

---

## 7. Tests (at least 4, aim for 6)

`test/rules_test.dart`:
1. daysLeft = **-1** → Expired
2. daysLeft = **0** → Soon
3. daysLeft = **2** (threshold) → Soon
4. daysLeft = **3** (threshold + 1) → OK
5. Sort: fewer days left comes first
6. Sort tie-break: same days left → A–Z by name (e.g. "Apple" before "Banana")

Run with: `flutter test`

---

## 8. Step-by-step with commits (at least 5, spread over time)

| # | Step | Commit message |
|---|---|---|
| 1 | `flutter create .`, add `http` + `shared_preferences`, README with my rules | `Create Flutter project and add rules to README` |
| 2 | `item.dart` + `rules.dart` + `rules_test.dart` (tests pass) | `Add item model, status/sort rules and tests` |
| 3 | List screen + Add form with validation + date picker + storage dropdown | `Add list screen and add form with validation` |
| 4 | Save/load with shared_preferences | `Save items on the phone with shared_preferences` |
| 5 | Barcode lookup (loading, not found, no connection) | `Add barcode lookup with Open Food Facts` |
| 6 | Detail screen + Edit + Delete dialog | `Add detail screen with edit and delete` |
| 7 | Screenshots + finish README + build APK | `Finish README with screenshots` |

Push to GitHub after each commit. **The repo must be public.**

---

## 9. Final deliverables checklist

- [ ] Public GitHub repo, at least 5 commits with clear messages
- [ ] README: name + ID, 3 rules + how I got them, why Flutter, how to run, how to test, screenshot of each screen, one improvement idea
- [ ] All tests pass (`flutter test`)
- [ ] APK: `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` → Google Drive, share as "anyone with the link"
- [ ] Screen recording (≤ 3 min) showing: add with validation errors → barcode found + not found → list with all 3 statuses (sorted) → edit → delete with dialog → close and reopen the app, items still there. Upload to Drive or unlisted YouTube.
- [ ] Submit the 3 links at https://gin528-final-fall-2026.netlify.app/submit.html before 9:30 AM
- [ ] Do **not** push after 9:30 AM

---

## 10. Why Flutter (for the README)

One codebase for Android and iOS, hot reload for fast UI work, built-in Material widgets (date picker, dialogs, form validation), easy APK build, and built-in unit testing with `flutter test`.

## 11. One improvement idea (for the README)

Local notifications to remind the user one day before an item expires, or a search bar to filter the list.

## 12. Tips for the recording (so all 3 statuses show)

The add form blocks past dates, so to get an **Expired** item: add an item with today's date, then **edit** it to a past date (editing allows past dates), or temporarily change the phone's date. Have ready: one item expiring today or tomorrow (Soon) and one in 10 days (OK).
