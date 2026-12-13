import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// An explicit location input. Unknown or ambiguous locations keep clock fields null.
public enum TimeSource: Sendable {
	case ip(String)
	case city(String, country: String? = nil, state: String? = nil)
	case country(String)
	case iata(String)
	case icao(String)
	case unlocode(String)
	case address(String, country: String, state: String? = nil)
}

/// Filters the serving timezone catalog at one instant.
public struct TimeZonesOptions: Sendable {
	public var country: String?
	public var area: String?
	public var offset: String?
	public var abbreviation: String?
	public var dst: Bool?
	public var observesDst: Bool?
	public var datetime: String?
	@available(*, deprecated, renamed: "datetime")
	public var at: String? { get { datetime } set { datetime = newValue } }
	public var details: Bool
	public var sort: String?
	public init(country: String? = nil, area: String? = nil, offset: String? = nil, abbreviation: String? = nil, dst: Bool? = nil, observesDst: Bool? = nil, at: String? = nil, details: Bool = false, sort: String? = nil) {
		self.country = country; self.area = area; self.offset = offset; self.abbreviation = abbreviation
		self.dst = dst; self.observesDst = observesDst; self.datetime = at; self.details = details; self.sort = sort
	}
	public init(country: String? = nil, area: String? = nil, offset: String? = nil, abbreviation: String? = nil, dst: Bool? = nil, observesDst: Bool? = nil, datetime: String, details: Bool = false, sort: String? = nil) {
		self.init(country: country, area: area, offset: offset, abbreviation: abbreviation, dst: dst, observesDst: observesDst, at: datetime, details: details, sort: sort)
	}
}

/// Public identity fields of an exact lookup choice.
public struct LookupMatch: Decodable, Sendable {
	public let company: String?
	public let city: String?
	public let name: String?
	public let nameLocal: String?
	public let country: String?
	public let countryName: String?
	public let state: String?
	public let stateName: String?
	public let type: String?
	public let county: String?
	public let emoji: String?
}

/// Every non-2xx response from the API. Branch on `code`, never on `message`.
public struct ParseAPIError: Error, LocalizedError, Sendable {
	/// HTTP status. 0 for a construction error.
	public let status: Int
	/// Machine-readable error code, e.g. "not_found", "invalid_api_key", "rate_limited".
	public let code: String
	public let message: String
	/// Link to the docs section for this error.
	public let docs: String?
	/// Send this if you contact support.
	public let requestId: String?
	/// Raw Retry-After response header, when supplied.
	public let retryAfter: String?

	/// Structured HTTP409 ambiguity identities only.
	public internal(set) var matches: [LookupMatch]? = nil
	public internal(set) var countries: [String]? = nil
	public internal(set) var candidates: [CityAmbiguityCandidate]? = nil

	init(status: Int, code: String, message: String, docs: String?, requestId: String?, retryAfter: String? = nil) {
		self.status = status; self.code = code; self.message = message
		self.docs = docs; self.requestId = requestId; self.retryAfter = retryAfter
	}

	public var errorDescription: String? { message }
}

/// Transport hook for tests and instrumentation. Takes the prepared request,
/// returns the raw body and response.
public typealias ParseAPITransport = @Sendable (URLRequest) async throws -> (Data, HTTPURLResponse)

// API requests carry credentials. Surface 3xx responses through the usual error
// path instead of forwarding the request to a different destination.
final class ParseAPIRedirectDelegate: NSObject, URLSessionTaskDelegate {
	func urlSession(_ session: URLSession, task: URLSessionTask,
		willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest,
		completionHandler: @escaping @Sendable (URLRequest?) -> Void) {
		completionHandler(nil)
	}
}

/// ParseAPI client. One instance keeps one connection pool alive.
///
///     let parse = try ParseAPI("parse_app_...")
///     let ip = try await parse.ip("8.8.8.8")
public final class ParseAPI: Sendable {
	static let version = "1.16.0"
	// The response types' wire contract. Changes require a reviewed major SDK release.
	private static let apiVersion = "2.5.0"
	private static let retryStatus: Set<Int> = [429, 500, 502, 503, 504]
	private static let retryAfterCapSeconds: Double = 5

	private let key: String
	private let appId: String?
	private let baseURL: String
	private let timeout: TimeInterval
	private let timeoutConfigured: Bool
	private let retries: Int?
	private let transport: ParseAPITransport
	private let ownedSession: URLSession?

	/// Creates a client with operation defaults: 35 seconds for Stack, 10 for other lookups.
	public convenience init(
		_ key: String? = nil,
		appId: String? = Bundle.main.bundleIdentifier,
		baseURL: String? = nil,
		retries: Int? = nil,
		transport: ParseAPITransport? = nil
	) throws {
		try self.init(key, appId: appId, baseURL: baseURL, timeout: 10, timeoutConfigured: false, retries: retries, transport: transport)
	}

	/// - Parameters:
	///   - key: API key. Falls back to the PARSEAPI_KEY environment variable.
	///   - appId: App identity sent as X-App-Id, matched against the key's app-id
	///     list for app keys. Defaults to the bundle identifier. Secret keys ignore it.
	///   - baseURL: Override https://api.parseapi.com (tests, canaries).
	///     Also read from PARSEAPI_BASE_URL.
	///   - timeout: Explicit per-attempt timeout in seconds, applied to every operation.
	///   - retries: Retries after the first attempt on network errors / 429 / 5xx.
	///     Defaults to 2 for ordinary lookups and 0 for metered lookups.
	///     An explicit count overrides both defaults, 0 disables.
	///   - transport: Custom transport (tests, instrumentation).
	public convenience init(
		_ key: String? = nil,
		appId: String? = Bundle.main.bundleIdentifier,
		baseURL: String? = nil,
		timeout: TimeInterval,
		retries: Int? = nil,
		transport: ParseAPITransport? = nil
	) throws {
		try self.init(key, appId: appId, baseURL: baseURL, timeout: timeout, timeoutConfigured: true, retries: retries, transport: transport)
	}

	private init(
		_ key: String?, appId: String?, baseURL: String?, timeout: TimeInterval,
		timeoutConfigured: Bool, retries: Int?, transport: ParseAPITransport?
	) throws {
		// You found Dev. https://parseapi.com/dev
		guard let resolved = key ?? Self.env("PARSEAPI_KEY"), !resolved.isEmpty else {
			throw ParseAPIError(
				status: 0,
				code: "missing_api_key",
				message: "ParseAPI: missing API key. Pass one or set PARSEAPI_KEY.",
				docs: nil,
				requestId: nil
			)
		}
		guard timeout.isFinite, timeout > 0, retries == nil || retries! >= 0 else {
			throw Self.invalidConfiguration("timeout must be finite and positive, retries must be nonnegative")
		}
		self.key = resolved
		self.appId = appId
		var base = baseURL ?? Self.env("PARSEAPI_BASE_URL") ?? "https://api.parseapi.com"
		while base.hasSuffix("/") { base.removeLast() }
		guard let url = URLComponents(string: base), ["http", "https"].contains(url.scheme?.lowercased() ?? ""),
			let host = url.host, !host.isEmpty, url.user == nil, url.password == nil, url.query == nil, url.fragment == nil else {
			throw Self.invalidConfiguration("baseURL must be an absolute HTTP(S) URL without credentials, query, or fragment")
		}
		self.baseURL = base
		self.timeout = timeout
		self.timeoutConfigured = timeoutConfigured
		self.retries = retries
		if let transport {
			self.transport = transport
			self.ownedSession = nil
		} else {
			let session = URLSession(configuration: .ephemeral, delegate: ParseAPIRedirectDelegate(), delegateQueue: nil)
			self.ownedSession = session
			self.transport = { request in
				let (data, response) = try await session.data(for: request)
				guard let http = response as? HTTPURLResponse else {
					throw URLError(.badServerResponse)
				}
				return (data, http)
			}
		}
	}

	deinit {
		ownedSession?.invalidateAndCancel()
	}

	private static func invalidConfiguration(_ message: String) -> ParseAPIError {
		ParseAPIError(status: 0, code: "invalid_configuration", message: message, docs: nil, requestId: nil)
	}

	// Live read via getenv so tests can set and unset between constructions.
	private static func env(_ name: String) -> String? {
		guard let raw = getenv(name) else { return nil }
		return String(cString: raw)
	}

