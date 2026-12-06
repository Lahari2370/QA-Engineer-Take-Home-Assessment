const { test, expect } = require('@playwright/test');

/**
 * UI automation suite for https://automationintesting.online/ (Shady Meadows B&B demo).
 * Locators and success messages below were confirmed by inspecting the live site
 * before writing these tests (see README.md "How this was verified").
 */

function formatDate(date) {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');

  return `${year}-${month}-${day}`;
}

test.describe('Room listing', () => {
  test('displays each room type with its name and nightly price', async ({ page }) => {
    await page.goto('/');

    const expectedRooms = [
      { name: 'Single', price: '£100' },
      { name: 'Double', price: '£150' },
      { name: 'Suite', price: '£225' },
    ];

    for (const room of expectedRooms) {
      const card = page.locator('.room-card').filter({
        has: page.getByRole('heading', { level: 5, name: room.name, exact: true }),
      });

      await expect(card).toBeVisible();
      await expect(card.getByRole('heading', { level: 5, name: room.name, exact: true })).toBeVisible();
      await expect(card).toContainText(`${room.price}`);
      await expect(card).toContainText('per night');
      await expect(card.getByRole('link', { name: 'Book now' })).toBeVisible();
    }
  });
});

test.describe('Contact form', () => {
  test('submits valid unique details and shows the confirmation message', async ({ page }) => {
    await page.goto('/');

    const stamp = Date.now();
    const fullName = `Jordan QA Tester ${stamp}`;
    const subject = `Automated test enquiry ${stamp}`;

    await page.getByLabel('Name').fill(fullName);
    await page.getByLabel('Email').fill(`jordan.qa.${stamp}@example.com`);
    await page.getByLabel('Phone').fill('01234567890');
    await page.getByLabel('Subject').fill(subject);
    // Note: the live site's "Message" <label> has for="message", but the textarea's real
    // id is "description" (confirmed by inspecting the DOM), so getByLabel('Message') cannot
    // find it. Falling back to the field's data-testid until that label/id mismatch is fixed.
    await page.getByTestId('ContactDescription').fill(
      'This is an automated Playwright test message with enough length to pass any validation.'
    );

    await page.getByRole('button', { name: 'Submit' }).click();

    await expect(
      page.getByRole('heading', { name: `Thanks for getting in touch ${fullName}!` })
    ).toBeVisible();
    await expect(page.getByText(subject, { exact: true })).toBeVisible();
  });
});

test.describe('Room booking', () => {
  test('books a room for valid future dates and shows the booking confirmation', async ({ page }) => {
    // The home page date picker is a third-party React widget whose popup/month-navigation
    // behaviour is not something this suite should depend on for a stable future date.
    // Instead we reuse the site's own, observed navigation contract: its "Book now" links
    // point to /reservation/{id}?checkin=YYYY-MM-DD&checkout=YYYY-MM-DD. We build that same
    // URL with genuinely future dates, which is how the app itself navigates to this page.
    //
    // Known site limitation (found while writing this test): booking the SAME room for the
    // SAME dates twice returns HTTP 409 from /ui-api/booking, and the React app does not
    // handle that response - it crashes to a generic "This page couldn't load" error screen
    // instead of showing a friendly message. See README.md "Known limitation" for details.
    // Since this public demo keeps bookings made by anyone, including earlier runs of this
    // suite, we pick a random room and a wide, randomized future date range on every run so
    // the happy path under test does not collide with previously created bookings.
    const rooms = [
      { id: 1, name: 'Single Room' },
      { id: 2, name: 'Double Room' },
      { id: 3, name: 'Suite Room' },
    ];
    const room = rooms[Math.floor(Math.random() * rooms.length)];

    const checkIn = new Date();
    checkIn.setDate(checkIn.getDate() + 30 + Math.floor(Math.random() * 1000));
    const checkOut = new Date(checkIn);
    checkOut.setDate(checkOut.getDate() + 2);

    const checkInStr = formatDate(checkIn);
    const checkOutStr = formatDate(checkOut);

    await page.goto(`/reservation/${room.id}?checkin=${checkInStr}&checkout=${checkOutStr}`);

    await expect(page.getByRole('heading', { name: room.name, exact: true })).toBeVisible();

    await page.getByRole('button', { name: 'Reserve Now' }).click();

    const stamp = Date.now();
    await page.getByLabel('Firstname').fill('Jordan');
    await page.getByLabel('Lastname').fill(`Tester${stamp}`);
    await page.getByLabel('Email').fill(`jordan.tester.${stamp}@example.com`);
    await page.getByLabel('Phone').fill('01234567890');

    await page.getByRole('button', { name: 'Reserve Now' }).click();

    await expect(page.getByRole('heading', { name: 'Booking Confirmed' })).toBeVisible();
    await expect(page.getByText(`${checkInStr} - ${checkOutStr}`)).toBeVisible();
  });
});
