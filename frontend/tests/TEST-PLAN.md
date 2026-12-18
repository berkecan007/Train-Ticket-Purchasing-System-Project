# Frontend Test Plan and Execution Record

**Environment:** Chromium headless browser, desktop viewport 1440 × 1000; responsive check at 390 × 844. The HTML, CSS, and JavaScript source files were loaded together in a browser test harness. **Test scope:** frontend prototype only; no API, PostgreSQL, payment, or production reservation service was connected.

| Test ID | Test scenario | Input / precondition | Expected result | Actual result | Status |
|---|---|---|---|---|---|
| UI-01 | Empty search form | No stations/date selected | Validation message; remain on search | Required-field message displayed | PASS |
| UI-02 | Identical stations | Origin and destination both Gaziantep | Validation message; no results | “Departure and arrival stations must be different.” | PASS |
| UI-03 | Successful journey search | Gaziantep–Adana; valid date | Sample journeys displayed | 3 journey cards displayed | PASS |
| UI-04 | Wagon selection | Select first journey, then Economy 1 | Wagon selected; continue enabled | Economy 1 selected; continue enabled | PASS |
| UI-05 | Occupied seat protection | Gaziantep–Adana; sample seat 1A reserved on [1,4) | Occupied seat cannot be selected | Seat 1A rendered disabled | PASS |
| UI-06 | Available seat selection | Select available seat 5A | Seat receives selected state | Seat 5A received `selected` state | PASS |
| UI-07 | Seat deselection | Click selected seat 5A again | Seat returns to available state | Selected state removed | PASS |
| UI-08 | Missing passenger information | Submit empty passenger form | Validation message; no progression | Required-field message displayed | PASS |
| UI-09 | Booking summary accuracy | Alex Morgan; sample journey; Economy 1; seat 5A | Summary matches all selected values | Passenger, route, wagon, seat and fare shown correctly | PASS |
| UI-10 | Confirmation | Confirm completed sample summary | Local reference displayed; no real booking | Reference generated in `RAIL-XXXXXX` format | PASS |
| UI-11 | Navigation | Select “Start a new search” from confirmation | Return to search screen | Search screen displayed | PASS |
| UI-12 | Segment boundary reuse | Seat 1A interval [1,4); search Adana–Tarsus [4,5) | Seat is available because intervals meet only at boundary | Seat 1A was enabled | PASS |
| UI-13 | Responsive layout | Viewport 390 × 844 | No horizontal page overflow | `scrollWidth` did not exceed `clientWidth` | PASS |
| UI-14 | Business wagon seat layout | Select Business 1 | Display 10 seats in five rows of A–B | 10 seats rendered | PASS |
| UI-15 | Past travel date | Gaziantep–Adana; yesterday | Validation message; no results | Past-date message displayed | PASS |
| UI-16 | Seat kept after going back | Select 5A, continue, return to seat map | 5A still selected | “Seat 5A” shown | PASS |
| UI-17 | Return direction | Gaziantep–Adana selected; click swap | Adana → Gaziantep search shows 3 journeys | Stations swapped; 3 journey cards | PASS |
| UI-18 | Server mode matches `docs/api.md` | Mock backend with api.md-shaped JSON; Gaziantep–Adana; Economy 1; seat 5A | Requests use api.md field names; 1A disabled; reference `RAIL-000101`; arrival shown as not yet available | All requests and the booking body matched | PASS |

## Interpretation and limitations
All 18 checks above were executed against the frontend prototype and passed in the stated browser environment. These checks ran in sample-data mode (no backend). UI-18 checks the request and response format against `docs/api.md` with a mocked backend. The real backend and PostgreSQL were not covered. They do not verify PostgreSQL constraints, server-side segment conflict handling, concurrent purchases, dynamic pricing calculations, payment processing, or real reservation persistence. Those require integration and separate backend tests.
