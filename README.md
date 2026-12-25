# Campus Bite

**Skip the Queue. Order Smart. Eat Better.**

A working campus cafeteria application built with **HTML, CSS and vanilla JavaScript**, plus a **Node.js JavaScript server and SQLite database**. Includes separate student and administrator experiences, transactional ordering, live updates, nutrition information and data-driven recommendations.

This is a self-contained hackathon application. The frontend does not require React, TypeScript, a build service, API keys or a Supabase account. The server uses Node's built-in modules; **there are no npm package dependencies to install**.

## Start in three steps

1. Install **Node.js 24 or newer** on your computer, then extract the entire ZIP.
2. Open a terminal in the `Campus-Bite` folder and run:

   ```sh
   npm run admin
   ```

   Enter your own admin email and a password with at least 10 characters. This creates a separate administrator account. The interactive password is visible while typing; use a private terminal.

3. Start the application:

   ```sh
   npm start
   ```

   Open **http://127.0.0.1:3000** in your browser.

On Windows, you can instead double-click `CREATE-ADMIN.cmd`, then `START-WINDOWS.cmd`. Keep the server terminal open while using the website. Stop the server with Ctrl+C.

**Do not open `public/index.html` by double-clicking it.** Accounts, ordering and storage require the included server. VS Code Live Server alone is not sufficient.

There are no shared default login credentials. Create a student through the registration page. Use **Admin access** on the sign-in screen/sidebar for the admin account you created. In a narrow mobile window, open `http://127.0.0.1:3000/#admin-login` directly.

## What works

### Students

- Registration with unique email and student ID, login, logout and persistent secure sessions.
- Categorized, searchable database menu seeded with 32 Indian cafeteria dishes.
- Ingredient/name/category search, search history, natural queries such as `under 300 calories` and `high protein`, dietary and spice filters, price/calorie ranges, rating, availability and preparation filters.
- Sorting by popularity, rating, price, calories, protein, preparation time and newest.
- Food detail dialog with ingredients, allergens, nutrition, reviews, quantity and kitchen instructions.
- Database-backed favourites and cart; quantities, line totals and nutrition recalculate with changes.
- Checkout with server-validated prices, inventory checks, a unique order number, pickup token and QR code.
- Pay at Counter, Cash, or explicitly simulated UPI Demo. No payment gateway or money transfer.
- Automatic order tracking through Placed → Preparing → Ready → Completed, status timestamps and in-app notifications.
- Order history with search/filter/sort, reordering at current prices, and cancellation while still Placed.
- Reviews only for food in the student's own completed orders; review updates supported.
- Nutrition dashboard based on completed orders, seven-day calories/protein and category distribution.
- Ranked recommendations using activity, category affinity, popularity, ratings, price affinity, time of day, preferences, featured and special dishes.
- Budget finder with real available dishes and two-item combinations within the entered budget.
- Editable profile, dietary preferences, dislikes and profile-photo upload.
- Browser voice search when Speech Recognition is available. The browser may require internet and microphone permission for speech recognition; text search always remains available.

### Cafeteria administrators

- A separate role-protected dashboard; authorization is enforced on the server.
- Incoming orders, order search by token/ID/student, filters, sort and a simplified live kitchen view.
- Forward-only status updates; completed/cancelled orders cannot be restarted.
- Food create/edit/delete, category management and display ordering, availability, inventory/unlimited stock, nutrition, preparation time, discounts, featured and special flags.
- Food photo upload with preview; PNG/JPEG/WebP validation and a 2 MB limit.
- Low-stock filtering and notifications when an order takes stock below six.
- Dynamic analytics from actual orders: daily completed-order revenue, order volume, popular dishes, category sales, status distribution, hourly volume, repeat customers and preparation time.
- Review moderation with automatic recalculation of visible ratings.
- Cafeteria open/closed setting, notice and preparation capacity used in queue estimates.
- Password-reset request list, with a private administrator-assisted recovery workflow.

## Database and sample data

The first run creates `data/campus-bite.sqlite`, its schema and **32 menu records across 14 categories**. No demo students, orders, ratings or revenue are preloaded. Analytics start empty and reflect orders you create.

