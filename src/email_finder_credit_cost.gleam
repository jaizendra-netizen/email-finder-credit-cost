import argv
import estimate.{type Inputs, Inputs}
import gleam/int
import gleam/io
import gleam/result
import gleam/string

const usage = "email-finder-credit-cost: credits to find work emails on Hunter or Prospeo.

Rules come from the page https://www.onegtmlab.dev/tool-directory/compare/hunter-vs-prospeo
(read 25 Oct 2026, USD). Vendors change prices; check their pricing before you buy.

Usage:
  gleam run -- estimate --people 5000 [--found 70] [--verify 100] [--unknown 10]
                        [--mobiles 20] [--from-search] [--team 3]
  gleam run -- rules

Options (percentages are whole numbers, all inputs are your own estimates):
  --people N       people or domains you will look up
  --found P        percent that return an email (default 70, a made-up figure)
  --verify P       percent of found emails you also verify on Hunter (default 100)
  --unknown P      percent of Hunter verifications that come back unknown, which are free (default 0)
  --mobiles P      percent of found people you also want a mobile for, Prospeo only (default 0)
  --from-search    count Prospeo search pages (1 credit per page of 25)
  --team N         seats, for the per-user Prospeo plan price (default 1)"

pub fn main() {
  case argv.load().arguments {
    ["estimate", ..rest] ->
      case parse(rest, default_inputs()) {
        Ok(i) -> io.println(report(i))
        Error(e) -> io.println("error: " <> e <> "\n\n" <> usage)
      }
    ["rules"] -> io.println(rules())
    _ -> io.println(usage)
  }
}

fn default_inputs() -> Inputs {
  Inputs(
    people: 0,
    found_pct: 70,
    verify_pct: 100,
    unknown_pct: 0,
    mobile_pct: 0,
    from_search: False,
    team: 1,
  )
}

pub fn parse(args: List(String), acc: Inputs) -> Result(Inputs, String) {
  case args {
    [] ->
      case acc.people > 0 {
        True -> Ok(acc)
        False -> Error("--people is required and must be above 0")
      }
    ["--from-search", ..rest] -> parse(rest, Inputs(..acc, from_search: True))
    [flag, value, ..rest] -> {
      use n <- result.try(
        int.parse(value)
        |> result.replace_error(flag <> " needs a whole number, got " <> value),
      )
      case flag {
        "--people" -> parse(rest, Inputs(..acc, people: n))
        "--found" -> pct_ok(flag, n, fn() { parse(rest, Inputs(..acc, found_pct: n)) })
        "--verify" -> pct_ok(flag, n, fn() { parse(rest, Inputs(..acc, verify_pct: n)) })
        "--unknown" -> pct_ok(flag, n, fn() { parse(rest, Inputs(..acc, unknown_pct: n)) })
        "--mobiles" -> pct_ok(flag, n, fn() { parse(rest, Inputs(..acc, mobile_pct: n)) })
        "--team" ->
          case n >= 1 {
            True -> parse(rest, Inputs(..acc, team: n))
            False -> Error("--team must be at least 1")
          }
        _ -> Error("unknown option " <> flag)
      }
    }
    [other] -> Error("unexpected argument " <> other)
  }
}

fn pct_ok(
  flag: String,
  n: Int,
  next: fn() -> Result(Inputs, String),
) -> Result(Inputs, String) {
  case n >= 0 && n <= 100 {
    True -> next()
    False -> Error(flag <> " is a percentage from 0 to 100")
  }
}

fn report(i: Inputs) -> String {
  let h = estimate.hunter(i)
  let p = estimate.prospeo(i)
  [
    "Lookups: " <> int.to_string(i.people) <> " | found at " <> int.to_string(i.found_pct) <> "% = " <> int.to_string(h.found),
    "",
    "Hunter",
    "  find     " <> estimate.format_half(h.find_half_credits) <> " credits (1 per email found, free on a miss)",
    "  verify   " <> estimate.format_half(h.verify_half_credits) <> " credits (0.5 each, unknown free)",
    "  total    " <> estimate.format_half(h.total_half_credits) <> " credits",
    "  mobiles  not available (no phone finder)",
    "  Starter  $" <> int.to_string(h.monthly_usd) <> " a month billed monthly, $" <> int.to_string(h.yearly_usd) <> " a month billed yearly, unlimited users",
    "",
    "Prospeo",
    "  search   " <> int.to_string(p.search_credits) <> " credits (1 per page of 25)",
    "  emails   " <> int.to_string(p.email_credits) <> " credits (1 per verified email)",
    "  mobiles  " <> int.to_string(p.mobile_credits) <> " credits (10 each, email included)",
    "  total    " <> int.to_string(p.total_credits) <> " credits in " <> int.to_string(p.bulk_calls) <> " bulk calls of up to 50",
    "  Starter  $" <> int.to_string(p.monthly_usd) <> " a month billed monthly, $" <> int.to_string(p.yearly_usd) <> " a month billed yearly for " <> int.to_string(i.team) <> " user(s)",
    "",
    "Credits included in each plan are not modelled here: take them from each vendor's pricing page.",
  ]
  |> string.join("\n")
}

fn rules() -> String {
  string.join(
    [
      "Hunter  : 1 credit per email found, free if not found; verify 0.5, unknown free; no phones;",
      "          Starter $49/mo monthly or $34 yearly, unlimited users.",
      "Prospeo : 1 credit per verified email; mobile 10 credits with the email included;",
      "          search 1 credit per page of 25; bulk up to 50 per call;",
      "          Starter $49/user/mo monthly or $37 yearly.",
      "Source  : https://www.onegtmlab.dev/tool-directory/compare/hunter-vs-prospeo (read 25 Oct 2026)",
    ],
    "\n",
  )
}
