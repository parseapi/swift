# ParseAPI for Swift

[![ParseAPI response times](https://parseapi.com/badge/speed.svg)](https://parseapi.com/pulse)

Validate email addresses, format phone numbers, look up locations and identify devices.

[Setup](https://parseapi.com/integrate/swift) | [Examples](#calls) | [API reference](https://parseapi.com/docs) | [Upgrades](#api-versions)

## Install

Add [ParseAPI](https://github.com/parseapi/swift) in Xcode and select the `ParseAPI` library for your app target. For Swift Package Manager, add this dependency to `Package.swift`.

```swift
// Package.swift dependencies
.package(url: "https://github.com/parseapi/swift", exact: "1.16.0")
```

Create an [App key](https://parseapi.com/dashboard/keys) for your bundle identifier. Replace `parse_app_...` below with that key. The SDK sends the bundle identifier as `X-App-Id` automatically. Keep secret keys on your server.

Call `try await showPlace()` from an async context that handles errors.

## Fill in the city and state

A customer enters ZIP code `28202`. Your form can suggest **Charlotte, NC** and leave both fields editable.

```swift
import ParseAPI

func showPlace() async throws {
    let parse = try ParseAPI("parse_app_...")
    let place = try await parse.postal("28202", country: "US")

    if let city = place.cityName, let state = place.state {
        print("\(city), \(state)")
    }
}
```

Display `cityName`. Use `city` for a [City lookup](https://parseapi.com/docs/city) when the key is available.

## Weather from a postal code

Reuse the coordinates from the postal code lookup. Add this at the end of `showPlace()`.

```swift
if let lat = place.latitude, let lon = place.longitude {
    let weather = try await parse.weather(lat, lon)
    print(weather)
}
```

This makes one Postal request and, if both coordinates are available, one Weather request. [Retries can count toward usage](#options).

## Supply the context you know

Pass `country` when a postal code or national phone number needs disambiguation. A complete international phone number already carries its country context. For a numeric date such as `03/04/2026`, supply the intended `format`. Defaults resolve what the input establishes. Ambiguous input needs your context.

Results are plain data. Pass a returned code or coordinate to another operation when the task needs it. Check nullable values before composing the next call.

Name includes flat `short`, `directory`, and `initials` fields beside `gender`. `nameLocale` selects CLDR formatting rules and defaults to `en`. It changes formatting only. Country remains gender context, and unavailable formatting is null. Older responses may omit these fields.

## Display language

Use `lang` to request translated display names for a single lookup.

```swift
let country = try await parse.country("DE", lang: "fr")
print(country.name) // Allemagne
```

`lang` applies to this request. The next call uses its usual default unless it
also supplies a language. Codes, native names, numeric facts and response
structure stay unchanged. Missing translations keep the API's documented
fallback. Date `format` still controls how the input is parsed.

## Calls

One method per endpoint, named after the route. Async throughout.

```swift
try await parse.ip("8.8.8.8")
try await parse.ipSelf()
try await parse.email("hello@gmail.com")
try await parse.card("424242")
try await parse.phone("+14155552671")
try await parse.postal("SW1A 1AA")
try await parse.postal("28202", country: "US")
try await parse.postalNearby("28202", country: "US", radius: 40)
try await parse.postalDistance("28202", "10001", country: "US")
try await parse.city("charlotte", country: "US", state: "NC")
try await parse.city(id: "city_mb8mbqrkz8zb")
try await parse.citySearch("char", country: "US", limit: 10)
try await parse.cityNearest(35.2271, -80.8431)
try await parse.cityNearby("denver", radius: 8, unit: "mi")
try await parse.country("US")
try await parse.countryStates("US")
try await parse.state("colorado")
try await parse.state("NC", country: "US")
try await parse.stateCounties("NC", country: "US")
try await parse.county("37081")
try await parse.continent("NA")
try await parse.continentCountries("NA")
try await parse.currency("USD")
try await parse.currencyRate(from: "USD", to: "EUR")
try await parse.language("en")
try await parse.name("BILLY OSHALL")
try await parse.name("Andrea", country: "IT")
try await parse.name("Robert James Smith", nameLocale: "en")
try await parse.time() // UTC now
try await parse.time("America/New_York")
try await parse.timeAt(40.7128, -74.006)
try await parse.date("03/04/2026", format: "mdy")
try await parse.dateToday()
try await parse.holiday("US", year: 2026)
try await parse.holidayDate("US", "2026-12-25")
try await parse.elevation(35.2271, -80.8431)
try await parse.point(36.0726, -79.792)
try await parse.weather(40.7128, -74.006)
try await parse.domain("example.com")
try await parse.domain("example.com")
try await parse.stack("example.com")
try await parse.asn("AS13335")
try await parse.mx("example.com")
try await parse.dns("example.com")
try await parse.dns("_dmarc.example.com", type: "TXT")
try await parse.useragent(uaString)
try await parse.industry("541511")
try await parse.industrySearch("coffee shop", limit: 5)
try await parse.emoji("rocket")
try await parse.emojiSearch("fire")
try await parse.address("123 Main St", country: "US")
try await parse.addressSearch("123 Main", country: "US", postal: "28202")
try await parse.company(id: "co_xw3f22es6cjq")
```

Industry records include classification `exclusions`, each with a description and linked codes. Generic exclusions can have no linked codes. Omitted or null exclusions in older responses remain unknown. Search results also include `match`: the matched `field` (`name`, `term` or `naics`) and `text`, plus `corrections` with `from` and `to` tokens for typo fallback. Corrections are empty for exact, plural and prefix matches. Direct code lookups omit `match`. Older responses may omit it.

Every response is a typed struct. Nullable fields are optionals. Unknown response fields are ignored.

Reuse a client across calls. Each method performs its own lookup and returns data. `countryStates("US")` fetches the states directly. It does not fetch the country first.

`carrier`, `caller`, and `hlr` are metered lookups for secret keys on a server. App keys answer them with a 403.

DNS uses pooled requests on every plan. Omit `type` to check A, AAAA, CNAME, MX, NS, TXT, SOA, CAA, SRV and PTR. Records contain `name`, `type`, `ttl` in seconds and a DNS presentation `value`. TXT values retain quoting and chunk boundaries. A selected question can include its CNAME chain. Empty records mean no records. Lookup failures remain errors.

## More lookups in 2.5

- `continents`, `countries`, `account` list continents, list countries and read account usage.
- `companyDomain`, `companyTicker`, `companyCik` return a Company profile. Keep CIK as text to preserve leading zeros. Supply an exchange for ambiguous tickers.
- `languageDetect` sends short text by GET and switches to a JSON POST for long URLs.
- `holidayCalendar`, `holidayRange`, `holidayWorkdays`, `holidayBusinessDate` return JSON. Supply a year for calendars, ISO dates for ranges and an explicit weekend such as `0,6` for workdays and business dates.
- `preflight`, `taskCreate`, `taskGet`, `taskCancel`, `taskLookup` estimate, create, inspect, cancel and use a bounded task. Preflight reserves nothing. Obtain approval for paid work. Use a new request ID per creation or lookup and reuse it only for identical retries.

## Company directory

`company(id:)` and `companySearch` retrieve directory profiles and search candidates. Use at most one of query (sent as `q`), domain, ticker or identifier, or discover by country or exact industry; country filters the candidates, exchange narrows a ticker and authority narrows an identifier. The API validates combinations. Each call makes one request and does not automatically resolve candidates or fetch linked assets.

```swift
let page = try await parse.companySearch(domain: "cloudflare.com")
if let candidate = page.companies.first {
    guard let key = candidate.company else { return }
    let profile = try await parse.company(id: key)
    // Optional detail fields are on profile.
}

// Continue a name search with the same selector, filters and limit.
let first = try await parse.companySearch(query: "Example", country: "US", limit: 10)
if let next = first.next { print(next) }
```

Directory `deep` adds detail to each profile on paid plans in the same pooled request. Existing accounts retain their current Deep access. Omitted deep, empty deep and partial detail remain distinct; description, logo, social_profiles, phone_numbers, email_addresses, domains, founded, employees, registrations and sources may be absent on older server releases. Sources attribute only their listed selected enrichment fields. When the founding year is known, `founded` is an integer. The API omits it when unknown. Missing listings do not establish private ownership, and a domain match does not prove legal identity. Coverage describes the returned edition, not every company worldwide.

National company-number lookup is retired. Search the directory and use the selected company ID for future lookups.

Company directory social profiles include `platform` and `url`. Known handles are included when available; unknown handles may be omitted or returned as null by older servers. Phone and email records use `type` for the source-reported purpose. Earlier response fields remain readable by the client.

Discovery example: `try await parse.companySearch(country: "US", industry: "0700", industryType: "sic")`

Pass `industry` as a four-digit SIC string such as `0700` to preserve leading zeros. With API 2.5, `industryType` is optional. If supplied, it must be `sic` and requires `industry`. Country-only discovery is also supported. Filters intersect and may narrow an existing selector. Country matches the profile country, not a headquarters or operating-presence claim. Unknown values do not match a requested filter. Filter-only candidates use `match.field: "filters"` and `match.value: null`; reuse the same filters and limit with a returned cursor.

## Time

Time returns the local ISO `datetime` with its UTC offset and Unix seconds in `unix`. Omit `datetime` for now. With `to`, an offsetless input is local wall time in the source zone. Supply an offset to select a particular instant.

For an offsetless `datetime` with `to`, choose how to handle a clock change with `disambiguation`. It applies to named-zone and coordinate Time calls.

| Value | Repeated time | Skipped time |
| --- | --- | --- |
| `compatible` (default) | Earlier occurrence | Shift forward by the clock change |
| `earlier` | Earlier occurrence | Shift backward by the clock change |
| `later` | Later occurrence | Shift forward by the clock change |
| `reject` | `400 ambiguous_time` | `400 nonexistent_time` |

An explicit UTC offset selects an instant directly. For example, `2026-11-01T01:30:00-04:00` and `2026-11-01T01:30:00-05:00` identify the two New York occurrences. A valid `disambiguation` value has no effect on explicit instants, current-time requests or lookups without `to`. For user-entered appointment times, start with `reject`. Handle `ambiguous_time` or `nonexistent_time` by collecting an explicit offset or an earlier/later choice from the user. Other malformed input still uses `invalid_request`.

```swift
let result = try await parse.time("America/New_York", datetime: "2026-11-01T01:30:00",
    to: "UTC", disambiguation: "later")
if let target = result.to?.first { print(target.datetime) } // 2026-11-01T06:30:00+00:00
```

Time details include the pinned rule edition in `timezoneDatabaseVersion` and source-wall resolution in `resolution`. Resolution records `kind` (`unique`, `overlap` or `gap`), the selected policy, signed `adjustment_seconds`, and chronological alternatives with exact `at`, Unix seconds and UTC offset. Unique times have an empty alternatives list. Explicit instants, current time and lookups without conversion omit resolution. Destination detail stays compact.

Search IANA zone IDs by city or region. The catalog returns one `datetime` and a `zones` array. An empty array means no zones matched.

A conversion returns the destination clocks in `to`, in request order. One destination produces a one-item array. An unresolved source can return `to: null`.

```swift
let zones = try await parse.timeZones("New York")
let result = try await parse.time("UTC", datetime: "2026-09-24T12:00:00Z",
    to: "America/New_York,Asia/Tokyo")
print(zones.zones)
if let targets = result.to {
    for target in targets { print(target.timezone, target.datetime) }
}
```

### Location inputs and timezone filters

`try await parse.time(source: .iata("JFK"))` and `try await parse.timeZones(options: TimeZonesOptions(country: "US", dst: false, observesDst: true))`. `TimeSource` also has `ip`, `city`, `country`, `icao`, `unlocode` and `address` cases.

Choose one explicit location input: IP, exact city name or stable city ID, country, IATA airport, ICAO airport, port UN/LOCODE, or address. Country and state can narrow a city or address. State requires country. Address lookup requires US country context and a strict address-point match. Port lookup covers the reviewed port subset, not every assigned UN/LOCODE. IP lookup always uses the supplied IP.

A successful location lookup returns the resolved clock. Check `location.status` before reading the clock. For an ambiguous location, choose a place from `location.candidates`. A country with multiple timezones does not silently choose one. Named-zone and coordinate calls retain their existing signatures.

Filter zones by country, IANA area, offset, abbreviation, or DST. Use `datetime` to evaluate them at a specific instant. Read the matching rows from `zones`.

Source-zone details include `standard_offset`, `standard_offset_seconds`, signed `dst_offset_seconds` and `season`. Seasonal adjustments can be negative. `season` describes the current DST-flag interval, or the next within 400 days, with actual before/after transition facts and signed `change_seconds`. Unknown boundaries remain null. These fields are optional and nullable, and each destination has its own details.

## Place statistics and optional detail

When the postal register identifies several places for a postcode, `localities` can return the choices (`cityName`, `state`, `stateName`) and a nullable `city` lookup key per choice on every plan. Null or an omitted field means unknown, while `[]` means the reviewed reference has no eligible choices. `city` stays null when the source is ambiguous, even if there is only one eligible choice. Let the user choose their locality or enter it manually. These are geographic choices, not mailing-address verification. [G-NAF source, adaptations and licence](https://parseapi.com/legal/attribution#postal-au).

Postal paid Deep includes `currency`, `neighbors`, grouped `tax` and `property_tax: { annual_median }`. Property-tax amounts use `currency`. Tax contains `name`, `rate` and the `rate_state`, `rate_county`, `rate_city` and `rate_special` components in percent. Core provides the postal location answer.

County paid profiles include `property_tax` where supported. It contains `annual_median`, `currency` and `period`: median annual property tax payable on owner-occupied homes in the statistical area. The amount is adjusted to the final year of the reporting period (`YYYY-YYYY`). This is an area statistic, not a rate or an individual property bill. Unsupported, missing and censored estimates are null.

```swift
let place = try await parse.postal("28202", country: "US")
let propertyTax = place?.propertyTax
```

Read `population` as the source's count for that place boundary. Keep missing or null values unknown and preserve a known zero. State district lists include each district's population. Postal nearby and distance detail remains metropolitan associations only. Continent population stays in core.

Point returns the timezone ID with the core location. Its optional Deep adds terrain, compact nearest-city context and supported electoral detail on paid plans. Existing accounts retain their current Deep access. A nearest city is null when none is within 200 km.

Weather returns current conditions by default. Paid deep adds specialist current measurements, forecasts and related detail. On a paid plan, a past `date` adds history for that UTC day alongside current conditions in API 2.1. Earlier contracts require an explicit detail request.

```swift
try await parse.weather(40.7128, -74.006, date: "2026-08-15")
```

Address search uses context from the form: prefer postal, or city and state. An optional end-user `ip` is a locality hint for server-side calls. An empty result explains itself with `reason`: `more_input`, `missing_context` or `no_matches`. With suggestions, reason is null. Older responses may omit it, and future reasons remain strings. Catalog and lookup failures use the existing API errors.

HLR reports two facts from the last check. `assigned` tells you whether the number was assigned. `reachable` tells you whether it could be reached. Either can be true, false or null. Null means the check could not confirm that fact. Results may be cached.

## Included fields

Each lookup automatically returns the fields included in your plan. Use the explicit Email verification method when you want a metered mailbox check. The older Email deep argument still requests that same check.

Country includes `postal_format` and `postal_regex` on every plan without requesting Deep. `postal_format` is an input hint based on one example, not a complete mask. `postal_regex` checks syntax, not whether a code exists or receives mail. Unavailable values are null.

| Operation | Included data and explicit checks |
|---|---|
| IP | Richer IP fields included with a paid plan. No separate check meter. |
| Domain | Registration dates, registrar, status and DNSSEC, included with a paid plan. Use `dns` for DNS records and `mx` for mail routing. |
| Email | Basic validation is separate. Call the explicit verification method for a metered mailbox check. |
| Phone | Numbering-plan state and timezone on paid plans in the same pooled request. Existing accounts retain their current Deep access. |
| Postal, Country, State, City, County | Geographic profiles on paid plans. Collections keep deep on each record. |
| Industry, Name, Weather | Richer reference/profile facts on paid plans. |
| Time, Date, Emoji | Optional detail on paid plans in the same pooled request. Existing accounts retain their current Deep access. |
| Language | The lookup includes the language facts. |
| Point | Terrain, compact nearest-city context and supported electoral detail on paid plans in the same pooled request. Existing accounts retain their current Deep access. The timezone ID is Core. |
| Carrier, HLR | Place or network details included in the same metered lookup. |

Use `domain` to check registration. `registered` is `true`, `false`, or `nil` when unknown. Missing or null DNSSEC is unknown, while `false` is a known unsigned observation. The existing `domainResult` method and model remain available.

Explicit Email verification includes mailbox status and the reason for the result, plus a suggested first name, no-reply flag, plus-address tag and mail service. The suggested name is not a verified identity. Unavailable details are null.

Reasons include `accepted`, `invalid_format`, `invalid_domain`, `no_mail_server`, `mailbox_not_found`, `mailbox_disabled`, `mailbox_full`, `catchall`, `disposable`, `temporary_failure`, `rejected` and `unconfirmed`.

Carrier, caller, and HLR are separate metered operations. Choose them explicitly when you need their answers. Ordinary lookups retry twice by default. Metered checks use one attempt by default. Setting retries explicitly can repeat paid usage.

Read available fields directly from the resource. A returned null means unknown. False and zero are values.

```swift
let place = try await parse.postal("28202", country: "US")
let profile = try await parse.postal("28202", country: "US")
let population = profile?.population
let cities = try await parse.citySearch("char")
let cityPopulation = cities.cities.first??.population
```

Metered checks require a secret key on a server. App keys can request paid-plan enrichment when their team has access.

```swift
let ip = try await parse.ip("52.94.76.10")
if ip?.datacenter == true {
    // datacenter IP
}
```

## Errors

Every non-2xx response throws a `ParseAPIError` with `status`, `code`, `docs`, and `requestId`, plus nullable `retryAfter` header metadata. Branch on `code`.

```swift
do {
    _ = try await parse.city("atlantis")
} catch let error as ParseAPIError where error.code == "not_found" {
    // no such city
}
```

## Options

```swift
let parse = try ParseAPI(
    "parse_app_...",
    appId: "com.example.weather", // sent as X-App-Id, defaults to your bundle identifier
    timeout: 10,                  // per-attempt timeout in seconds
    retries: nil                  // use the retry default for each endpoint
)
```

Ordinary lookups retry up to twice on network failures, 429, 500, 502, 503, and 504. Carrier, caller, HLR, and Email verification lookups do not retry automatically. Address deep also uses zero retries, reserved for future verification. An explicit `retries` value applies to every lookup, including metered requests. A retry may count as another lookup.

Automatic retries honor numeric and HTTP-date `Retry-After` values up to five seconds. A longer server wait returns the original API error immediately, with the raw header in `retryAfter`, so the application can schedule a later attempt. Missing or invalid headers use ordinary backoff.

Cancelled tasks stop the lookup and are not retried. Redirects are returned as errors.

Requires Swift 6.0 or later. iOS 15, macOS 12, watchOS 8, tvOS 15. Foundation only, zero dependencies.

## Docs

Full field reference for every endpoint: [parseapi.com/docs](https://parseapi.com/docs)

## Compatibility checks

Run `swift test` and `python3 scripts/check-api.py` before a release. The API check compares compiler-exported declarations with `api/ParseAPI.api`. Use `python3 scripts/check-api.py --update` only after reviewing an intentional API addition.

Pushes and pull requests run the tests on Swift 6.0 and 6.3.3. The API check uses Swift 6.3.3, the compiler used for the baseline. Device-platform validation remains a release check.

## Card

Send 2-11 leading digits as a string. Core returns `bin`, `brand`, `brand_name`
and a CDN SVG `logo`. Brand detection uses reviewed network rules independently
of issuer records. Unknown or ambiguous prefixes return null brand fields and a
generic logo; a known network without reviewed artwork also uses the generic logo.

Optional Deep adds `prefix`, `issuer`, `country`, `type` and `prepaid` on paid plans
in the same pooled request. Existing accounts retain their current Deep access.
Requested but locked Deep is `{}`. Six or more digits enable directory
matching. With Deep access, fewer digits return all-null Deep fields. Compare `prefix` with
`bin`: equal is an exact recorded match; shorter is broader; null is no match.
The longest row wins, including null fields. `prepaid: null` means unknown, not
false. This is partial reference data, not card validity or payment acceptance.

```swift
let card = try await parse.card("51")
print(card.logo)
let details = try await parse.card("43737400")
print(details?.prefix as Any)
```

Leading zeros are preserved. Only ASCII spaces, tabs, CR, LF and hyphens are
removed; raw input is limited to 64 characters. Invalid prefixes are rejected
before dispatch, accepted input is forwarded unchanged. Never send a full card number.

## Stack

```swift
let result = try await parse.stack("example.com")
```

Pass a public hostname without a scheme, path, port or IP address. Stack returns the homepage URL and `checked_at` time, then eight technology arrays: `cms`, `servers`, `frameworks`, `ecommerce`, `analytics`, `chat`, `payments` and `hosting`. Each entry contains a `technology` code, name and nullable version. Multiple CMSs or servers remain separate entries. Empty arrays mean no matches on the checked homepage. An unsuccessful check returns null arrays and a null `checked_at`.

Stack checks static homepage HTML and response headers. Detections describe the checked homepage.

The complete technology result is included in the core response. Successful checks may be reused for up to 24 hours. `pretty` optionally formats the wire JSON. Each Stack lookup counts toward your plan's request allowance.

Stack defaults to 35 seconds per attempt so a first scan has time to finish. Other lookups retain their 10-second default. An explicit client timeout takes precedence.

## Emoji catalog additions

Resolve Unicode emoji or a named shortcode, search or browse a bounded catalog,
parse emoji positions in text, and convert between Unicode and a selected shortcode source.
The ordinary lookup remains four fields:

```http
GET /emoji/rocket
```

```json
{"emoji":"🚀","name":"Rocket","shortcodes":[":rocket:","rocket"],"category":"Travel & Places"}
```

Read Unicode facts, keywords, tone families and available artwork from the Emoji result.
Artwork is keyed by style: `artwork.openmoji.svg` is the SVG URL, and
`artwork.openmoji.png["72"]` is the 72x72 PNG URL (use your language's map
access syntax). The same shape applies to `noto` and `twemoji`. Missing styles
and formats are omitted. URLs pin immutable artwork editions and retain their bytes.
Core values stay unchanged. Text parsing returns `emojis` with UTF-16 `positions`;
conversion returns `text` and unresolved tokens with positions and reasons.

The compact JSON catalog contains offline identity, qualification-form and
shortcode indexes. Use `lang` for localized names and keywords. Metadata and
shared source notices are included in the catalog. Read an individual emoji
with Deep for its artwork links. Artwork supports Google Noto, Twemoji
and OpenMoji, with real SVG/PNG availability and immutable first-party URLs.
A device's emoji font remains the ordinary display.

## Canonical City operations

City search and browse return `cities`. Nearby returns `nearby`. Follow the complete `next` path on the same API origin to continue a page.

```swift
let page = try await parse.citySearchList("Viena", options: CityCollectionOptions(match: "fuzzy", maxDistance: 1))
let children = try await parse.cityChildren("city_7aj899nvwyku")
let distance = try await parse.cityDistance("city_7aj899nvwyku", "city_7aj899nvwyku")
```

Explicit resource and search-list/nearby-list methods return City records with the stable key in `city`. Existing classic methods keep their published return types. Country inclusion/exclusion sets, timezone sets, inclusive population and meter-elevation bounds, stored-center `bbox` and signed multi-key sorting are available for collections. Unknown numeric facts do not match range filters.

Search defaults to prefix matching. Exact and fuzzy matching are explicit; fuzzy accepts maximum edit distance 1 or 2 and returns `match` evidence (`type`, `source`, `value`, `language`, `edit_distance`). Review a fuzzy choice before storing its ID.

Reviewed children, ancestors and siblings use canonical lists with partial relationship coverage. Empty data does not prove there are no geographic relatives. Children/siblings accept page controls; ancestors do not. Distance reports great-circle kilometers and miles between stored centers: zero is known zero, null is unknown, and it does not imply travel time or containment.

Strict `ambiguity=error` can return HTTP 409 `ambiguous_city` with up to two safe candidate identities. The existing error constructor and unrelated error metadata are preserved; candidates are retained only for that status/code and never contain Deep. GeoJSON is available through HTTP; these typed City list methods do not return GeoJSON.

Reviewed name forms:

```swift
let city = try await parse.city(id: "city_7aj899nvwyku")
```

Coverage by country and available fields is described at https://parseapi.com/city#coverage.

Read reviewed official name forms from `name_romanized` and `romanization_language` (camelCase in Swift/Kotlin). Current reviewed forms cover 20 Japanese whole-city aliases in ja-Latn. Missing or conflicting forms stay null; ASCII folding is not substituted for an official form.

Conditional `If-None-Match` reads and GeoJSON currently use HTTP directly. A matching City ETag returns 304 without a body; ordinary billing and rate limits apply. These JSON client methods do not supply conditional-cache handling.

## ISO code fields

ISO representations use explicit JSON names. Primary codes remain `country`,
`state`, `language` and `currency`. Existing native members keep their source
compatibility through these wire mappings:

| Fact | JSON field | Native member |
| --- | --- | --- |
| Country or Language three-letter code | `iso_alpha3` | `iso3` |
| Country numeric code | `iso_numeric` | `numeric` |
| Full subdivision code, such as `US-CA` | `iso_code` | `isoCode` |
| Currency numeric code | `iso_numeric` | `isoNumeric` |

Response decoders accept the current and earlier wire spellings. An explicit
current null keeps its meaning when an earlier spelling also appears.
JSON encoding uses the canonical ISO field names.

IP paid Deep includes supported approximate location, `state_name`, `postal`, `latitude`, `longitude`, `timezone`, routed `network`, `asn_type` and public `proxy` status. Missing facts remain null. Coordinates describe range geography, not device GPS. `asn_type` classifies the origin network, not subscriber connection technology. Proxy/VPN false means unlisted. Optional fields are omitted without the requested detail or access.

## API versions

This SDK sends `X-API-Version: 2.5.0` on lookups and retries. Existing installations keep the version their installed SDK selects.

State and County use `iso_code` for the full ISO 3166-2 code of the exact returned place, including County items in State lists. A null means unassigned or unknown. National `state` and `county` identifiers are unchanged. Earlier State ISO wire spellings remain readable. Native legacy read adapters use the canonical value, and encoding uses only `iso_code`.

Use `level` to filter cities, `datetime` to select a time, and `to` for one or more destination zones. City returns `next` automatically. The timezone catalog returns `zones` on every lookup. Earlier SDK spellings remain accepted for compatibility.

When upgrading to 2.4, read Company's `founded` as a year, Domain's `registered` as true, false or unknown, and Time's `to` as an array of destinations. Company, City and Emoji pagination return the next request path in `next`. A null path ends the results.

The team setting in [Dashboard API version](https://parseapi.com/dashboard/versions) is the default for requests without a version header. This SDK's header takes precedence without changing that saved default. Existing published packages keep their documented behavior.

Test the new SDK dependency in staging, then deploy the same locked dependency with your application code and existing production key. A newer SDK can select a newer API contract, so review their migration notes before upgrading. Rolling back the code and dependency restores the contract selected by that SDK release. If the older SDK does not send a version header, its requests use the team default, which must stay unchanged through that rollback window.

Keep the package version locked in your dependency configuration or lockfile. Each published SDK version selects its documented API contract. Review the migration notes before upgrading. See [API versions and migration](https://parseapi.com/docs/versioning).

Outside an app, the client can read `PARSEAPI_KEY` from the environment when you omit the key.

### Follow an IP to its city

In HTTP 2.5.0, display `cityName` (the JSON field `city_name`) and use `city` for lookup when an IP result includes city detail. Pass a non-null `city` directly to the City lookup. The City response returns the same key in `city` and the display name in `name`. When only the name is known, `city` is null. Free keyed IP lookups omit both fields. HTTP 2.4.0 callers continue to receive the IP label in `city` and the City key in `id`.

In 2.5, Address, Carrier and company addresses also use `city_name` for display and `city` for lookup. Carrier describes the number's rate center. A null key means there is no verified link. Point uses `nearest.city`, Time uses `location.city`, and capitals and county seats use `capital.city` and `seat.city`. City lists use `city` and `parent.city`. Company profiles, search results and lookup choices use `company`. Follow `parent.company` for the parent profile. Earlier clients keep their existing fields.

The decoder reads older IDs into these same properties. When upgrading, replace reads of `id` with `city` or `company`, `parentId` with `parent.city`, and `point.city.id` with `point.nearest.city`. Check optional values before following a link.

Postal 2.5 uses the same City key. For example, `/postal/1011AB?country=NL` returns `city: "city_9zs9vgmwsdqp"` and `city_name: "Amsterdam"`. Display `city_name` or its native form, `city_name_local`. A null key means the locality has no verified City link. Nearby results, distance endpoints and Australian locality options also use `city` and `city_name`. In 2.4, Postal uses `city` for the label and `city_local` for its native form.

### County migration

Use County methods and the `county`, `county_name`, `county_name_local`, `counties` and State `iso_code` fields. This is a breaking field-read migration. Earlier published packages retain their documented contract and saved account defaults stay unchanged.

### Capital coordinate migration

Country and State capital coordinates use `latitude` and `longitude`. Update
`capital.lat` and `capital.lon` reads to `capital.latitude` and
`capital.longitude` when adopting this release.

### Postal and Weather migration

Postal `property_tax` uses `PostalPropertyTax`. Its known `annual_median`
remains available when currency and period are absent. Update explicit tax-type
annotations; optional legacy currency/period members retain supplied older facts.
Currency context stays on Postal Deep. County's full tax model is unchanged.

Weather minute rates use `precipitation_rate` / `precipitation_rate_in` in JSON
and `precipitationRate` / `precipitationRateIn` in this SDK (mm/hour and inches/hour).
Update old minute member reads. Decoders accept the earlier minute wire names
during rollout, with canonical presence and null taking priority; encoding uses
only canonical names. Historical `precipitation` / `precipitation_in` are amounts
and remain unchanged. Already installed older SDKs do not gain these reader fixes.

### API 2.1 upgrade

API 2.1 Time returns the clock first and the matched place in `location`. Read that place directly. Use `location.candidates` for unresolved choices. Unused `resolution` is absent. City matches keep the match kind, text and language without the source category or spelling score. Holiday JSON keeps scope and completeness without calendar hashes. Explicitly selected work-profile pins remain.

API 2.1 moved optional detail onto each resource. Read `population` instead of `deep.population`. In 2.4 eligible detail is automatic. A returned null still means unknown. UserAgent returns `client`, `device` and `os`. Each is an object or null. Postal tax is one `tax` object. Specialist Weather measurements live in `current`. Metered Carrier and HLR return the complete purchased result. In 2.4 HLR, read `assigned` for the former `live` field and `reachable` for `connected`.

Use `try await parse.emailVerify(email)` for mailbox verification. It uses GET `/email/verify?email=person%40example.com` by default, with no automatic retries. The SDK chooses POST before dispatch for inputs that cannot safely fit in a URL. Existing POST requests remain supported. The earlier Email deep argument is accepted only as a migration alias for that same operation. App keys receive `permission_denied`. Bulk exports retain their existing column names and saved-job recovery.

**Upgrading from 2.0** requires updating your application's field reads alongside the SDK. Existing factories remain available. Email verification includes basic validation. Carrier and HLR include their detail in the original request. Preserve missing values, `null`, `false` and `0`.
