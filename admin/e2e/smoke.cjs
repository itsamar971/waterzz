// End-to-end check of the dashboard in mock mode. Run: node e2e/smoke.mjs (dev server must be on BASE_URL).
const { chromium } = require('playwright')

const BASE = process.env.BASE_URL ?? 'http://localhost:5173'
;(async () => { const browser = await chromium.launch()
const page = await browser.newPage()
const errors = []
page.on('pageerror', (e) => errors.push(e.message))
page.on('console', (m) => m.type() === 'error' && errors.push(m.text()))

const check = async (cond, msg) => {
  if (!cond) throw new Error('FAILED: ' + msg)
  console.log('ok -', msg)
}

await page.goto(BASE)
await page.getByRole('button', { name: 'Continue with Google' }).waitFor()
await check(true, 'login page shows Google sign-in')

await page.getByRole('button', { name: 'Continue with Google' }).click()
await page.getByRole('heading', { name: 'Overview' }).waitFor()
await check(true, 'sign-in opens the Overview page')

for (const [link, heading] of [
  ['Bookings', 'Bookings'], ['Tankers', 'Tankers'], ['Live map', 'Live map'], ['Users', 'Users'], ['Reports', 'Reports'], ['Overview', 'Overview'],
]) {
  await page.getByRole('link', { name: link, exact: true }).click()
  await page.getByRole('heading', { name: heading }).waitFor()
  await check(true, `navigate to ${heading}`)
}

// Bookings: change a pending booking to accepted.
await page.getByRole('link', { name: 'Bookings', exact: true }).click()
const firstRow = page.locator('tbody tr').first()
await firstRow.locator('select').selectOption('accepted')
await page.waitForTimeout(300)
await check((await firstRow.textContent())?.includes('accepted'), 'booking status changes to accepted')

// Bookings: filter by status.
await page.getByRole('combobox').first().selectOption('delivered')
await page.waitForTimeout(200)
const delivered = await page.locator('tbody tr').count()
await check(delivered === 2, `status filter shows 2 delivered bookings (got ${delivered})`)

// Tankers: add a tanker.
await page.getByRole('link', { name: 'Tankers', exact: true }).click()
await page.getByPlaceholder('Name').fill('Tanker Delta')
await page.getByPlaceholder('Registration no.').fill('KA-04-GH-0001')
await page.getByPlaceholder('Capacity (L)').fill('8000')
await page.getByPlaceholder('Price per litre').fill('2.75')
await page.getByRole('button', { name: 'Add tanker' }).click()
await page.getByText('Tanker Delta').waitFor()
await check(true, 'add tanker shows it in the list')

// Live map: select a tanker.
await page.getByRole('link', { name: 'Live map', exact: true }).click()
await page.getByRole('img', { name: 'Tanker positions' }).waitFor()
await check(true, 'live map renders tanker positions')

// Users: block a user.
await page.getByRole('link', { name: 'Users', exact: true }).click()
const blockedRow = page.locator('tbody tr', { hasText: 'anita@waterzz.test' })
await blockedRow.getByRole('button', { name: 'Block' }).click()
await check((await blockedRow.textContent())?.includes('Unblock'), 'admin can block a user')
await blockedRow.getByRole('button', { name: 'Unblock' }).click()

// Reports: export button exists.
await page.getByRole('link', { name: 'Reports', exact: true }).click()
await page.getByRole('button', { name: /Export delivered/ }).waitFor()
await check(true, 'reports export button visible')

// Logout.
await page.getByRole('button', { name: 'Sign out' }).click()
await page.getByRole('button', { name: 'Continue with Google' }).waitFor()
await check(true, 'sign out returns to login')

await page.screenshot({ path: '/home/user/waterzz/admin/e2e/login.png' })
await browser.close()
if (errors.length) { console.log('Console/page errors:', errors); process.exit(1) }
console.log('ADMIN E2E PASSED')
})().catch((e) => { console.error(e.message); process.exit(1) })
