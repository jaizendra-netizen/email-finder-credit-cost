import email_finder_credit_cost as cli
import estimate.{Inputs}
import gleeunit
import gleeunit/should

pub fn main() {
  gleeunit.main()
}

fn base() -> estimate.Inputs {
  Inputs(
    people: 1000,
    found_pct: 70,
    verify_pct: 100,
    unknown_pct: 0,
    mobile_pct: 0,
    from_search: False,
    team: 1,
  )
}

pub fn hunter_find_is_one_credit_per_email_test() {
  let r = estimate.hunter(base())
  r.found |> should.equal(700)
  r.find_half_credits |> should.equal(1400)
}

pub fn hunter_verify_is_half_credit_test() {
  let r = estimate.hunter(base())
  r.verify_half_credits |> should.equal(700)
  r.total_half_credits |> should.equal(2100)
  estimate.format_half(r.total_half_credits) |> should.equal("1050")
}

pub fn hunter_unknown_results_are_free_test() {
  let r = estimate.hunter(Inputs(..base(), unknown_pct: 10))
  r.verify_half_credits |> should.equal(630)
}

pub fn hunter_has_no_mobiles_test() {
  estimate.hunter(base()).mobiles_available |> should.equal(False)
}

pub fn format_half_test() {
  estimate.format_half(7) |> should.equal("3.5")
  estimate.format_half(8) |> should.equal("4")
}

pub fn prospeo_email_only_test() {
  let r = estimate.prospeo(base())
  r.email_credits |> should.equal(700)
  r.mobile_credits |> should.equal(0)
  r.total_credits |> should.equal(700)
}

pub fn prospeo_mobile_costs_ten_with_email_included_test() {
  let r = estimate.prospeo(Inputs(..base(), mobile_pct: 10))
  r.mobile_credits |> should.equal(700)
  r.email_credits |> should.equal(630)
  r.total_credits |> should.equal(1330)
}

pub fn prospeo_search_pages_of_25_test() {
  let r = estimate.prospeo(Inputs(..base(), from_search: True))
  r.search_credits |> should.equal(40)
  r.total_credits |> should.equal(740)
}

pub fn prospeo_bulk_calls_of_50_test() {
  estimate.prospeo(base()).bulk_calls |> should.equal(20)
  estimate.prospeo(Inputs(..base(), people: 51)).bulk_calls |> should.equal(2)
}

pub fn prospeo_price_is_per_user_hunter_is_flat_test() {
  let i = Inputs(..base(), team: 3)
  estimate.prospeo(i).monthly_usd |> should.equal(147)
  estimate.prospeo(i).yearly_usd |> should.equal(111)
  estimate.hunter(i).monthly_usd |> should.equal(49)
  estimate.hunter(i).yearly_usd |> should.equal(34)
}

pub fn parse_reads_flags_test() {
  let assert Ok(i) =
    cli.parse(
      ["--people", "5000", "--found", "60", "--from-search", "--team", "2"],
      Inputs(..base(), people: 0),
    )
  i.people |> should.equal(5000)
  i.found_pct |> should.equal(60)
  i.from_search |> should.equal(True)
  i.team |> should.equal(2)
}

pub fn parse_rejects_bad_input_test() {
  cli.parse(["--people", "abc"], base()) |> should.be_error
  cli.parse(["--people", "10", "--found", "150"], base()) |> should.be_error
  cli.parse(["--people", "0"], Inputs(..base(), people: 0)) |> should.be_error
  cli.parse(["--bogus", "1"], base()) |> should.be_error
}
