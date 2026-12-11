# Volunteer Roster

Volunteer Roster helps community organizations publish shifts and fill open places. Coordinators manage the roster. Volunteers browse shifts, sign up, and track confirmed or waitlisted places in Turkish or English. This is Project 10 in the web portfolio.

## Screenshots

| Coordinator board | Shift and roster | Turkish mobile board |
| --- | --- | --- |
| [![English shift board](docs/screenshots/board-en.png)](docs/screenshots/board-en.png) | [![English shift details](docs/screenshots/shift-en.png)](docs/screenshots/shift-en.png) | [![Turkish mobile board](docs/screenshots/board-tr-mobile.png)](docs/screenshots/board-tr-mobile.png) |

## Features

- Create shifts with a location, time window, category, and capacity. Provide optional Turkish versions of shift content.
- Browse upcoming shifts, filter by category, and search the current page with Stimulus.
- Sign up for available places, join a full shift’s waitlist, and track your sign-ups.
- Promote the oldest waitlist registration automatically when a confirmed volunteer cancels.
- Keep roster names visible to coordinators. Volunteers see aggregate capacity and their own sign-up status.

## Stack and architecture

| Technology | Role |
| --- | --- |
| Ruby 3.4 and Rails 8.1 | ERB pages, Rails I18n, session authentication, validation, and database migrations |
| Hotwire Turbo and Stimulus | Faster form navigation and progressively enhanced client-side search |
| PostgreSQL 17 | Relational constraints, indexed roster queries, and row locks for concurrent sign-ups |
| Puma, Propshaft, and Docker Compose | Web runtime, fingerprinted assets, and a local environment with migrations |
| Minitest, SimpleCov, Playwright, and axe | Application tests, coverage, browser flows, and automated accessibility checks |

```mermaid
flowchart LR
    Users["Coordinator and volunteer"] --> Views["ERB pages with Turbo and Stimulus"]
    Views --> Controllers["Localized Rails controllers"]
    Controllers --> Service["RosterRegistration"]
    Controllers --> AR["Active Record models"]
    Service --> AR
    AR --> PG[("PostgreSQL")]
```

The controller identifies the signed-in user from the encrypted Rails session. The registration service takes an exclusive row lock on the shift before checking capacity or changing the queue. Cancelling a confirmed registration and promoting the oldest waitlisted volunteer happen in one transaction. The database has a unique index on `(shift_id, user_id)`, so a repeated request cannot claim a second place.

## Data model

```mermaid
erDiagram
    USERS ||--o{ SHIFTS : coordinates
    USERS ||--o{ REGISTRATIONS : submits
    SHIFTS ||--o{ REGISTRATIONS : accepts
    USERS {
      bigint id PK
      string name
      string email UK
      string password_digest
      string role
    }
    SHIFTS {
      bigint id PK
      bigint coordinator_id FK
      string title
      string title_tr
      string category
      string location
      datetime starts_at
      datetime ends_at
      int capacity
    }
    REGISTRATIONS {
      bigint id PK
      bigint shift_id FK
      bigint user_id FK
      string status
      datetime created_at
    }
```

## Project layout

```text
volunteer-roster/
├── .github/workflows/verify.yml
├── app/
│   ├── assets/
│   ├── controllers/
│   ├── helpers/
│   ├── javascript/
│   ├── models/
│   ├── services/
│   └── views/
├── config/locales/
├── db/
│   ├── migrate/
│   ├── schema.rb
│   └── seeds.rb
├── docs/screenshots/
├── test/
├── tests/browser/
├── compose.yml
├── Dockerfile
├── Gemfile
└── Gemfile.lock
```

## Setup

Install Docker with Compose. Use a Bash-compatible shell such as Git Bash and generate a local configuration in a fresh checkout.

```bash
printf 'POSTGRES_PASSWORD=%s\nSECRET_KEY_BASE=%s\nDEMO_PASSWORD=%s\nDEMO_MODE=true\n' "$(openssl rand -hex 32)" "$(openssl rand -hex 48)" "$(openssl rand -hex 24)" > .env
docker compose up --build -d --wait
docker compose run --rm --no-deps migrate bundle exec rails db:seed
```

Open the [English demo](http://127.0.0.1:4195/en) or [Turkish demo](http://127.0.0.1:4195/tr) and select a demo profile. The sample roster is fictional. Shifts are shown in Istanbul time. `docker compose down` stops the services while preserving the PostgreSQL volume.

For a private workspace with real users, set `DEMO_MODE=false` and provision an account from the Rails console.

```bash
docker compose exec app bundle exec rails console
```

```ruby
require "io/console"
User.create!(name: "Coordinator", email: "coordinator@example.org", role: "coordinator", password: IO.console.getpass("Password: "))
```

Use the `volunteer` role for volunteer accounts. To run behind an HTTPS proxy, configure `ROSTER_ALLOWED_HOST`, `ROSTER_FORCE_SSL=true`, and `ROSTER_TRUST_SSL_PROXY=true` on an instance reachable only through the trusted proxy.

## Tests

Install Node.js 24 or newer for browser tests. Run the browser suite on a demo instance because the flow test creates a sample shift.

```bash
docker compose run --rm --no-deps -e RAILS_ENV=development -e RUBOCOP_CACHE_ROOT=/tmp migrate bundle exec rubocop --cache false
docker compose run --rm --no-deps -e RAILS_ENV=test migrate sh -c 'bundle exec rails db:prepare && bundle exec rails test'
npm ci
npx playwright install chromium
npm run test:e2e
npm run screenshots
```

The Rails suite uses a separate PostgreSQL test database, tests a concurrent race for the final seat, and enforces 65% statement coverage. Playwright checks keyboard navigation, desktop accessibility, Turkish mobile layout, and waitlist promotion across three independent browser sessions. Use `ROSTER_TEST_URL` to change the default browser target.

GitHub Actions validates each push to `main`, `dev`, or `test`, uploads the tested Docker image, and records the revision in the matching GitHub Environment. The demo runs locally through Docker Compose.

## Roadmap

- Coordinator invitations and self-service account recovery.
- Email notifications for promotions and shift reminders.
- Check-in and attendance reports for coordinators.

## Assets and license

The original food pantry photo was generated with the built-in image tool and is stored as [`app/assets/images/food-pantry.webp`](app/assets/images/food-pantry.webp). DM Sans is bundled under the [SIL Open Font License](app/assets/fonts/DM-Sans-LICENSE.txt).

<details>
<summary>Food pantry image generation prompt</summary>

> Photorealistic editorial landscape photograph for Volunteer Roster, a community volunteering scheduler. A small diverse group of adult volunteers wearing unbranded natural cotton aprons, working together and smiling naturally as they sort fresh oranges, carrots, and leafy produce into kraft crates at a neighborhood food pantry. Sunlit community hall, genuine candid moment, warm natural color, restrained lilac apron accent and muted olive details. Compose for a tightly cropped wide 5:3 dashboard image, keep both central faces and the shared produce crate inside the central 75 percent. Realistic anatomy and natural gestures, contemporary nonprofit editorial photography. No printed text, no graphics, no logos, no watermark.

</details>

The code is released under the [MIT License](LICENSE).
