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
