# FIONA — iOS

Native SwiftUI app for FIONA, an AI-powered personal finance assistant.

## Run it

```bash
./scripts/run.sh
```

That regenerates the Xcode project, builds, installs to the iPhone 17 Pro
simulator, and launches. To open in Xcode instead:

```bash
xcodegen generate && open FIONA.xcodeproj
```

`FIONA.xcodeproj` is generated from `project.yml` and is not committed —
run `xcodegen generate` after cloning (`brew install xcodegen`).

## Layout

```
FionaKit/           Swift package — no UI, unit-tested in milliseconds
  Models/           Money, Account, FinancialTransaction, Goal, Budget, Holding, Debt…
  Calculations/     Net worth, cash flow, budgets, debt payoff, portfolio, credit
  Repositories/     Protocols every screen depends on
  Mock/             In-memory implementations seeded to the design mockups
App/Sources/
  DesignSystem/     Theme, card styles
  Components/       Shared primitives
  Features/         One file per screen
```

### Why the split

`FionaKit` imports no SwiftUI, so the money logic runs as a plain unit test
suite (`swift test`, ~0.02s) with no simulator. Screens depend on repository
*protocols*, never a concrete source — replacing `Mock*` with live backend,
Plaid, and Claude implementations is a change in `AppEnvironment` alone.

## Money

All currency is `Decimal`-backed via the `Money` type. Never use `Double`:
binary floating point cannot represent 0.1 exactly, and the error compounds
across a transaction list.

## Tests

```bash
cd FionaKit && swift test
```

51 tests covering the calculation core and pinning the seed figures that
appear on the dashboard, so an edit to mock data fails loudly rather than
silently moving headline numbers.

## Launch arguments

| Flag | Effect |
|---|---|
| `-startAuthenticated` | Skip onboarding |
| `-initialTab <home\|accounts\|ask\|goals\|more>` | Open a specific tab |

## Not yet real

This build runs entirely on mock data. Deliberately deferred:

- **Plaid** — the institution sign-in screen matches the design mockup, which
  collects a bank username and password directly. That form is inert: it stores
  nothing and transmits nothing. Before shipping it must be replaced with the
  Plaid Link SDK, which authenticates the user at their own bank so credentials
  never reach this app.
- **Backend and auth** — no server, no sessions, no real account.
- **Claude advisor** — `MockAdvisorService` answers from the mock store. A live
  implementation drops in behind `AdvisorService`.
- **Stripe subscriptions**, **PDF export**, **push notifications**.
