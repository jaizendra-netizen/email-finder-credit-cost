# email-finder-credit-cost

A small Gleam command-line calculator for the question behind the comparison
[Hunter vs Prospeo: Email Finder API, Credits and Limits](https://www.onegtmlab.dev/tool-directory/compare/hunter-vs-prospeo):
how many credits does it take to find work emails for my list on each tool?

It uses only the billing rules that page states, **read 25 Oct 2026 (USD)**. Vendors change prices, so check their own
pricing before you buy. Gleam 1.x on Erlang/OTP, one dependency (`argv`).

## What it does

The page says both tools charge 1 credit per email found and nothing on a miss, and where they differ:

- Hunter: verification costs 0.5 credit and an unknown result is free; there is no phone finder; Starter is $49 a month
  billed monthly or $34 billed yearly, with unlimited users on one credit pool.
- Prospeo: a mobile costs 10 credits with the email included; a search costs 1 credit per page of 25 results; bulk
  enrichment takes up to 50 records per call; Starter is $49 per user a month billed monthly or $37 billed yearly.

Give it a list size and your own estimates of the hit rate, the share you verify, the share of unknown verifications and the
share you want mobiles for, and it prints the credits each tool would use and the Starter plan price for your team size.
Credits included in each plan are not part of what the page compares, so they are not modelled.

```bash
gleam run -- estimate --people 1000 --found 70
gleam run -- estimate --people 5000 --found 60 --unknown 10 --mobiles 20 --from-search --team 3
gleam run -- rules
```

## Test

```bash
gleam test
```

The tests check each rule above (for example 1,000 lookups at a 70% hit rate: 700 credits to find on either tool, 350
credits to verify on Hunter; 10% mobiles on Prospeo: 700 mobile credits plus 630 email credits; 3 seats: $147 against a
flat $49). All counts and rates in `examples/` are made up. MIT licensed.