Prices and approximate nutrition are **sample cafeteria data for demonstration**, not verified measurements or medical guidance. Replace them with your cafeteria's actual data before real use. Confirm allergens with staff. The hero photo is AI-generated illustrative artwork; individual dishes use category illustrations until an administrator uploads a photo.

Tables include users, sessions, categories, foods, cart, orders, order_items, favourites, ratings, interactions, notifications, settings, reset requests and reset tokens. See `server/schema.sql`.

Orders snapshot item names, prices, category and nutrition. Later menu changes do not rewrite order history. Food deletion is a soft delete for the same reason. Categories with historical food records cannot be deleted; disable them or move their food records instead.

Cart, favourites, accounts and orders persist in SQLite across browser/server restarts. Only search history is saved in browser local storage. Uploaded images are stored beside the database in `data/uploads/` by default.

## Transaction and security design

- `BEGIN IMMEDIATE` transactions commit the order, all item snapshots, stock changes, purchase interactions and cart clearing together.
- Money is stored as integer paise. Prices and totals are checked/calculated on the server; a stale checkout total is rejected so the student can review the updated bill.
- An idempotency key and database uniqueness constraint prevent duplicate orders when checkout requests are repeated.
- Stock and category availability are checked again at order placement. Cancelling a Placed order restores the deducted stock once.
- Passwords use salted scrypt hashes. Session tokens are random, stored hashed, and sent through HttpOnly, SameSite=Strict cookies.
- Every protected API enforces authentication and role checks. Students cannot retrieve another student's order or update any order status.
- Parameterized SQL, input bounds, review eligibility checks, origin checks for mutations and authentication rate limiting are included.
- User-supplied text is escaped before insertion into HTML. Images are validated by MIME type, file signature and size.
- Server-Sent Events broadcast only a generic refresh event; each client refetches its own authorized data. Streams expire with sessions and reconnect automatically.
- QR codes encode only `CB:` plus the pickup token, for example `CB:A001`; no student data or authorization secret is embedded. Staff can search the displayed token in the admin order list. The QR itself does not authorize a status update.

This version is intended for a local demonstration or a small single-server installation. Production deployment needs HTTPS, operational security review, backups, monitoring, retention limits, a real email service and any payment gateway your cafeteria requires. SQLite authorization is enforced by this server; Supabase-specific RLS is not used because the requested implementation is self-contained.

## Password recovery without an email service

The **Forgot password** form records a request without exposing whether an account exists. It does not pretend to send an email. The administrator views requests under Settings, verifies identity outside the application, then runs this on the server computer:

```sh
npm run reset-password -- student@example.edu
```

The command prints a one-use reset link valid for 15 minutes. Privately give it only to the verified account owner. If accessing from another machine, replace `localhost` in the printed link with the actual server address. Resetting a password invalidates existing sessions. The command must use the same database configuration as the running server.

## Environment variables

Defaults work without an `.env` file. To customize, copy `.env.example` to `.env` and use:

```sh
node --env-file=.env server/index.js
```

| Variable | Default | Purpose |
|---|---|---|
| `HOST` | `127.0.0.1` | Bind address; use `0.0.0.0` only when you want other devices to connect. |
| `PORT` | `3000` | HTTP port. |
| `DB_PATH` | `./data/campus-bite.sqlite` | Persistent SQLite file. |
| `COOKIE_SECURE` | `false` | Set `true` when serving through HTTPS. |
| `ADMIN_EMAIL` | unset | Optional initial admin email. |
| `ADMIN_PASSWORD` | unset | Optional initial admin password, minimum 10 characters. |

Initial admin variables create the account only when its email does not already exist. Remove the password variable after first initialization. Never commit `.env` or package live databases with your source.

For the admin/reset commands with `.env`, use `node --env-file=.env server/admin.js` or `node --env-file=.env server/reset.js student@example.edu`.

## Team demo

1. Run the server and create an administrator.
2. Open a normal browser window and register a student.
3. Open an incognito/private window and log in as the administrator. Separate windows isolate account cookies; two ordinary tabs share the same account.
4. Student: search `sandwich`, inspect nutrition, save a favourite and add two items to the cart.
5. Change quantity, review the total and place a Pay at Counter order.
6. Show the confirmation page's order number, QR and pickup token.
7. Admin: open Kitchen view and advance the order one step at a time.
8. Student: leave the tracker open and watch automatic Preparing/Ready/Completed updates.
9. Rate the completed meal, view nutrition, then reorder at current prices.
10. Admin: open Analytics; edit a price, disable an item or restock it and show the updated student menu.