	// MARK: - Methods (mirror routes exactly, flattened like Go)

	/// Look up an IP. Deep enrichment is included with a paid plan, without a separate check meter.
	public func ip(_ ip: String, deep: Bool = false) async throws -> IP {
		try await get("/ip/\(enc(ip))", query: deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func ip(_ ip: String, deep: Bool = false, lang: String?) async throws -> IP {
		try await get("/ip/\(enc(ip))", query: [("lang", lang)] + deepQuery(deep))
	}

	/// Look up the public IP making this request. On a server, this is the server's IP.
	public func ipSelf(deep: Bool = false) async throws -> IP {
		try await get("/ip", query: deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func ipSelf(deep: Bool = false, lang: String?) async throws -> IP {
		try await get("/ip", query: [("lang", lang)] + deepQuery(deep))
	}

	public func continent(_ code: String) async throws -> Continent {
		try await get("/continent/\(enc(code))")
	}
	/// Select translated display names for this request.
	public func continent(_ code: String, lang: String?) async throws -> Continent {
		try await get("/continent/\(enc(code))", query: [("lang", lang)])
	}

	public func continentCountries(_ code: String) async throws -> ContinentCountries {
		try await get("/continent/\(enc(code))/countries")
	}
	/// Select translated display names for this request.
	public func continentCountries(_ code: String, lang: String?) async throws -> ContinentCountries {
		try await get("/continent/\(enc(code))/countries", query: [("lang", lang)])
	}

	public func country(_ code: String, deep: Bool = false) async throws -> Country {
		try await get("/country/\(enc(code))", query: deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func country(_ code: String, deep: Bool = false, lang: String?) async throws -> Country {
		try await get("/country/\(enc(code))", query: [("lang", lang)] + deepQuery(deep))
	}






	public func countryStates(_ code: String) async throws -> CountryStates {
		try await get("/country/\(enc(code))/states")
	}
	/// Select translated display names for this request.
	public func countryStates(_ code: String, lang: String?) async throws -> CountryStates {
		try await get("/country/\(enc(code))/states", query: [("lang", lang)])
	}

	public func state(_ code: String, country: String? = nil, deep: Bool = false) async throws -> State {
		try await get("/state/\(enc(code))", query: [("country", country)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func state(_ code: String, country: String? = nil, deep: Bool = false, lang: String?) async throws -> State {
		try await get("/state/\(enc(code))", query: [("lang", lang)] + [("country", country)] + deepQuery(deep))
	}

	public func stateCounties(_ code: String, country: String? = nil, deep: Bool = false) async throws -> StateCounties {
		try await get("/state/\(enc(code))/counties", query: [("country", country)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func stateCounties(_ code: String, country: String? = nil, deep: Bool = false, lang: String?) async throws -> StateCounties {
		try await get("/state/\(enc(code))/counties", query: [("lang", lang)] + [("country", country)] + deepQuery(deep))
	}

	public func county(_ code: String, country: String? = nil, state: String? = nil, deep: Bool = false) async throws -> County {
		try await get("/county/\(enc(code))", query: [("country", country), ("state", state)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func county(_ code: String, country: String? = nil, state: String? = nil, deep: Bool = false, lang: String?) async throws -> County {
		try await get("/county/\(enc(code))", query: [("lang", lang)] + [("country", country), ("state", state)] + deepQuery(deep))
	}

    /// Legacy method spelling; use county(_:country:state:deep:).
    public func district(_ code:String,country:String? = nil,state:String? = nil,deep:Bool = false) async throws -> District {try await county(code,country:country,state:state,deep:deep)}
    public func district(_ code:String,country:String? = nil,state:String? = nil,deep:Bool = false,lang:String?) async throws -> District {try await county(code,country:country,state:state,deep:deep,lang:lang)}
    /// Legacy method spelling; use stateCounties(_:country:deep:).
    public func stateDistricts(_ code:String,country:String? = nil,deep:Bool = false) async throws -> StateDistricts {try await stateCounties(code,country:country,deep:deep)}
    public func stateDistricts(_ code:String,country:String? = nil,deep:Bool = false,lang:String?) async throws -> StateDistricts {try await stateCounties(code,country:country,deep:deep,lang:lang)}

	public func city(_ name: String, country: String? = nil, state: String? = nil, deep: Bool = false) async throws -> City {
		try await get("/city/\(enc(name))", query: [("country", country), ("state", state)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func city(_ name: String, country: String? = nil, state: String? = nil, deep: Bool = false, lang: String?) async throws -> City {
		try await get("/city/\(enc(name))", query: [("lang", lang)] + [("country", country), ("state", state)] + deepQuery(deep))
	}

	/// Pin or refetch a city by its minted id (city_ + 12 chars).
	public func cityId(_ id: String, deep: Bool = false) async throws -> City {
		try await get("/city/id/\(enc(id))", query: deepQuery(deep))
	}

	/// Fetch a city by its stable directory ID.
	@_disfavoredOverload
	public func city(id: String, deep: Bool = false, lang: String? = nil) async throws -> City {
		try await cityId(id, deep: deep, lang: lang)
	}
	/// Select translated display names for this request.
	public func cityId(_ id: String, deep: Bool = false, lang: String?) async throws -> City {
		try await get("/city/id/\(enc(id))", query: [("lang", lang)] + deepQuery(deep))
	}

	public func citySearch(_ query: String, country: String? = nil, state: String? = nil, limit: Int? = nil, deep: Bool = false) async throws -> CitySearch {
		try await get("/city", query: [("q", query), ("country", country), ("state", state), ("limit", limit.map(String.init))] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func citySearch(_ query: String, country: String? = nil, state: String? = nil, limit: Int? = nil, deep: Bool = false, lang: String?) async throws -> CitySearch {
		try await get("/city", query: [("lang", lang)] + [("q", query), ("country", country), ("state", state), ("limit", limit.map(String.init))] + deepQuery(deep))
	}

	public func cityNearest(_ lat: Double, _ lon: Double, deep: Bool = false) async throws -> CityNearest {
		try await get("/city", query: [("lat", num(lat)), ("lon", num(lon))] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	@_disfavoredOverload
	public func cityNearest(latitude: Double, longitude: Double, deep: Bool = false, lang: String? = nil) async throws -> CityNearest {
		try await cityNearest(latitude, longitude, deep: deep, lang: lang)
	}

	public func cityNearest(_ lat: Double, _ lon: Double, deep: Bool = false, lang: String?) async throws -> CityNearest {
		try await get("/city", query: [("lang", lang)] + [("lat", num(lat)), ("lon", num(lon))] + deepQuery(deep))
	}

	@_disfavoredOverload
	public func cityNearby(id: String, radius: Double? = nil, unit: String? = nil, limit: Int? = nil, cursor: String? = nil, page: Bool = false, lang: String? = nil) async throws -> CityNearby {
		try await get("/city/id/\(enc(id))/nearby", query: [("radius", radius.map(num)), ("unit", unit), ("limit", limit.map(String.init)), ("cursor", cursor), ("lang", lang)])
	}

	public func cityNearby(_ name: String, radius: Double? = nil, unit: String? = nil, country: String? = nil, state: String? = nil, limit: Int? = nil, deep: Bool = false) async throws -> CityNearby {
		try await get("/city/\(enc(name))/nearby", query: [
			("radius", radius.map(num)),
			("unit", unit),
			("country", country),
			("state", state),
			("limit", limit.map(String.init)),
		] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func cityNearby(_ name: String, radius: Double? = nil, unit: String? = nil, country: String? = nil, state: String? = nil, limit: Int? = nil, deep: Bool = false, lang: String?) async throws -> CityNearby {
		try await get("/city/\(enc(name))/nearby", query: [("lang", lang)] + [
			("radius", radius.map(num)),
			("unit", unit),
			("country", country),
			("state", state),
			("limit", limit.map(String.init)),
		] + deepQuery(deep))
	}

	/// Opt into type/grain filters, reviewed aliases/hierarchy, or strict name ambiguity.
	public func city(_ name: String, options: CityOptions) async throws -> City {
		try await get("/city/\(enc(name))", query: cityQuery(options, nameMatching: true))
	}

	public func cityId(_ id: String, options: CityOptions) async throws -> City {
		try await get("/city/id/\(enc(id))", query: [("lang", options.lang)] + deepQuery(options.deep))
	}

	@_disfavoredOverload
	public func city(id: String, options: CityOptions) async throws -> City {
		try await cityId(id, options: options)
	}

	public func citySearch(_ query: String, limit: Int? = nil, options: CityOptions) async throws -> CitySearch {
		try await get("/city", query: [("q", query), ("limit", limit.map(String.init))] + cityQuery(options, nameMatching: true, strict: false))
	}

	/// Nearest eligible stored center within 2,000 km, without containment inference.
	@_disfavoredOverload
	public func cityNearest(latitude: Double, longitude: Double, options: CityOptions) async throws -> CityNearest {
		try await cityNearest(latitude, longitude, options: options)
	}

	public func cityNearest(_ lat: Double, _ lon: Double, options: CityOptions) async throws -> CityNearest {
		try await get("/city", query: [("lat", num(lat)), ("lon", num(lon))] + cityQuery(options, nameMatching: false))
	}

	public func cityNearby(_ name: String, radius: Double? = nil, unit: String? = nil, limit: Int? = nil, options: CityOptions) async throws -> CityNearby {
		try await get("/city/\(enc(name))/nearby", query: [("radius", radius.map(num)), ("unit", unit), ("limit", limit.map(String.init))] + cityQuery(options, nameMatching: true))
	}

	/// Browse stored cities. Reuse nextCursor with the same filters, limit and display options.
	public func cityList(limit: Int? = nil, options: CityCollectionOptions = CityCollectionOptions()) async throws -> CityList {
		try await get("/city", query: [("limit", limit.map(String.init))] + cityCollectionQuery(options, nameMatching: false))
	}

	/// Optional collection filters preserve the old search envelope unless paging is requested.
	public func citySearch(_ query: String, limit: Int? = nil, options: CityCollectionOptions) async throws -> CitySearch {
		let parameters = [("q", query), ("match", options.match), ("max_distance", options.maxDistance.map(String.init)), ("limit", limit.map(String.init))] + cityCollectionQuery(options, nameMatching: true)
		if options.match != nil || options.maxDistance != nil { return try await citySpellingSearch(parameters) }
		return try await get("/city", query: parameters)
	}

	/// Country/state select the anchor; collection filters constrain the returned neighbors.
	public func cityNearby(_ name: String, radius: Double? = nil, unit: String? = nil, limit: Int? = nil, options: CityCollectionOptions) async throws -> CityNearby {
		try await get("/city/\(enc(name))/nearby", query: [("radius", radius.map(num)), ("unit", unit), ("limit", limit.map(String.init))] + cityCollectionQuery(options, nameMatching: true, strict: true))
	}

	/// List stored city centers around a coordinate. Distances describe centers, not boundaries.
	@_disfavoredOverload
	public func cityNearbyCoordinates(latitude: Double, longitude: Double, radius: Double? = nil, unit: String? = nil, limit: Int? = nil, options: CityCollectionOptions = CityCollectionOptions()) async throws -> CityNearbyCoordinates {
		try await cityNearbyCoordinates(latitude, longitude, radius: radius, unit: unit, limit: limit, options: options)
	}

	public func cityNearbyCoordinates(_ lat: Double, _ lon: Double, radius: Double? = nil, unit: String? = nil, limit: Int? = nil, options: CityCollectionOptions = CityCollectionOptions()) async throws -> CityNearbyCoordinates {
		try await get("/city", query: [("lat", num(lat)), ("lon", num(lon)), ("nearby", "true"), ("radius", radius.map(num)), ("unit", unit), ("limit", limit.map(String.init))] + cityCollectionQuery(options, nameMatching: false))
	}

    

    

    

    

    

    public func cityChildren(_ id: String, options: CityRelationsOptions = CityRelationsOptions()) async throws -> CityRelations {
        try await get("/city/id/\(enc(id))/children", query: cityRelationsQuery(options))
    }

    public func cityAncestors(_ id: String, options: CityAncestorsOptions = CityAncestorsOptions()) async throws -> CityRelations {
        try await get("/city/id/\(enc(id))/ancestors", query: [("lang", options.lang)] + deepQuery(options.deep))
    }

    public func citySiblings(_ id: String, options: CityRelationsOptions = CityRelationsOptions()) async throws -> CityRelations {
        try await get("/city/id/\(enc(id))/siblings", query: cityRelationsQuery(options))
    }


    /// Great-circle km/miles between stored centers; unknown coordinates remain nil.
    public func cityDistance(_ from: String, _ to: String) async throws -> CityDistance {
        try await get("/city/id/\(enc(from))/distance/\(enc(to))")
    }

    private func cityRelationsQuery(_ options: CityRelationsOptions) -> [(String, String?)] {
        [("limit", options.limit.map(String.init)), ("cursor", options.cursor), ("lang", options.lang)] + deepQuery(options.deep)
    }

	private func cityCollectionQuery(_ options: CityCollectionOptions, nameMatching: Bool, strict: Bool = false) -> [(String, String?)] {
		var query: [(String, String?)] = [
			("country", options.country), ("state", options.state), ("type", options.type), ("level", options.level),
			("aliases", nameMatching && options.aliases ? "true" : nil),
			("ambiguity", nameMatching && strict ? options.ambiguity : nil),
		]
		query.append(contentsOf: [
			("min_population", options.minPopulation.map(String.init)), ("max_population", options.maxPopulation.map(String.init)),
			("bbox", options.bbox), ("sort", options.sort),
		])
		query.append(contentsOf: [
			("countries", options.countries?.joined(separator: ",")), ("exclude_countries", options.excludeCountries?.joined(separator: ",")),
			("timezones", options.timezones?.joined(separator: ",")), ("min_elevation", options.minElevation.map(num)),
			("max_elevation", options.maxElevation.map(num)),
		])
		query.append(contentsOf: [("cursor", options.cursor), ("lang", options.lang)])
		query.append(contentsOf: deepQuery(options.deep))
		return query
	}

	private func cityQuery(_ options: CityOptions, nameMatching: Bool, strict: Bool = true) -> [(String, String?)] {
		[("country", options.country), ("state", options.state), ("type", options.type), ("level", options.level),
		 ("aliases", nameMatching && options.aliases ? "true" : nil),
		 ("ambiguity", nameMatching && strict ? options.ambiguity : nil), ("lang", options.lang)] + deepQuery(options.deep)
	}

	private func citySpellingSearch(_ query: [(String, String?)]) async throws -> CitySearch {
		try await get("/city/search", query: query)
	}

	/// One language by BCP 47 shortest code (en) or ISO 639-3 (eng).
	public func currency(_ code: String, deep: Bool = false) async throws -> Currency {
		try await get("/currency/\(enc(code))", query: deepQuery(deep))
	}

	/// Select translated display names for this request.
	public func currency(_ code: String, deep: Bool = false, lang: String?) async throws -> Currency {
		try await get("/currency/\(enc(code))", query: [("lang", lang)] + deepQuery(deep))
	}

	/// Daily official reference cross rate. Pass date for a past day, amount to convert.
	public func currencyRate(_ base: String, _ quote: String, date: String? = nil, amount: Double? = nil) async throws -> CurrencyRate {
		try await get("/currency/\(enc(base))/\(enc(quote))", query: [("date", date), ("amount", amount.map(num))])
	}

	/// Quote one unit of the source currency in the destination currency.
	@_disfavoredOverload
	public func currencyRate(from base: String, to quote: String, date: String? = nil, amount: Double? = nil) async throws -> CurrencyRate {
		try await currencyRate(base, quote, date: date, amount: amount)
	}

	public func language(_ code: String, deep: Bool = false) async throws -> Language {
		try await get("/language/\(enc(code))", query: deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func language(_ code: String, deep: Bool = false, lang: String?) async throws -> Language {
		try await get("/language/\(enc(code))", query: [("lang", lang)] + deepQuery(deep))
	}

	/// Parse a person's name. Junk input returns valid false, never an error.
	public func name(_ name: String) async throws -> Name {
		try await self.name(name, country: nil)
	}

	public func name(_ name: String, deep: Bool) async throws -> Name {
		try await self.name(name, country: nil, deep: deep)
	}

	/// Country is an ISO2 context for gender, not a nationality claim.
	public func name(_ name: String, country: String?, deep: Bool = false) async throws -> Name {
		try await get("/name/\(enc(name))", query: [("country", country)] + deepQuery(deep))
	}

	/// Name locale selects CLDR formatting rules, default en. Parsing and gender context stay unchanged.
	public func name(_ name: String, country: String? = nil, deep: Bool = false, nameLocale: String?) async throws -> Name {
		try await get("/name/\(enc(name))", query: [("country", country)] + deepQuery(deep) + [("name_locale", nameLocale)])
	}

	/// Look up a postal area. Pass country when known. Check nullable coordinates before another
	/// location lookup.
	public func postal(_ code: String, country: String? = nil, deep: Bool = false) async throws -> Postal {
		try await get("/postal/\(enc(code))", query: [("country", country)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func postal(_ code: String, country: String? = nil, deep: Bool = false, lang: String?) async throws -> Postal {
		try await get("/postal/\(enc(code))", query: [("lang", lang)] + [("country", country)] + deepQuery(deep))
	}

	public func postalNearby(_ code: String, country: String? = nil, radius: Double? = nil, unit: String? = nil, deep: Bool = false) async throws -> PostalNearby {
		try await get("/postal/\(enc(code))/nearby", query: [("country", country), ("radius", radius.map(num)), ("unit", unit)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func postalNearby(_ code: String, country: String? = nil, radius: Double? = nil, unit: String? = nil, deep: Bool = false, lang: String?) async throws -> PostalNearby {
		try await get("/postal/\(enc(code))/nearby", query: [("lang", lang)] + [("country", country), ("radius", radius.map(num)), ("unit", unit)] + deepQuery(deep))
	}

	public func postalDistance(_ from: String, _ to: String, country: String? = nil, deep: Bool = false) async throws -> PostalDistance {
		try await get("/postal/\(enc(from))/distance/\(enc(to))", query: [("country", country)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func postalDistance(_ from: String, _ to: String, country: String? = nil, deep: Bool = false, lang: String?) async throws -> PostalDistance {
		try await get("/postal/\(enc(from))/distance/\(enc(to))", query: [("lang", lang)] + [("country", country)] + deepQuery(deep))
	}

	/// Parse an email and check its format and domain. Deep explicitly requests a metered
	/// deliverability check. Deep checks use one attempt by default. An explicit retry count can
	/// repeat paid usage. Metered checks require a secret key on a server. App keys return empty
	/// deep.
	/// Run one explicit metered mailbox check. App keys receive permission_denied.
	public func emailVerify(_ email: String) async throws -> Email {
		try await get("/email/verify", query: [("email", email)])
	}

	public func email(_ email: String, deep: Bool = false) async throws -> Email {
		if deep { return try await emailVerify(email) }
		return try await get("/email/\(enc(email))")
	}























	/// Parse a phone number and its formats. Pass country for national numbers when needed. Deep
	/// adds numbering-plan location context. Carrier, caller, and HLR are separate metered lookups.
	public func phone(_ number: String, country: String? = nil, deep: Bool = false) async throws -> Phone {
		try await get("/phone/\(enc(number))", query: [("country", country)] + deepQuery(deep))
	}

	/// Request a metered carrier lookup. No automatic retries by default. Use a secret key on a
	/// server. App keys return a 403.
	public func carrier(_ number: String, country: String? = nil, deep: Bool = false) async throws -> Carrier {
		try await get("/carrier/\(enc(number))", query: [("country", country)] + deepQuery(deep))
	}

	/// Request a metered caller-name lookup for a NANP number. No automatic retries by default. Use
	/// a secret key on a server. App keys return a 403.
	public func caller(_ number: String, country: String? = nil) async throws -> Caller {
		try await get("/caller/\(enc(number))", query: [("country", country)])
	}

	/// Look up phone status at the last check. Live means assigned and connected means reachable at
	/// that check. Cached results may be returned. Null means unconfirmed. This check includes network
	/// diagnostics within the same metered lookup. No automatic retries by default. Use a secret key on your server. App keys return 403.
	public func hlr(_ number: String, country: String? = nil, deep: Bool = false) async throws -> HLR {
		try await get("/hlr/\(enc(number))", query: [("country", country)] + deepQuery(deep))
	}

	/// Observe technologies on a public hostname.
	/// Nil collections mean the check did not complete. Empty arrays mean no matches.
	public func stack(_ domain: String, deep: Bool = false, pretty: Bool = false) async throws -> Stack {
		try await get("/stack/\(enc(domain))", query: deepQuery(deep) + [("pretty", pretty ? "true" : nil)])
	}

	/// Check whether a domain is registered. Available registration details include dates, registrar, status and DNSSEC on paid plans.
	public func domain(_ domain: String, deep: Bool = false) async throws -> Domain {
		try await get("/domain/\(enc(domain))", query: deepQuery(deep))
	}

	/// Preserve unknown availability as nil in the same Domain lookup.
	/// The existing domain method retains its nonoptional Bool result and decoding behavior.
	public func domainResult(_ domain: String, deep: Bool = false) async throws -> DomainResult {
		try await get("/domain/\(enc(domain))", query: deepQuery(deep))
	}

	public func asn(_ asn: String) async throws -> ASN {
		try await get("/asn/\(enc(asn))")
	}
	/// Select translated display names for this request.
	public func asn(_ asn: String, lang: String?) async throws -> ASN {
		try await get("/asn/\(enc(asn))", query: [("lang", lang)])
	}


	/// Look up a 2-11 digit card prefix. Preserve leading zeros in the string.
	public func card(_ bin: String) async throws -> Card {
		try await card(bin, deep: false)
	}

	/// Optional recorded issuer details, included on every plan.
	public func card(_ bin: String, deep: Bool) async throws -> Card {
		guard bin.utf16.count <= 64 else {
			throw ParseAPIError(status: 0, code: "invalid_argument", message: "Card requires a 2-11 digit prefix string.", docs: nil, requestId: nil)
		}
		let digits = bin.utf8.filter { ![32, 9, 13, 10, 45].contains($0) }
		guard (2...11).contains(digits.count), digits.allSatisfy({ (48...57).contains($0) }) else {
			throw ParseAPIError(status: 0, code: "invalid_argument", message: "Card requires a 2-11 digit prefix string.", docs: nil, requestId: nil)
		}
		return try await get("/card/\(enc(bin))", query: [("deep", deep ? "true" : nil)])
	}


	/// Published DNS records with TTLs. Omit type to check all supported types.
	/// Type selects the question, including its CNAME chain. Pooled on every plan.
	public func dns(_ domain: String, type: String? = nil) async throws -> DNS {
		try await get("/dns/\(enc(domain))", query: [("type", type)])
	}

	public func mx(_ domain: String) async throws -> MX {
		try await get("/mx/\(enc(domain))")
	}

	/// Parses the given user agent string. It is sent as the User-Agent
	/// header for this one request.
	public func useragent(_ ua: String, deep: Bool = false) async throws -> Useragent {
		try await get("/useragent", query: [("ua", ua)])
	}























	/// US NAICS 2022 definition and hierarchy.
	public func naics(_ code: String, deep: Bool = false) async throws -> NAICS {
		try await industry(code, deep: deep)
	}
	public func naicsSearch(_ query: String, limit: Int? = nil, deep: Bool = false) async throws -> NAICSSearch {
		try await industrySearch(query, limit: limit, deep: deep)
	}

	public func industry(_ code: String, deep: Bool = false) async throws -> Industry {
		try await get("/industry/\(enc(code))", query: deepQuery(deep))
	}

	/// Keyword search. Limit defaults to 10 and accepts 1-50.
	public func industrySearch(_ query: String, limit: Int? = nil, deep: Bool = false) async throws -> IndustrySearch {
		try await get("/industry", query: [("q", query), ("limit", limit.map(String.init))] + deepQuery(deep))
	}



	/// Current local time, UTC by default. With to, offsetless at is source wall time.
	public func time(_ timezone: String? = nil, datetime: String, to: String? = nil, lang: String? = nil, disambiguation: String? = nil) async throws -> Time {
		let path = try timePath(timezone)
		return try await get(path, query: [("datetime", datetime), ("to", to), ("lang", lang), ("disambiguation", disambiguation)])
	}

	public func timeAt(latitude: Double, longitude: Double, datetime: String, to: String? = nil, lang: String? = nil, disambiguation: String? = nil) async throws -> Time {
		try await get("/time", query: [("lat", num(latitude)), ("lon", num(longitude)), ("datetime", datetime), ("to", to), ("lang", lang), ("disambiguation", disambiguation)])
	}

	public func time(source: TimeSource, datetime: String, to: String? = nil, lang: String? = nil, disambiguation: String? = nil) async throws -> Time {
		try await time(source: source, at: datetime, to: to, lang: lang, disambiguation: disambiguation)
	}

	public func timezone(_ id: String, datetime: String, to: String? = nil, lang: String? = nil) async throws -> Timezone {
		try await timezone(id, at: datetime, to: to, lang: lang)
	}

	public func timezoneAt(latitude: Double, longitude: Double, datetime: String, lang: String? = nil) async throws -> Timezone {
		try await timezoneAt(latitude, longitude, at: datetime, lang: lang)
	}

	public func time(_ timezone: String? = nil, at: String? = nil, to: String? = nil, deep: Bool = false) async throws -> Time {
		let path = try timePath(timezone)
		return try await get(path, query: [("datetime", at), ("to", to)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func time(_ timezone: String? = nil, at: String? = nil, to: String? = nil, deep: Bool = false, lang: String?) async throws -> Time {
		let path = try timePath(timezone)
		return try await get(path, query: [("lang", lang)] + [("datetime", at), ("to", to)] + deepQuery(deep))
	}

	/// Current local time at the coordinates, optionally converted to another zone.
	public func timeAt(_ lat: Double, _ lon: Double, at: String? = nil, to: String? = nil, deep: Bool = false) async throws -> Time {
		try await get("/time", query: [("lat", num(lat)), ("lon", num(lon)), ("datetime", at), ("to", to)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	@_disfavoredOverload
	public func timeAt(latitude: Double, longitude: Double, at: String? = nil, to: String? = nil, deep: Bool = false, lang: String? = nil) async throws -> Time {
		try await timeAt(latitude, longitude, at: at, to: to, deep: deep, lang: lang)
	}

	public func timeAt(_ lat: Double, _ lon: Double, at: String? = nil, to: String? = nil, deep: Bool = false, lang: String?) async throws -> Time {
		try await get("/time", query: [("lang", lang)] + [("lat", num(lat)), ("lon", num(lon)), ("datetime", at), ("to", to)] + deepQuery(deep))
	}

	/// Convert offsetless source wall time with compatible, earlier, later, or reject at clock changes. Explicit offsets select the instant directly.
	public func time(_ timezone: String? = nil, at: String? = nil, to: String? = nil, deep: Bool = false, lang: String? = nil, disambiguation: String) async throws -> Time {
		let path = try timePath(timezone)
		return try await get(path, query: [("lang", lang), ("datetime", at), ("to", to), ("disambiguation", disambiguation)] + deepQuery(deep))
	}

	/// Convert offsetless coordinate-local wall time with compatible, earlier, later, or reject at clock changes.
	@_disfavoredOverload
	public func timeAt(latitude: Double, longitude: Double, at: String? = nil, to: String? = nil, deep: Bool = false, lang: String? = nil, disambiguation: String) async throws -> Time {
		try await timeAt(latitude, longitude, at: at, to: to, deep: deep, lang: lang, disambiguation: disambiguation)
	}

	public func timeAt(_ lat: Double, _ lon: Double, at: String? = nil, to: String? = nil, deep: Bool = false, lang: String? = nil, disambiguation: String) async throws -> Time {
		try await get("/time", query: [("lang", lang), ("lat", num(lat)), ("lon", num(lon)), ("datetime", at), ("to", to), ("disambiguation", disambiguation)] + deepQuery(deep))
	}

	/// Convert the same instant to 1-10 destination zones, preserving order and duplicates.
	public func time(_ timezone: String? = nil, at: String? = nil, deep: Bool = false, lang: String? = nil, disambiguation: String? = nil, targets: [String]) async throws -> Time {
		let path = try timePath(timezone)
		return try await get(path, query: [("datetime", at), ("lang", lang), ("disambiguation", disambiguation), ("to", try timeTargets(targets))] + deepQuery(deep))
	}

	/// Convert coordinate-local time to 1-10 zones, preserving order and duplicates.
	@_disfavoredOverload
	public func timeAt(latitude: Double, longitude: Double, at: String? = nil, deep: Bool = false, lang: String? = nil, disambiguation: String? = nil, targets: [String]) async throws -> Time {
		try await timeAt(latitude, longitude, at: at, deep: deep, lang: lang, disambiguation: disambiguation, targets: targets)
	}

	public func timeAt(_ lat: Double, _ lon: Double, at: String? = nil, deep: Bool = false, lang: String? = nil, disambiguation: String? = nil, targets: [String]) async throws -> Time {
		try await get("/time", query: [("lat", num(lat)), ("lon", num(lon)), ("datetime", at), ("lang", lang), ("disambiguation", disambiguation), ("to", try timeTargets(targets))] + deepQuery(deep))
	}

	/// Search serving timezone IDs. Omit query to list all.
	public func timeZones(_ query: String? = nil) async throws -> TimeZones {
		try await timeZones(query, options: TimeZonesOptions())
	}

	/// Filters supported identifiers at one instant. Abbreviations return candidates.
	public func timeZones(_ query: String? = nil, options: TimeZonesOptions) async throws -> TimeZones {
		try await get("/time/zones", query: [("q", query), ("country", options.country), ("area", options.area), ("offset", options.offset), ("abbreviation", options.abbreviation), ("dst", options.dst.map { $0 ? "true" : "false" }), ("observes_dst", options.observesDst.map { $0 ? "true" : "false" }), ("datetime", options.datetime), ("details", options.details ? "true" : nil), ("sort", options.sort)])
	}

	/// Resolve an explicit location and convert its time. Ambiguity remains visible in location.
	public func time(source: TimeSource, at: String? = nil, to: String? = nil, targets: [String]? = nil, deep: Bool = false, lang: String? = nil, disambiguation: String? = nil) async throws -> Time {
		if to != nil && targets != nil {
			throw ParseAPIError(status: 0, code: "invalid_argument", message: "Pass to or targets, not both.", docs: nil, requestId: nil)
		}
		let targetValue = try targets.map { try timeTargets($0) }
		return try await get("/time", query: timeSourceQuery(source) + [("datetime", at), ("to", targetValue ?? to), ("lang", lang), ("disambiguation", disambiguation)] + deepQuery(deep))
	}

	private func timeSourceQuery(_ source: TimeSource) throws -> [(String, String?)] {
		let values: [(String, String?)]
		switch source {
		case .ip(let value): values = [("ip", value)]
		case .city(let value, let country, let state):
			if state != nil && country == nil { throw ParseAPIError(status: 0, code: "invalid_argument", message: "State context requires country.", docs: nil, requestId: nil) }
			values = [("city", value), ("country", country), ("state", state)]
		case .country(let value): values = [("country", value)]
		case .iata(let value): values = [("iata", value)]
		case .icao(let value): values = [("icao", value)]
		case .unlocode(let value): values = [("unlocode", value)]
		case .address(let value, let country, let state): values = [("address", value), ("country", country), ("state", state)]
		}
		if values.contains(where: { $0.1?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true }) {
			throw ParseAPIError(status: 0, code: "invalid_argument", message: "Time source values must not be empty.", docs: nil, requestId: nil)
		}
		return values
	}

	private func timePath(_ timezone: String?) throws -> String {
		if let timezone, ["zones", "help"].contains(timezone.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) {
			throw ParseAPIError(status: 0, code: "invalid_argument", message: "Time source must be an IANA timezone ID. Use timezone discovery to list IDs.", docs: nil, requestId: nil)
		}
		return timezone.map { "/time/\(enc($0))" } ?? "/time"
	}

	private func timeTargets(_ targets: [String]) throws -> String {
		guard (1...10).contains(targets.count), targets.allSatisfy({ !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !$0.contains(",") }) else {
			throw ParseAPIError(status: 0, code: "invalid_argument", message: "Time targets requires 1 to 10 timezone IDs.", docs: nil, requestId: nil)
		}
		return targets.joined(separator: ",")
	}

	/// Look up a named timezone, or convert a wall time with to.
	public func timezone(_ id: String, at: String? = nil, to: String? = nil, deep: Bool = false) async throws -> Timezone {
		try await get("/timezone/\(enc(id))", query: [("datetime", at), ("to", to)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func timezone(_ id: String, at: String? = nil, to: String? = nil, deep: Bool = false, lang: String?) async throws -> Timezone {
		try await get("/timezone/\(enc(id))", query: [("lang", lang)] + [("datetime", at), ("to", to)] + deepQuery(deep))
	}

	/// Coords in, zone out.
	public func timezoneAt(_ lat: Double, _ lon: Double, at: String? = nil, deep: Bool = false) async throws -> Timezone {
		try await get("/timezone", query: [("lat", num(lat)), ("lon", num(lon)), ("datetime", at)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	@_disfavoredOverload
	public func timezoneAt(latitude: Double, longitude: Double, at: String? = nil, deep: Bool = false, lang: String? = nil) async throws -> Timezone {
		try await timezoneAt(latitude, longitude, at: at, deep: deep, lang: lang)
	}

	public func timezoneAt(_ lat: Double, _ lon: Double, at: String? = nil, deep: Bool = false, lang: String?) async throws -> Timezone {
		try await get("/timezone", query: [("lang", lang)] + [("lat", num(lat)), ("lon", num(lon)), ("datetime", at)] + deepQuery(deep))
	}

	public func holiday(_ country: String, year: Int? = nil) async throws -> HolidayYear {
		try await get("/holiday/\(enc(country))", query: [("year", year.map(String.init))])
	}

	/// Calendar facts for a date. Use format to resolve month-first or day-first input.
	public func date(_ date: String, format: String? = nil, to: String? = nil, deep: Bool = false) async throws -> DateInfo {
		try await get("/date/\(enc(date))", query: [("format", format), ("to", to)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func date(_ date: String, format: String? = nil, to: String? = nil, deep: Bool = false, lang: String?) async throws -> DateInfo {
		try await get("/date/\(enc(date))", query: [("lang", lang)] + [("format", format), ("to", to)] + deepQuery(deep))
	}

	/// Today's calendar date in UTC. Pass to for the signed day difference.
	public func dateToday(to: String? = nil, deep: Bool = false) async throws -> DateInfo {
		try await get("/date", query: [("to", to)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func dateToday(to: String? = nil, deep: Bool = false, lang: String?) async throws -> DateInfo {
		try await get("/date", query: [("lang", lang)] + [("to", to)] + deepQuery(deep))
	}

	/// One date. A covered date that is not a holiday answers holiday nil.
	public func holidayMonth(_ country: String, _ month: String) async throws -> HolidayYear {
        try await get("/holiday/\(enc(country))/\(enc(month))")
    }

    public func holidayDate(_ country: String, _ date: String) async throws -> HolidayDate {
		try await get("/holiday/\(enc(country))/\(enc(date))")
	}

	@_disfavoredOverload
	public func elevation(latitude: Double, longitude: Double) async throws -> Elevation {
		try await elevation(latitude, longitude)
	}

	public func elevation(_ lat: Double, _ lon: Double) async throws -> Elevation {
		try await get("/elevation", query: [("lat", num(lat)), ("lon", num(lon))])
	}

	/// Resolve the country, state, district and timezone at coordinates. Eligible plans include terrain and compact
	/// nearest-city context on every plan. The timezone ID stays in core. The nearest city is null
	/// when none is within 200 km.
	public func point(_ lat: Double, _ lon: Double, deep: Bool = false) async throws -> Point {
		try await get("/point", query: [("lat", num(lat)), ("lon", num(lon))] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	@_disfavoredOverload
	public func point(latitude: Double, longitude: Double, deep: Bool = false, lang: String? = nil) async throws -> Point {
		try await point(latitude, longitude, deep: deep, lang: lang)
	}

	public func point(_ lat: Double, _ lon: Double, deep: Bool = false, lang: String?) async throws -> Point {
		try await get("/point", query: [("lang", lang)] + [("lat", num(lat)), ("lon", num(lon))] + deepQuery(deep))
	}

	/// Get current conditions in metric and imperial units. Eligible plans include specialist current
	/// measurements, forecasts and related detail. A date selects a past UTC day (YYYY-MM-DD)
	/// in history alongside current conditions.
	@_disfavoredOverload
	public func weather(latitude: Double, longitude: Double, deep: Bool = false, date: String? = nil) async throws -> Weather {
		try await weather(latitude, longitude, deep: deep, date: date)
	}

	public func weather(_ lat: Double, _ lon: Double, deep: Bool = false, date: String? = nil) async throws -> Weather {
		try await get("/weather", query: [("lat", num(lat)), ("lon", num(lon)), ("date", date)] + deepQuery(deep))
	}

	public func emoji(_ emoji: String, deep: Bool = false) async throws -> Emoji {
		try await get("/emoji/\(enc(emoji))", query: deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func emoji(_ emoji: String, deep: Bool = false, lang: String?) async throws -> Emoji {
		try await get("/emoji/\(enc(emoji))", query: [("lang", lang)] + deepQuery(deep))
	}

	public func emoji(_ emoji: String, deep: Bool = false, lang: String? = nil, shortcodeSource: String) async throws -> Emoji {
		try await get("/emoji/\(enc(emoji))", query: [("lang", lang), ("shortcode_source", shortcodeSource)] + deepQuery(deep))
	}

	public func emojiSearch(_ query: String, limit: Int? = nil, deep: Bool = false) async throws -> EmojiSearch {
		try await get("/emoji", query: [("q", query), ("limit", limit.map(String.init))] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	public func emojiSearch(_ query: String, limit: Int? = nil, deep: Bool = false, lang: String?) async throws -> EmojiSearch {
		try await get("/emoji", query: [("lang", lang)] + [("q", query), ("limit", limit.map(String.init))] + deepQuery(deep))
	}


	public func emojiSearch(_ query: String, options: EmojiSearchOptions) async throws -> EmojiSearch {
		try await get("/emoji", query: [("q", query)] + emojiQuery(options))
	}

	public func emojiBrowse(_ options: EmojiBrowseOptions = .init()) async throws -> EmojiBrowse {
		try await get("/emoji", query: emojiQuery(options))
	}

	/// Compact filtered JSON export for offline use.
	public func emojiCatalog(_ options: EmojiCatalogOptions = .init()) async throws -> EmojiCatalog {
		try await get("/emoji/catalog", query: [("lang", options.lang), ("category", options.category), ("subcategory", options.subcategory), ("version", options.version), ("max_version", options.maxVersion), ("include_skin_tones", options.includeSkinTones.map { $0 ? "true" : "false" })])
	}
	public func emojiConvert(_ text: String, direction: String, shortcodeSource: String = "cldr") async throws -> EmojiConversion {
		try await get("/emoji/convert", query: [("text",text),("direction",direction),("shortcode_source",shortcodeSource)])
	}

	

	public func emojiCategories() async throws -> EmojiCategories {
		try await get("/emoji/categories")
	}

	/// Positions use UTF-16 code units; end is exclusive.
	public func emojiParse(_ text: String, deep: Bool = false, lang: String? = nil) async throws -> EmojiParse {
		try await get("/emoji/parse", query: [("text", text), ("lang", lang)] + deepQuery(deep))
	}

	private func emojiQuery(_ options: EmojiSearchOptions) -> [(String, String?)] {
		[("lang", options.lang), ("limit", options.limit.map(String.init)), ("category", options.category), ("subcategory", options.subcategory), ("version", options.version), ("max_version", options.maxVersion), ("include_skin_tones", options.includeSkinTones.map { $0 ? "true" : "false" }), ("offset", options.offset.map(String.init))] + deepQuery(options.deep)
	}

	public func address(_ address: String, country: String? = nil, deep: Bool = false) async throws -> Address {
		try await get("/address/\(enc(address))", query: [("country", country)] + deepQuery(deep))
	}

	/// Find address suggestions using the context supplied. Prefer postal, or city and state, from the
	/// form; ip is an optional end-user locality hint for server-side calls. An empty result has
	/// reason more_input, missing_context or no_matches. Suggestions have reason null. Operational
	/// failures are errors.
	public func addressSearch(_ query: String, country: String? = nil, postal: String? = nil, city: String? = nil, state: String? = nil, ip: String? = nil) async throws -> AddressSearch {
		try await get("/address", query: [("q", query), ("country", country), ("postal", postal), ("city", city), ("state", state), ("ip", ip)])
	}

	@available(*, deprecated, message: "Use companySearch and company(id:).")
	public func company(_ number: String, country: String? = nil, deep: Bool = false) async throws -> Company {
		try await get("/company/\(enc(number))", query: [("country", country)] + deepQuery(deep))
	}
	/// Select translated display names for this request.
	@available(*, deprecated, message: "Use companySearch and company(id:).")
	public func company(_ number: String, country: String? = nil, deep: Bool = false, lang: String?) async throws -> Company {
		try await get("/company/\(enc(number))", query: [("lang", lang)] + [("country", country)] + deepQuery(deep))
	}

	/// Retrieve a directory profile by stable co_ ID. Available detail is included in the same request.
	/// National company-number validation remains company(_:country:deep:).
	public func companyId(_ id: String, deep: Bool = false) async throws -> CompanyProfile {
		try await get("/company/id/\(enc(id))", query: deepQuery(deep))
	}

	/// Fetch a company by its stable directory ID.
	@_disfavoredOverload
	public func company(id: String, deep: Bool = false) async throws -> CompanyProfile {
		try await companyId(id, deep: deep)
	}

	/// Use one selector or a country filter; the API validates combinations.
	/// Reuse cursor with the same selector, filters and limit. Deep belongs to each profile.
	public func companySearch(query: String? = nil, domain: String? = nil, ticker: String? = nil,
		identifier: String? = nil, country: String? = nil, exchange: String? = nil,
		authority: String? = nil, limit: Int? = nil, cursor: String? = nil, deep: Bool = false) async throws -> CompanySearch {
		try await companySearch(query: query, domain: domain, ticker: ticker, identifier: identifier,
			country: country, exchange: exchange, authority: authority, limit: limit, cursor: cursor,
			deep: deep, industry: nil, industryType: nil)
	}

	/// Discover or narrow candidates by exact industry: pair a four-digit SIC string with industryType "sic".
	/// The required industry label preserves the original method's function-reference signature.
	public func companySearch(query: String? = nil, domain: String? = nil, ticker: String? = nil,
		identifier: String? = nil, country: String? = nil, exchange: String? = nil,
		authority: String? = nil, limit: Int? = nil, cursor: String? = nil, deep: Bool = false,
		industry: String?, industryType: String? = nil) async throws -> CompanySearch {
		try await get("/company", query: [("q", query), ("domain", domain), ("ticker", ticker),
			("identifier", identifier), ("country", country), ("exchange", exchange),
			("authority", authority), ("limit", limit.map(String.init)), ("cursor", cursor),
			("industry", industry), ("industry_type", industryType)] + deepQuery(deep))
	}


	// MARK: - Transport

	private func enc(_ value: String) -> String {
		value.addingPercentEncoding(withAllowedCharacters: .parseAPIUnreserved) ?? value
	}

	private func num(_ value: Double) -> String {
		// Whole numbers print without a trailing .0 so URLs stay clean.
		value == value.rounded() && abs(value) < 1e15
			? String(Int64(value))
			: String(value)
	}

	private func deepQuery(_ deep: Bool) -> [(String, String?)] {
		deep ? [("deep", "true")] : []
	}

	public func continents() async throws -> [String: JSONValue] {
		try await get("/continent")
	}

	public func countries() async throws -> [String: JSONValue] {
		try await get("/country")
	}

	public func account() async throws -> [String: JSONValue] {
		try await get("/account")
	}

	public func companyDomain(_ domain: String) async throws -> CompanyProfile {
		try await get("/company/domain/\(enc(domain))")
	}

	public func companyTicker(_ ticker: String, exchange: String? = nil) async throws -> CompanyProfile {
		try await get("/company/ticker/\(enc(ticker))", query: [("exchange", exchange)])
	}

	public func companyCik(_ cik: String) async throws -> CompanyProfile {
		try await get("/company/cik/\(enc(cik))")
	}

	public func languageDetect(_ text: String) async throws -> [String: JSONValue] {
		try await get("/language/detect", query: [("text", text)])
	}

	public func holidayCalendar(_ country: String, year: Int, region: String? = nil) async throws -> [String: JSONValue] {
		try await get("/holiday/\(enc(country))/calendar", query: [("year", String(year)), ("region", region)])
	}

	public func holidayRange(_ country: String, fromDate: String, toDate: String, region: String? = nil) async throws -> [String: JSONValue] {
		try await get("/holiday/\(enc(country))/range", query: [("from", fromDate), ("to", toDate), ("region", region)])
	}

	public func holidayWorkdays(_ country: String, fromDate: String, toDate: String, weekend: String, region: String? = nil) async throws -> [String: JSONValue] {
		try await get("/holiday/\(enc(country))/workdays", query: [("from", fromDate), ("to", toDate), ("weekend", weekend), ("region", region)])
	}

	public func holidayBusinessDate(_ country: String, startDate: String, businessDays: Int, weekend: String, region: String? = nil) async throws -> [String: JSONValue] {
		try await get("/holiday/\(enc(country))/business-date", query: [("start_date", startDate), ("business_days", String(businessDays)), ("weekend", weekend), ("region", region)])
	}

	public func preflight(_ input: [String: JSONValue]) async throws -> [String: JSONValue] {
		try await get("/agent/preflight", body: JSONEncoder().encode(input))
	}

	public func taskCreate(_ input: [String: JSONValue], requestId: String) async throws -> [String: JSONValue] {
		try await get("/agent/task", body: JSONEncoder().encode(input), requestId: requestId)
	}

	public func taskGet(_ id: String) async throws -> [String: JSONValue] {
		try await get("/agent/task/\(enc(id))")
	}

	public func taskCancel(_ id: String) async throws -> [String: JSONValue] {
		try await get("/agent/task/\(enc(id))/cancel", body: Data("{}".utf8))
	}

	public func taskLookup(_ id: String, input: [String: JSONValue], requestId: String) async throws -> [String: JSONValue] {
		try await get("/agent/task/\(enc(id))/lookup", body: JSONEncoder().encode(input), requestId: requestId)
	}

	private func get<T: Decodable>(_ path: String, query parameters: [(String, String?)] = [], userAgent: String? = nil, body: Data? = nil, requestId: String? = nil) async throws -> T {
		let query = parameters.filter { !["deep", "details", "page"].contains($0.0) }
		var requestBody = body
		var url = baseURL + path
		let pairs = query.compactMap { name, value in
			value.map { "\(name)=\(enc($0))" }
		}
		if !pairs.isEmpty {
			url += "?" + pairs.joined(separator: "&")
		}
		if requestBody == nil, ["/language/detect", "/email/verify", "/emoji/parse", "/emoji/convert", "/useragent"].contains(path), url.utf8.count > 8000 {
			let field = ["/email/verify": "email", "/useragent": "ua"][path] ?? "text"
			if let value = query.first(where: { $0.0 == field })?.1 {
				requestBody = try JSONSerialization.data(withJSONObject: [field: value])
				let remaining = query.filter { $0.0 != field }.compactMap { name, value in value.map { "\(name)=\(enc($0))" } }
				url = baseURL + path + (remaining.isEmpty ? "" : "?" + remaining.joined(separator: "&"))
			}
		}
		guard let requestURL = URL(string: url) else {
			throw URLError(.badURL)
		}

		let product = path.split(separator: "/").first.map(String.init) ?? ""
		let metered = path == "/email/verify" || ["carrier", "caller", "hlr", "litigator", "reassigned"].contains(product) ||
			(["email", "vat", "address"].contains(product) && parameters.contains { $0.0 == "deep" && $0.1 == "true" })
		let retryLimit = path.hasPrefix("/agent/task") ? 0 : retries ?? (metered ? 0 : 2)
		var attempt = 0
		while true {
			try Task.checkCancellation()
			var request = URLRequest(url: requestURL)
			if let body = requestBody {
				request.httpMethod = "POST"
				request.httpBody = body
				request.setValue("application/json", forHTTPHeaderField: "Content-Type")
			}
			request.timeoutInterval = !timeoutConfigured && path.hasPrefix("/stack/") ? 35 : timeout
			request.setValue(requestId, forHTTPHeaderField: "Idempotency-Key")
			request.setValue(key, forHTTPHeaderField: "X-API-Key")
			request.setValue(Self.apiVersion, forHTTPHeaderField: "X-API-Version")
			request.setValue(userAgent ?? "parseapi-swift/\(Self.version)", forHTTPHeaderField: "User-Agent")
			if let appId {
				request.setValue(appId, forHTTPHeaderField: "X-App-Id")
			}

			let data: Data
			let response: HTTPURLResponse
			do {
				(data, response) = try await transport(request)
			} catch {
				if error is CancellationError || (error as? URLError)?.code == .cancelled {
					throw error
				}
				try Task.checkCancellation()
				if attempt < retryLimit {
					try await Task.sleep(nanoseconds: Self.retryDelayNanos(attempt: attempt, retryAfter: nil)!)
					attempt += 1
					continue
				}
				throw error
			}
			try Task.checkCancellation()

			if (200..<300).contains(response.statusCode) {
				let decoder = JSONDecoder()
				decoder.keyDecodingStrategy = .convertFromSnakeCase
				return try decoder.decode(T.self, from: data)
			}

			let retryAfter = response.value(forHTTPHeaderField: "Retry-After")
			if Self.retryStatus.contains(response.statusCode), attempt < retryLimit,
				let wait = Self.retryDelayNanos(attempt: attempt, retryAfter: retryAfter) {
				try await Task.sleep(nanoseconds: wait)
				attempt += 1
				continue
			}

			let body = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
			var error = ParseAPIError(
				status: response.statusCode,
				code: body["code"] as? String ?? "unknown_error",
				message: body["message"] as? String ?? "Request failed with status \(response.statusCode)",
				docs: body["docs"] as? String,
				requestId: body["request_id"] as? String,
				retryAfter: retryAfter
			)
			if response.statusCode == 409 {
				if error.code == "ambiguous_postal", let codes = body["countries"] as? [Any] {
					error.countries = codes.compactMap { $0 as? String }.filter { $0.utf8.count == 2 && $0.utf8.allSatisfy { (65...90).contains($0) } }
				} else if let rows = body["matches"] as? [Any] {
					error.matches = lookupMatches(error.code, rows: rows)
				}
			}
            if response.statusCode == 409 && error.code == "ambiguous_city", let rows = body["candidates"] as? [Any] {
                error.candidates = rows.prefix(2).compactMap { value in
                    guard let row = value as? [String: Any], let id = row["id"] as? String, id.utf8.count == 17, id.range(of: "^city_[a-z0-9]{12}$", options: .regularExpression) != nil, (row["object"] == nil || row["object"] as? String == "city") else { return nil }
                    var safe: [String: Any] = ["id": id, "object": "city"]
                    for key in ["name", "name_local", "country", "country_name", "state", "state_name", "type"] {
                        if row[key] is NSNull { safe[key] = NSNull() }
                        else if let value = row[key] as? String, value.unicodeScalars.count <= 255 { safe[key] = value }
                    }
                    guard let data = try? JSONSerialization.data(withJSONObject: safe) else { return nil }
                    let decoder = JSONDecoder(); decoder.keyDecodingStrategy = .convertFromSnakeCase
                    return try? decoder.decode(CityAmbiguityCandidate.self, from: data)
                }
            }
            throw error
		}
	}

	private func lookupMatches(_ code: String, rows: [Any]) -> [LookupMatch]? {
		let fields: [String]
		switch code {
		case "ambiguous_city": fields = ["id", "name", "name_local", "country", "country_name", "state", "state_name", "type"]
		case "ambiguous_company": fields = ["id", "name"]
		case "ambiguous_state": fields = ["country", "state", "name", "type"]
		case "ambiguous_county": fields = ["country", "state", "county", "name"]
		case "ambiguous_emoji": fields = ["emoji", "name"]
		default: return nil
		}
		let limit = ["ambiguous_city", "ambiguous_company"].contains(code) ? 2 : rows.count
		return rows.prefix(limit).compactMap { item in
			guard let row = item as? [String: Any] else { return nil }
			if code == "ambiguous_city" {
				guard let id = (row["city"] ?? row["id"]) as? String, id.range(of: #"^city_[23456789abcdefghjkmnpqrstuvwxyz]{12}$"#, options: .regularExpression) != nil,
					  row["object"] == nil || row["object"] as? String == "city" else { return nil }
			}
			var choice = [String: Any]()
			for field in fields {
				let key = code == "ambiguous_company" && field == "id" && row["company"] != nil ? "company" : code == "ambiguous_city" && field == "id" && row["city"] != nil ? "city" : field
				if code == "ambiguous_city" && field != "id" {
					if let value = row[key] as? String, value.count <= 255 { choice[key] = value }
					continue
				}
				let nullable = (code == "ambiguous_state" && key == "type") || (code == "ambiguous_county" && key == "state")
				guard row[key] is String || (nullable && row[key] is NSNull) else { return nil }
				let target = key == "id" ? (code == "ambiguous_company" ? "company" : "city") : key
				choice[target] = row[key]
			}
			guard let data = try? JSONSerialization.data(withJSONObject: choice) else { return nil }
			let decoder = JSONDecoder()
			decoder.keyDecodingStrategy = .convertFromSnakeCase
			return try? decoder.decode(LookupMatch.self, from: data)
		}
	}

	static func retryDelayNanos(attempt: Int, retryAfter: String?) -> UInt64? {
		if let retryAfter, retryAfter.trimmingCharacters(in: .whitespaces).range(of: #"^[0-9]+(?:\.[0-9]+)?$"#, options: .regularExpression) != nil {
			guard let seconds = Double(retryAfter.trimmingCharacters(in: .whitespaces)), seconds.isFinite, seconds <= retryAfterCapSeconds else { return nil }
			return UInt64(ceil(seconds * 1_000_000_000))
		}
		if let retryAfter {
			let formatter = DateFormatter()
			formatter.locale = Locale(identifier: "en_US_POSIX")
			formatter.timeZone = TimeZone(secondsFromGMT: 0)
			formatter.isLenient = false
			for pattern in ["EEE, dd MMM yyyy HH:mm:ss zzz", "EEEE, dd-MMM-yy HH:mm:ss zzz", "EEE MMM d HH:mm:ss yyyy"] {
				formatter.dateFormat = pattern
				if let date = formatter.date(from: retryAfter) {
					let seconds = max(0, date.timeIntervalSinceNow)
					return seconds > retryAfterCapSeconds ? nil : UInt64(ceil(seconds * 1_000_000_000))
				}
			}
		}
		let jitter = Double.random(in: 0..<1) * min(0.25 * pow(2, Double(attempt)), retryAfterCapSeconds)
		return UInt64(jitter * 1_000_000_000)
	}
}

extension CharacterSet {
	/// RFC 3986 unreserved characters. Everything else percent-encodes,
	/// including / in timezone ids, @ in emails, and + in phone numbers.
	static let parseAPIUnreserved = CharacterSet(
		charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
	)
}


/// A lossless JSON tree for variable task inputs, receipts and calendar evidence.
public enum JSONValue: Codable, Sendable, Equatable {
    case null, bool(Bool), string(String), number(Decimal), array([JSONValue]), object([String: JSONValue])

    public init(from decoder: Decoder) throws {
        let value = try decoder.singleValueContainer()
        if value.decodeNil() { self = .null }
        else if let b = try? value.decode(Bool.self) { self = .bool(b) }
        else if let s = try? value.decode(String.self) { self = .string(s) }
        else if let n = try? value.decode(Decimal.self) { self = .number(n) }
        else if let a = try? value.decode([JSONValue].self) { self = .array(a) }
        else { self = .object(try value.decode([String: JSONValue].self)) }
    }

    public func encode(to encoder: Encoder) throws {
        var value = encoder.singleValueContainer()
        switch self {
        case .null: try value.encodeNil()
        case .bool(let b): try value.encode(b)
        case .string(let s): try value.encode(s)
        case .number(let n): try value.encode(n)
        case .array(let a): try value.encode(a)
        case .object(let o): try value.encode(o)
        }
    }
}
