# UI Automation Suite — automationintesting.online

A small Playwright (JavaScript) suite covering 3 UI flows on the live demo site
https://automationintesting.online/ ("Shady Meadows B&B"). This complements the
manual testing, Postman API collection, SQL validation and bug report already
produced for this assessment — API scenarios are intentionally **not**
duplicated here.

## Files

- `test.spec.js` — the 3 tests
- `playwright.config.js` — base URL, reporters, Chromium project
- `package.json` — `@playwright/test` dependency and npm scripts

## Setup

```bash
npm install
npx playwright install chromium   # only needed once, if browsers aren't cached yet
```

## Run

```bash
npx playwright test
# or
npm test
```

Run headed (watch it in a real browser window):

```bash
npm run test:headed
```

View the HTML report after a run:

```bash
npx playwright show-report
```

All 3 tests were executed locally against the live site multiple times before
delivery and passed consistently (9/9 across 3 full consecutive runs).

## How this was verified

Before writing any test, the live site was inspected with a throwaway Playwright
script (DOM dump, network responses) to confirm real selectors and real success
messages — nothing below was invented or assumed:

- Room cards use class `.room-card`, with the room name as an `<h5>` and the
  price shown as e.g. `£100 per night`.
- The contact form fields are correctly wired to their `<label for>` elements,
  **except** the Message field (see "Known limitation" below).
- Submitting the contact form calls `POST /ui-api/message` (200) and replaces
  the form with a heading: `Thanks for getting in touch {Name}!`
- "Book now" → "Reserve Now" reveals a guest-details form
  (Firstname/Lastname/Email/Phone, labelled via `aria-label`). Submitting calls
  `POST /ui-api/booking` (201) and shows a `Booking Confirmed` heading with the
  exact date range.
- The site occasionally swaps its own brand copy between "Shady Meadows B&B"
  and "Shady Meadows Retreat" between page loads. No assertion in this suite
  relies on that text, since it isn't stable.

## The 3 tests

1. **Room listing — `Room listing › displays each room type with its name and nightly price`**
   Loads the homepage and, for each of the 3 real rooms (Single £100, Double
   £150, Suite £225), asserts the room card shows the correct name, the correct
   price, the "per night" label, and a working "Book now" link. Read-only,
   no data is created.

2. **Contact form — `Contact form › submits valid unique details and shows the confirmation message`**
   Fills the contact form with unique data (timestamped name/email/subject) and
   submits it, then asserts the real confirmation heading
   (`Thanks for getting in touch {Name}!`) and the submitted subject are shown.
   Uses `getByLabel` for Name/Email/Phone/Subject; uses the field's
   `data-testid` for Message (see limitation below).

3. **Room booking — `Room booking › books a room for valid future dates and shows the booking confirmation`**
   Picks a random room and a random future date range (30–1030 days out),
   navigates straight to that room's reservation page, opens the guest-details
   form, fills it with unique guest data, submits, and asserts the
   `Booking Confirmed` heading with the exact check-in/check-out dates. See
   below for why the dates/room are randomized rather than fixed.

## Known limitations found while building this suite

These are new findings from building the automation (in addition to what's
already in the separate bug report) — flagging them here rather than writing
a test that would quietly dodge or hide them:

- **Mismatched label on the contact form's Message field.** The live DOM has
  `<label for="message">Message</label>` but the actual textarea's `id` is
  `description`, so `page.getByLabel('Message')` cannot find it (every other
  contact field is correctly wired). The test uses
  `getByTestId('ContactDescription')` for that one field instead. Worth fixing
  the `for`/`id` mismatch for real users on assistive technology, not just for
  automation.

- **Double-booking a room for the same dates crashes the page instead of
  showing an error.** Reproduced directly: booking the same room for the same
  check-in/check-out twice in a row returns `HTTP 409` from
  `POST /ui-api/booking`, but the React app doesn't handle that response — it
  throws a client-side error (`Cannot read properties of undefined (reading
  'length')`) and the page falls back to a generic Next.js
  "This page couldn't load" screen, with no indication to the user of what
  went wrong or how to pick different dates.
  This is why the booking test randomizes the room and uses a wide random
  future date range on every run: this is a **public, shared demo site** that
  retains every booking ever created against it (including by earlier runs of
  this very suite), and the UI gives no way to see which dates are already
  taken before submitting. Randomizing avoids tripping this specific known bug
  so the test reliably exercises the booking flow itself, rather than
  reporting the same conflict-handling bug on every run under a different
  name. The booking flow is otherwise stable — no false passing test was
  written to mask it.

## What's intentionally not covered here

- API behaviour — already covered by the Postman collection.
- The homepage's "Check Availability" date-picker widget — it's a third-party
  React date picker; this suite reaches the reservation page the same way the
  site's own "Book now" links do (`/reservation/{id}?checkin=...&checkout=...`),
  which avoids flaky month-navigation UI interaction while still testing a real
  app-supported flow.