For a phone on the same Wi-Fi, bind to `0.0.0.0`, allow the port through your local firewall, and open `http://YOUR-COMPUTER-LAN-IP:3000` on the phone. The QR is a pickup identifier, not a public website URL. Microphone support varies outside HTTPS/localhost.

## Verification

```sh
npm run check
npm test
```

The integration suite creates its own temporary database and server, leaving your application data unchanged. It verifies authentication, uniqueness, roles, cart validation, favourites, transactional ordering, server pricing, duplicate submission, order privacy, forward-only status changes, reviews/moderation, snapshots, cancellation/restocking, closed/sold-out ordering, category/menu CRUD, origin protection, profile/session persistence and QR structure.

Also checked during development in Microsoft Edge through browser automation:

- Student registration → menu search → food detail → cart → checkout → confirmation.
- Separate administrator login and live status propagation through all three kitchen transitions.
- Completed-order reviews, all primary student/admin routes, food creation and mobile horizontal-overflow checks at 390 px.
- No browser page errors or console errors during that flow.
- The local QR matrix matched an independent ReportLab version-1/L byte-mode reference encoder with mask 0.

The optional `tests/browser-smoke.cjs` can be run after installing Playwright separately. It accepts `BASE_URL`, `TEST_ADMIN_EMAIL`, `TEST_ADMIN_PASSWORD` and `BROWSER_CHANNEL`. It creates demo records, so use a dedicated demo database. The standard `npm test` remains dependency-free.

## Architecture

```text
Campus-Bite/
  public/
    index.html          HTML entry point
    styles.css          Responsive desktop/mobile layouts
    tokens.css          Shared theme colors
    app.js              Routing, UI state, API calls and live updates
    views.js            Student/admin screen templates
    ui.js               Escaping and reusable UI/formatting helpers
    qr.js               Dependency-free QR encoding and rendering
    assets/             Included hero artwork and screenshots
  server/
    index.js            HTTP server, API routes and server authorization
    db.js               Database helpers, password hashing and seed data
    schema.sql          Relational schema, constraints and indexes
    admin.js            Administrator creation utility
    reset.js            Verified-user password-reset utility
  tests/
    api.test.js         Isolated integration/security tests
    browser-smoke.cjs    Optional browser flow test
  data/                 Created at runtime; not included in this ZIP
  package.json
  .env.example
  START-WINDOWS.cmd
  CREATE-ADMIN.cmd
```

## Hosting and backup

No frontend compilation or bundling is required. Serve the complete project with `npm start` using Node 24+ on a server with a persistent disk. Put an HTTPS reverse proxy in front, preserve streaming responses for `/api/events`, and configure secure cookies. The browser routes use hash navigation, so they do not need server rewrite rules.

This full-stack project **cannot be deployed by uploading only `public/` to a static host**. A typical ephemeral/serverless filesystem will also lose SQLite data and uploads. Use a persistent Node host or adapt the backend to a managed database before choosing that kind of hosting.

Back up the SQLite database and uploads together. For a simple local demo backup, stop the server first and copy the complete `data/` directory, including any SQLite journal files. For live backup use SQLite's supported online backup mechanism.

## Deliberate demo boundaries

- UPI is explicitly simulated; cash/counter payments are not electronically verified.
- Password recovery is administrator-assisted; automatic email delivery is not configured.
- Photos, prices and nutrition in the seed are demonstration content.
- Recommendations are transparent deterministic ranking, not an external AI model. Healthy picks use simple nutrition rules, not medical advice.
- Wait estimates use active order counts, the chosen foods' preparation times and configurable parallel capacity. They are approximate.
- There is no optional promo-code engine, offer-validity engine, chatbot or camera QR scanner. Token search and QR display work; simple per-item discounts work.
- Analytics are computed from actual database orders; no costs are recorded, so profit is not invented.
- Full order history is loaded for the signed-in account (or the administrator). Add server pagination and scheduled retention before scaling to a large campus.

## Screenshots

See `public/assets/preview-desktop.png` and `public/assets/preview-mobile.png` for the included visual previews. The screenshot records reflect the development demo; they are not preloaded into your database.
