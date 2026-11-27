//// Billing rules, from the comparison page "Hunter vs Prospeo" (read 25 Oct 2026, USD):
////
//// Hunter:  1 credit per email found, nothing on a miss; verifying costs 0.5 credit and
////          an unknown result is free; no phone finder; Starter $49 a month billed
////          monthly or $34 billed yearly, unlimited users on one credit pool.
//// Prospeo: 1 credit per verified email found, nothing on no match; 10 credits for a
////          mobile with the email included; search costs 1 credit per page of 25 results;
////          bulk enrichment takes up to 50 records per call; Starter $49 per user a month
////          billed monthly or $37 billed yearly.

import gleam/int

pub type Inputs {
  Inputs(
    people: Int,
    found_pct: Int,
    verify_pct: Int,
    unknown_pct: Int,
    mobile_pct: Int,
    from_search: Bool,
    team: Int,
  )
}

pub type HunterResult {
  HunterResult(
    found: Int,
    find_half_credits: Int,
    verify_half_credits: Int,
    total_half_credits: Int,
    monthly_usd: Int,
    yearly_usd: Int,
    mobiles_available: Bool,
  )
}

pub type ProspeoResult {
  ProspeoResult(
    found: Int,
    search_credits: Int,
    email_credits: Int,
    mobile_credits: Int,
    total_credits: Int,
    bulk_calls: Int,
    monthly_usd: Int,
    yearly_usd: Int,
  )
}

pub const hunter_monthly = 49

pub const hunter_yearly = 34

pub const prospeo_monthly_per_user = 49

pub const prospeo_yearly_per_user = 37

pub const prospeo_page_size = 25

pub const prospeo_bulk_size = 50

pub const prospeo_mobile_credits = 10

pub fn ceil_div(a: Int, b: Int) -> Int {
  { a + b - 1 } / b
}

fn pct(n: Int, p: Int) -> Int {
  n * p / 100
}

pub fn hunter(i: Inputs) -> HunterResult {
  let found = pct(i.people, i.found_pct)
  let checks = pct(found, i.verify_pct)
  let billable_checks = checks - pct(checks, i.unknown_pct)
  let find = found * 2
  let verify = billable_checks
  HunterResult(
    found: found,
    find_half_credits: find,
    verify_half_credits: verify,
    total_half_credits: find + verify,
    monthly_usd: hunter_monthly,
    yearly_usd: hunter_yearly,
    mobiles_available: False,
  )
}

pub fn prospeo(i: Inputs) -> ProspeoResult {
  let found = pct(i.people, i.found_pct)
  let mobiles = pct(found, i.mobile_pct)
  let emails_only = found - mobiles
  let search = case i.from_search {
    True -> ceil_div(i.people, prospeo_page_size)
    False -> 0
  }
  let email_credits = emails_only
  let mobile_credits = mobiles * prospeo_mobile_credits
  ProspeoResult(
    found: found,
    search_credits: search,
    email_credits: email_credits,
    mobile_credits: mobile_credits,
    total_credits: search + email_credits + mobile_credits,
    bulk_calls: ceil_div(i.people, prospeo_bulk_size),
    monthly_usd: prospeo_monthly_per_user * i.team,
    yearly_usd: prospeo_yearly_per_user * i.team,
  )
}

/// Half credits as text: 7 -> "3.5", 8 -> "4".
pub fn format_half(h: Int) -> String {
  case h % 2 {
    0 -> int.to_string(h / 2)
    _ -> int.to_string(h / 2) <> ".5"
  }
}
