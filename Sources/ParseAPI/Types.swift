import Foundation

// Response types for the reviewed ParseAPI public API contract.
// Nullable fields are optionals; optional detail belongs to its owning entity.
// Optional 2.2 detail belongs to its owning resource. Missing and null remain unknown.

// Core list fields have always represented collections. Keep their public
// types stable when a response carries null or omits an empty collection.
extension KeyedDecodingContainer {
	func decode<Element: Decodable>(_ type: [Element].Type, forKey key: Key) throws -> [Element] {
		try decodeIfPresent(type, forKey: key) ?? []
	}
}

public struct IPDeep: Codable, Sendable {
	public let map: String?
	/// Approximate range location; ASN type is the origin network category.
	public let stateName: String?
	public let postal: String?
	public let latitude: Double?
	public let longitude: Double?
	public let timezone: String?
	public let network: String?
	public let asnType: String?
	public let proxy: Bool?
	public let state: String?
	public let city: String?
	public let registry: String?
	public let datacenter: Bool?
	public let relay: Bool?
	public let tor: Bool?
	public let vpn: Bool?
	public let provider: String?
	/// Present only when supported. County is qualified by the response country.
	public let county: String?
	public let countyName: String?
	public let censusDivision: String?
	public let censusRegion: String?

    /// Legacy source spelling. The encoded response uses only county.
    public var district: String? { county }
    /// Legacy source spelling. The encoded response uses only countyName.
    public var districtName: String? { countyName }
    private enum CodingKeys: String, CodingKey { case map, stateName, postal, latitude, longitude, timezone, network, asnType, proxy, state, city, registry, datacenter, relay, tor, vpn, provider, county, countyName, censusDivision, censusRegion }
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        map = try values.decodeIfPresent(String.self, forKey: .map)
        stateName = try values.decodeIfPresent(String.self, forKey: .stateName)
        postal = try values.decodeIfPresent(String.self, forKey: .postal)
        latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
        timezone = try values.decodeIfPresent(String.self, forKey: .timezone)
        network = try values.decodeIfPresent(String.self, forKey: .network)
        asnType = try values.decodeIfPresent(String.self, forKey: .asnType)
        proxy = try values.decodeIfPresent(Bool.self, forKey: .proxy)
        state = try values.decodeIfPresent(String.self, forKey: .state)
        city = try values.decodeIfPresent(String.self, forKey: .city)
        registry = try values.decodeIfPresent(String.self, forKey: .registry)
        datacenter = try values.decodeIfPresent(Bool.self, forKey: .datacenter)
        relay = try values.decodeIfPresent(Bool.self, forKey: .relay)
        tor = try values.decodeIfPresent(Bool.self, forKey: .tor)
        vpn = try values.decodeIfPresent(Bool.self, forKey: .vpn)
        provider = try values.decodeIfPresent(String.self, forKey: .provider)
        county = try decodeCountyWire(String.self, from: decoder, canonical: "county", legacy: "district")
        countyName = try decodeCountyWire(String.self, from: decoder, canonical: "countyName", legacy: "districtName")
        censusDivision = try values.decodeIfPresent(String.self, forKey: .censusDivision)
        censusRegion = try values.decodeIfPresent(String.self, forKey: .censusRegion)
    }
}

public struct IP: Codable, Sendable {
	public let map: String?
	public let stateName: String?
	public let postal: String?
	public let latitude: Double?
	public let longitude: Double?
	public let timezone: String?
	public let network: String?
	public let asnType: String?
	public let proxy: Bool?
	public let ip: String
	public let country: String?
	public let countryName: String?
	public let continent: String?
	public let asn: UInt32?
	public let asnName: String?
	public let state: String?
	public let cityName: String?
	public let city: String?
	public let registry: String?
	public let datacenter: Bool?
	public let relay: Bool?
	public let tor: Bool?
	public let vpn: Bool?
	public let provider: String?
	public let county: String?
	public let countyName: String?
	public let censusDivision: String?
	public let censusRegion: String?

    /// Legacy source spelling. The encoded response uses only county.
    public var district: String? { county }
    /// Legacy source spelling. The encoded response uses only countyName.
    public var districtName: String? { countyName }
    private enum CodingKeys: String, CodingKey { case map, stateName, postal, latitude, longitude, timezone, network, asnType, proxy, ip, country, countryName, continent, asn, asnName, state, city, cityName, registry, datacenter, relay, tor, vpn, provider, county, countyName, censusDivision, censusRegion }
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        map = try values.decodeIfPresent(String.self, forKey: .map)
        stateName = try values.decodeIfPresent(String.self, forKey: .stateName)
        postal = try values.decodeIfPresent(String.self, forKey: .postal)
        latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
        timezone = try values.decodeIfPresent(String.self, forKey: .timezone)
        network = try values.decodeIfPresent(String.self, forKey: .network)
        asnType = try values.decodeIfPresent(String.self, forKey: .asnType)
        proxy = try values.decodeIfPresent(Bool.self, forKey: .proxy)
        ip = try values.decode(String.self, forKey: .ip)
        country = try values.decodeIfPresent(String.self, forKey: .country)
        countryName = try values.decodeIfPresent(String.self, forKey: .countryName)
        continent = try values.decodeIfPresent(String.self, forKey: .continent)
        if let legacy = try? values.decode(String.self, forKey: .asn) {
            guard let number = UInt32(legacy.hasPrefix("AS") ? String(legacy.dropFirst(2)) : legacy) else {
                throw DecodingError.dataCorruptedError(forKey: .asn, in: values, debugDescription: "Invalid AS number")
            }
            asn = number
        } else {
            asn = try values.decodeIfPresent(UInt32.self, forKey: .asn)
        }
        asnName = try values.decodeIfPresent(String.self, forKey: .asnName)
        state = try values.decodeIfPresent(String.self, forKey: .state)
        cityName = try values.decodeIfPresent(String.self, forKey: .cityName)
        city = try values.decodeIfPresent(String.self, forKey: .city)
        registry = try values.decodeIfPresent(String.self, forKey: .registry)
        datacenter = try values.decodeIfPresent(Bool.self, forKey: .datacenter)
        relay = try values.decodeIfPresent(Bool.self, forKey: .relay)
        tor = try values.decodeIfPresent(Bool.self, forKey: .tor)
        vpn = try values.decodeIfPresent(Bool.self, forKey: .vpn)
        provider = try values.decodeIfPresent(String.self, forKey: .provider)
        county = try decodeCountyWire(String.self, from: decoder, canonical: "county", legacy: "district")
        countyName = try decodeCountyWire(String.self, from: decoder, canonical: "countyName", legacy: "districtName")
        censusDivision = try values.decodeIfPresent(String.self, forKey: .censusDivision)
        censusRegion = try values.decodeIfPresent(String.self, forKey: .censusRegion)
    }
}

public struct Continent: Codable, Sendable {
	public let continent: String
	public let name: String?
	public let region: String?
	public let subregion: String?
	public let population: Int?
	@available(*, deprecated, message: "No longer returned; retained for source compatibility")
	public let populationPeriod: String? = nil
	public let area: Double?
	public let emoji: String?

	private enum CodingKeys: String, CodingKey {
		case continent, name, region, subregion, population, area, emoji
	}
}

public struct ContinentCountryItem: Codable, Sendable {
 public let country: String?
 public let name: String?
 public let flag: String?
 public var emoji: String? { flag }
 public let callingCode: String?
 private enum CodingKeys:String,CodingKey {case country,name,flag,callingCode}
 private enum LegacyKeys:String,CodingKey {case emoji}
 public init(from decoder:any Decoder)throws {
  let values=try decoder.container(keyedBy:CodingKeys.self)
  country=try values.decodeIfPresent(String.self, forKey: .country);name=try values.decodeIfPresent(String.self, forKey: .name)
  callingCode=try values.decodeIfPresent(String.self,forKey:.callingCode)
  flag=try values.contains(.flag) ? values.decodeIfPresent(String.self,forKey:.flag) : decoder.container(keyedBy:LegacyKeys.self).decodeIfPresent(String.self,forKey:.emoji)
 }
}

public struct ContinentCountries: Codable, Sendable {
	public let continent: String
	public let countries: [ContinentCountryItem]
}

public struct CountryCapital: Codable, Sendable {
	public let city: String?
 public let name:String?
 public let latitude:Double?
 public let longitude:Double?
 private enum CodingKeys:String,CodingKey {case city, name,latitude,longitude,lat,lon}
 init(name:String?,latitude:Double?,longitude:Double?) {self.city=nil;self.name=name;self.latitude=latitude;self.longitude=longitude}
 public init(from decoder:any Decoder)throws {
  let values=try decoder.container(keyedBy:CodingKeys.self)
  city=try values.decodeIfPresent(String.self,forKey:.city)
  name=try values.decodeIfPresent(String.self,forKey:.name)
  latitude=try values.decodeIfPresent(Double.self,forKey:values.contains(.latitude) ? .latitude : .lat)
  longitude=try values.decodeIfPresent(Double.self,forKey:values.contains(.longitude) ? .longitude : .lon)
 }
 public func encode(to encoder:any Encoder)throws {
  var values=encoder.container(keyedBy:CodingKeys.self)
  try values.encodeIfPresent(city,forKey:.city)
  try values.encode(name,forKey:.name);try values.encode(latitude,forKey:.latitude);try values.encode(longitude,forKey:.longitude)
 }
}
public struct CountryTax: Codable, Sendable {
 public let name:String?
 /// Standard national reference percentage, not calculated tax due.
 public let rate:Double?
 private enum CodingKeys:String,CodingKey {case name,rate}
 public func encode(to encoder:any Encoder)throws {var values=encoder.container(keyedBy:CodingKeys.self);try values.encode(name,forKey:.name);try values.encode(rate,forKey:.rate)}
}


private struct ISOWireKey: CodingKey {
 let stringValue: String
 let intValue: Int? = nil
 init(_ value: String) { stringValue = value }
 init?(stringValue: String) { self.init(stringValue) }
 init?(intValue: Int) { return nil }
}

private func decodeISOWire<T: Decodable>(_ type: T.Type, from decoder: any Decoder,
 canonical: String, camelCase: String, legacy: [String]) throws -> T? {
 let values = try decoder.container(keyedBy: ISOWireKey.self)
 for name in [canonical, camelCase] + legacy {
  let key = ISOWireKey(name)
  if values.contains(key) { return try values.decodeIfPresent(type, forKey: key) }
 }
 return nil
}

public struct Country: Codable, Sendable {
	public let country: String
	public let name: String?
	public let nameLocal: String?
	public let continent: String?
	public let currency: String?
	public let currencyName: String?
	public let currencySymbol: String?
	public let callingCode: String?
	public let flag: String?
	public var emoji: String? { flag }
	public let languages: [String]?

	public let timezones: [String]?
	public let iso3: String?
	public let numeric: Int?
	public let nameFull: String?
	/// Legacy source getter; encoded JSON uses name_full only.
	public var fullName: String? { nameFull }
	public let demonym: String?
	public let region: String?
	public let subregion: String?
	public let capital: CountryCapital?
	public var capitalLat: Double? { capital?.latitude }
	public var capitalLon: Double? { capital?.longitude }
	public let borders: [String]?
	public let blocs: [String]?
	public let gdp: Double?
	public let gdpPerCapita: Double?
	public let populationGrowth: Double?
	public let urbanPopulation: Double?
	public let internetUsers: Double?
	public let population: Int?
	public let populationPeriod: String? = nil
	public let area: Double?
	public let landArea: Double?
	public let waterArea: Double?
	public let coastline: Double?
	public let elevation: Double?
	public let lowestPoint: CountryElevationPoint?
	public let highestPoint: CountryElevationPoint?
	public let tld: String?
	public let tax: CountryTax?
	public let taxIdFormat: String?
	public let taxIdRegex: String?
	public let weekStart: String?
	public let units: String?
	public let drivingSide: String?
	public let plugs: [String]?
	public let voltage: Int?
	public let frequency: Int?
	public let emergency: CountryEmergency?
	public let postalFormat: String?
	public let postalRegex: String?
	public let ioc: String?
	public let fifa: String?
	public let plate: String?
	public let gdpUsd: Double?
	public let gdpPerCapitaUsd: Double?
	public let populationGrowthPercent: Double?
	public let urbanPopulationPercent: Double?
	public let internetUsersPercent: Double?
	public let elevationAverage: Double?
	private enum CodingKeys: String, CodingKey {
		case area
		case blocs
		case borders
		case callingCode
		case capital
		case coastline
		case continent
		case country
		case currency
		case currencyName
		case currencySymbol
		case demonym
		case drivingSide
		case elevation
		case elevationAverage
		case emergency
		case fifa
		case flag
		case frequency
		case gdp
		case gdpPerCapita
		case gdpPerCapitaUsd
		case gdpUsd
		case highestPoint
		case internetUsers
		case internetUsersPercent
		case ioc
		case iso3 = "isoAlpha3"
		case landArea
		case languages
		case lowestPoint
		case name
		case nameFull
		case nameLocal
		case numeric = "isoNumeric"
		case plate
		case plugs
		case population
		case populationGrowth
		case populationGrowthPercent
		case populationPeriod
		case postalFormat
		case postalRegex
		case region
		case subregion
		case tax
		case taxIdFormat
		case taxIdRegex
		case timezones
		case tld
		case units
		case urbanPopulation
		case urbanPopulationPercent
		case voltage
		case waterArea
		case weekStart
	}
 public init(from decoder: Decoder) throws {
  let values = try decoder.container(keyedBy: CodingKeys.self)
  country = try values.decodeIfPresent(String.self, forKey: .country) ?? ""
  name = try values.decodeIfPresent(String.self, forKey: .name)
  nameLocal = try values.decodeIfPresent(String.self, forKey: .nameLocal)
  continent = try values.decodeIfPresent(String.self, forKey: .continent)
  currency = try values.decodeIfPresent(String.self, forKey: .currency)
  currencyName = try values.decodeIfPresent(String.self, forKey: .currencyName)
  currencySymbol = try values.decodeIfPresent(String.self, forKey: .currencySymbol)
  callingCode = try values.decodeIfPresent(String.self, forKey: .callingCode)
  flag = try values.decodeIfPresent(String.self, forKey: .flag)
  languages = try values.decodeIfPresent([String].self, forKey: .languages)
  timezones = try values.decodeIfPresent([String].self, forKey: .timezones)
  iso3 = try values.decodeIfPresent(String.self, forKey: .iso3)
  numeric = try values.decodeIfPresent(Int.self, forKey: .numeric)
  nameFull = try values.decodeIfPresent(String.self, forKey: .nameFull)
  demonym = try values.decodeIfPresent(String.self, forKey: .demonym)
  region = try values.decodeIfPresent(String.self, forKey: .region)
  subregion = try values.decodeIfPresent(String.self, forKey: .subregion)
  capital = try values.decodeIfPresent(CountryCapital.self, forKey: .capital)
  borders = try values.decodeIfPresent([String].self, forKey: .borders)
  blocs = try values.decodeIfPresent([String].self, forKey: .blocs)
  gdp = try values.decodeIfPresent(Double.self, forKey: .gdp)
  gdpPerCapita = try values.decodeIfPresent(Double.self, forKey: .gdpPerCapita)
  populationGrowth = try values.decodeIfPresent(Double.self, forKey: .populationGrowth)
  urbanPopulation = try values.decodeIfPresent(Double.self, forKey: .urbanPopulation)
  internetUsers = try values.decodeIfPresent(Double.self, forKey: .internetUsers)
  population = try values.decodeIfPresent(Int.self, forKey: .population)
  area = try values.decodeIfPresent(Double.self, forKey: .area)
  landArea = try values.decodeIfPresent(Double.self, forKey: .landArea)
  waterArea = try values.decodeIfPresent(Double.self, forKey: .waterArea)
  coastline = try values.decodeIfPresent(Double.self, forKey: .coastline)
  elevation = try values.decodeIfPresent(Double.self, forKey: .elevation)
  lowestPoint = try values.decodeIfPresent(CountryElevationPoint.self, forKey: .lowestPoint)
  highestPoint = try values.decodeIfPresent(CountryElevationPoint.self, forKey: .highestPoint)
  tld = try values.decodeIfPresent(String.self, forKey: .tld)
  tax = try values.decodeIfPresent(CountryTax.self, forKey: .tax)
  taxIdFormat = try values.decodeIfPresent(String.self, forKey: .taxIdFormat)
  taxIdRegex = try values.decodeIfPresent(String.self, forKey: .taxIdRegex)
  weekStart = try values.decodeIfPresent(String.self, forKey: .weekStart)
  units = try values.decodeIfPresent(String.self, forKey: .units)
  drivingSide = try values.decodeIfPresent(String.self, forKey: .drivingSide)
  plugs = try values.decodeIfPresent([String].self, forKey: .plugs)
  voltage = try values.decodeIfPresent(Int.self, forKey: .voltage)
  frequency = try values.decodeIfPresent(Int.self, forKey: .frequency)
  emergency = try values.decodeIfPresent(CountryEmergency.self, forKey: .emergency)
  postalFormat = try values.decodeIfPresent(String.self, forKey: .postalFormat)
  postalRegex = try values.decodeIfPresent(String.self, forKey: .postalRegex)
  ioc = try values.decodeIfPresent(String.self, forKey: .ioc)
  fifa = try values.decodeIfPresent(String.self, forKey: .fifa)
  plate = try values.decodeIfPresent(String.self, forKey: .plate)
  gdpUsd = try values.decodeIfPresent(Double.self, forKey: .gdpUsd)
  gdpPerCapitaUsd = try values.decodeIfPresent(Double.self, forKey: .gdpPerCapitaUsd)
  populationGrowthPercent = try values.decodeIfPresent(Double.self, forKey: .populationGrowthPercent)
  urbanPopulationPercent = try values.decodeIfPresent(Double.self, forKey: .urbanPopulationPercent)
  internetUsersPercent = try values.decodeIfPresent(Double.self, forKey: .internetUsersPercent)
  elevationAverage = try values.decodeIfPresent(Double.self, forKey: .elevationAverage)
 }

}







public struct CountryStateItem: Codable, Sendable {
	public let state: String?
	public let name: String?
	public let type: String?
}

public struct CountryStates: Codable, Sendable {
	public let country: String
	public let states: [CountryStateItem]
}

public struct StateCapital: Codable, Sendable {
	public let city: String?
 public let name:String?
 public let latitude:Double?
 public let longitude:Double?
 private enum CodingKeys:String,CodingKey {case city, name,latitude,longitude,lat,lon}
 init(name:String?,latitude:Double?,longitude:Double?) {self.city=nil;self.name=name;self.latitude=latitude;self.longitude=longitude}
 public init(from decoder:any Decoder)throws {
  let values=try decoder.container(keyedBy:CodingKeys.self)
  city=try values.decodeIfPresent(String.self,forKey:.city)
  name=try values.decodeIfPresent(String.self,forKey:.name)
  latitude=try values.decodeIfPresent(Double.self,forKey:values.contains(.latitude) ? .latitude : .lat)
  longitude=try values.decodeIfPresent(Double.self,forKey:values.contains(.longitude) ? .longitude : .lon)
 }
 public func encode(to encoder:any Encoder)throws {
  var values=encoder.container(keyedBy:CodingKeys.self)
  try values.encodeIfPresent(city,forKey:.city)
  try values.encode(name,forKey:.name);try values.encode(latitude,forKey:.latitude);try values.encode(longitude,forKey:.longitude)
 }
}

public struct State: Codable, Sendable {
	public let state: String
	public let name: String?
	public let nameLocal: String?
	public let type: String?
	public let country: String?
	public let countryName: String?
	public let latitude: Double?
	public let longitude: Double?
	public let timezones: [String]?
	public let isoCode: String?
	public var iso: String? { isoCode }
	public let fips: String?
	public let areaCodes: [String]?
	public let capital: StateCapital?


 
 
 public var iso31662:String? {isoCode}
	public let population:Int?
	public let populationPeriod:String? = nil
	public let area:Double?
	public let tax:StateTax?
	private enum CodingKeys: String, CodingKey {
		case area
		case areaCodes
		case capital
		case country
		case countryName
		case fips
		case isoCode
		case latitude
		case longitude
		case name
		case nameLocal
		case population
		case populationPeriod
		case state
		case tax
		case timezones
		case type
	}
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        state = try values.decode(String.self, forKey: .state)
        name = try values.decodeIfPresent(String.self, forKey: .name)
        nameLocal = try values.decodeIfPresent(String.self, forKey: .nameLocal)
        type = try values.decodeIfPresent(String.self, forKey: .type)
        country = try values.decodeIfPresent(String.self, forKey: .country)
        countryName = try values.decodeIfPresent(String.self, forKey: .countryName)
        latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
        timezones = try values.decodeIfPresent([String].self, forKey: .timezones)
        isoCode = try decodeISOWire(String.self, from: decoder, canonical: "iso_code", camelCase: "isoCode", legacy: ["iso_subdivision", "isoSubdivision", "iso", "iso_3166_2", "iso31662"])
        fips = try values.decodeIfPresent(String.self, forKey: .fips)
        areaCodes = try values.decodeIfPresent([String].self, forKey: .areaCodes)
        capital = try values.decodeIfPresent(StateCapital.self, forKey: .capital)
        population = try values.decodeIfPresent(Int.self, forKey: .population)
        area = try values.decodeIfPresent(Double.self, forKey: .area)
        tax = try values.decodeIfPresent(StateTax.self, forKey: .tax)
    }
}

public struct StateCountyItem: Codable, Sendable {
	public let county: String?
	public let isoCode: String?
	public let name: String?
	public let type: String?
	public let population: Int?
	public let populationPeriod: String? = nil

    /// Legacy source spelling. The encoded response uses only county.
    public var district: String? { county }
    private enum CodingKeys: String, CodingKey { case county, isoCode, name, type, population }
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        county = try decodeCountyWire(String.self, from: decoder, canonical: "county", legacy: "district") ?? values.decodeIfPresent(String.self, forKey: .county)
        isoCode = try values.decodeIfPresent(String.self, forKey: .isoCode)
        name = try values.decodeIfPresent(String.self, forKey: .name)
        type = try values.decodeIfPresent(String.self, forKey: .type)
        population = try values.decodeIfPresent(Int.self, forKey: .population)
    }
}

public struct StateCounties: Codable, Sendable {
	public let state: String
	public let stateName: String?
	public let country: String?
	public let countryName: String?
	public let counties: [StateCountyItem]

    /// Legacy source spelling. The encoded response uses only counties.
    public var districts: [StateCountyItem] { counties }
    private enum CodingKeys: String, CodingKey { case state, stateName, country, countryName, counties }
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        state = try values.decode(String.self, forKey: .state)
        stateName = try values.decodeIfPresent(String.self, forKey: .stateName)
        country = try values.decodeIfPresent(String.self, forKey: .country)
        countryName = try values.decodeIfPresent(String.self, forKey: .countryName)
        counties = try decodeCountyWire([StateCountyItem].self, from: decoder, canonical: "counties", legacy: "districts") ?? []
    }
}

public struct County: Codable, Sendable {
	public let county: String?
	public let isoCode: String?
	public let name: String?
	public let type: String?
	public let state: String?
	public let stateName: String?
	public let country: String?
	public let countryName: String?
	public let latitude: Double?
	public let longitude: Double?
	public let timezones: [String]?
	public let population: Int?
	public let populationPeriod: String? = nil
	public let area: Double?
	public let landArea: Double?
	public let waterArea: Double?
	public let seat: CountySeat?
	public let propertyTax: PropertyTax?

    /// Legacy source spelling. The encoded response uses only county.
    public var district: String? { county }
    private enum CodingKeys: String, CodingKey { case county, isoCode, name, type, state, stateName, country, countryName, latitude, longitude, timezones, population, area, landArea, waterArea, seat, propertyTax }
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        county = try decodeCountyWire(String.self, from: decoder, canonical: "county", legacy: "district") ?? values.decodeIfPresent(String.self, forKey: .county)
        isoCode = try values.decodeIfPresent(String.self, forKey: .isoCode)
        name = try values.decodeIfPresent(String.self, forKey: .name)
        type = try values.decodeIfPresent(String.self, forKey: .type)
        state = try values.decodeIfPresent(String.self, forKey: .state)
        stateName = try values.decodeIfPresent(String.self, forKey: .stateName)
        country = try values.decodeIfPresent(String.self, forKey: .country)
        countryName = try values.decodeIfPresent(String.self, forKey: .countryName)
        latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
        timezones = try values.decodeIfPresent([String].self, forKey: .timezones)
        population = try values.decodeIfPresent(Int.self, forKey: .population)
        area = try values.decodeIfPresent(Double.self, forKey: .area)
        landArea = try values.decodeIfPresent(Double.self, forKey: .landArea)
        waterArea = try values.decodeIfPresent(Double.self, forKey: .waterArea)
        seat = try values.decodeIfPresent(CountySeat.self, forKey: .seat)
        propertyTax = try values.decodeIfPresent(PropertyTax.self, forKey: .propertyTax)
    }
}

public struct City: Codable, Sendable {
	public let map: String?
    public let nameRomanized: String?
    public let romanizationLanguage: String?
	public let match: CityMatch?
	public let name: String?
	public let nameLocal: String?
	public let type: String?
	public let state: String?
	public let stateName: String?
	public let county: String?
	public let countyName: String?
	public let country: String?
	public let countryName: String?
	public let latitude: Double?
	public let longitude: Double?
	public let timezone: String?
	public let city: String?

	/// Present only when hierarchy was requested; nil also represents unreviewed grain.
	public let grain: String?
	public let parent: CityParent?
	public let capitalOf: String?
	public let elevation: Double?
	public let elevationFt: Double?
	public let population: Int?
	public let populationPeriod: String? = nil
	public let populationObservedOn: String?
	public let populationBasis: String?
	public let area: Double?
	public let landArea: Double?
	public let waterArea: Double?

    /// Legacy source spelling. The encoded response uses only county.
    public var district: String? { county }
    /// Legacy source spelling. The encoded response uses only countyName.
    public var districtName: String? { countyName }
    private enum CodingKeys: String, CodingKey { case map, nameRomanized, romanizationLanguage, match, name, nameLocal, type, state, stateName, county, countyName, country, countryName, latitude, longitude, timezone, city, grain, level, parent, capitalOf, elevation, elevationFt, population, populationObservedOn, populationBasis, area, landArea, waterArea }
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        map = try values.decodeIfPresent(String.self, forKey: .map)
        nameRomanized = try values.decodeIfPresent(String.self, forKey: .nameRomanized)
        romanizationLanguage = try values.decodeIfPresent(String.self, forKey: .romanizationLanguage)
        match = try values.decodeIfPresent(CityMatch.self, forKey: .match)
        name = try values.decodeIfPresent(String.self, forKey: .name)
        nameLocal = try values.decodeIfPresent(String.self, forKey: .nameLocal)
        type = try values.decodeIfPresent(String.self, forKey: .type)
        state = try values.decodeIfPresent(String.self, forKey: .state)
        stateName = try values.decodeIfPresent(String.self, forKey: .stateName)
        county = try decodeCountyWire(String.self, from: decoder, canonical: "county", legacy: "district")
        countyName = try decodeCountyWire(String.self, from: decoder, canonical: "countyName", legacy: "districtName")
        country = try values.decodeIfPresent(String.self, forKey: .country)
        countryName = try values.decodeIfPresent(String.self, forKey: .countryName)
        latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
        timezone = try values.decodeIfPresent(String.self, forKey: .timezone)
        city = try values.contains(.city)
            ? values.decodeIfPresent(String.self, forKey: .city)
            : decoder.legacyRelation(String.self, .id)
        grain = try values.decodeIfPresent(String.self, forKey: .grain)
        level = try values.decodeIfPresent(String.self, forKey: .level)
        parent = try values.decodeIfPresent(CityParent.self, forKey: .parent)
        capitalOf = try values.decodeIfPresent(String.self, forKey: .capitalOf)
        elevation = try values.decodeIfPresent(Double.self, forKey: .elevation)
        elevationFt = try values.decodeIfPresent(Double.self, forKey: .elevationFt)
        population = try values.decodeIfPresent(Int.self, forKey: .population)
        populationObservedOn = try values.decodeIfPresent(String.self, forKey: .populationObservedOn)
        populationBasis = try values.decodeIfPresent(String.self, forKey: .populationBasis)
        area = try values.decodeIfPresent(Double.self, forKey: .area)
        landArea = try values.decodeIfPresent(Double.self, forKey: .landArea)
        waterArea = try values.decodeIfPresent(Double.self, forKey: .waterArea)
    }
	public let level: String?
}

/// Nearest-city lookups add the distance from the query point.
public struct CityNearest: Codable, Sendable {
	public let map: String?
	public let level: String?
    public let nameRomanized: String?
    public let romanizationLanguage: String?
	public let name: String?
	public let nameLocal: String?
	public let type: String?
	public let state: String?
	public let stateName: String?
	public let county: String?
	public let countyName: String?
	public let country: String?
	public let countryName: String?
	public let latitude: Double?
	public let longitude: Double?
	public let timezone: String?
	public let city: String?
	public let distance: Double
	public let distanceMi: Double

	public let grain: String?
	public let parent: CityParent?
	public let capitalOf: String?
	public let elevation: Double?
	public let elevationFt: Double?
	public let population: Int?
	public let populationPeriod: String? = nil
	public let populationObservedOn: String?
	public let populationBasis: String?
	public let area: Double?
	public let landArea: Double?
	public let waterArea: Double?

    /// Legacy source spelling. The encoded response uses only county.
    public var district: String? { county }
    /// Legacy source spelling. The encoded response uses only countyName.
    public var districtName: String? { countyName }
    private enum CodingKeys: String, CodingKey { case map, nameRomanized, romanizationLanguage, name, nameLocal, type, state, stateName, county, countyName, country, countryName, latitude, longitude, timezone, city, distance, distanceMi, level, grain, parent, capitalOf, elevation, elevationFt, population, populationObservedOn, populationBasis, area, landArea, waterArea }
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        map = try values.decodeIfPresent(String.self, forKey: .map)
        nameRomanized = try values.decodeIfPresent(String.self, forKey: .nameRomanized)
        romanizationLanguage = try values.decodeIfPresent(String.self, forKey: .romanizationLanguage)
        name = try values.decodeIfPresent(String.self, forKey: .name)
        nameLocal = try values.decodeIfPresent(String.self, forKey: .nameLocal)
        type = try values.decodeIfPresent(String.self, forKey: .type)
        state = try values.decodeIfPresent(String.self, forKey: .state)
        stateName = try values.decodeIfPresent(String.self, forKey: .stateName)
        county = try decodeCountyWire(String.self, from: decoder, canonical: "county", legacy: "district")
        countyName = try decodeCountyWire(String.self, from: decoder, canonical: "countyName", legacy: "districtName")
        country = try values.decodeIfPresent(String.self, forKey: .country)
        countryName = try values.decodeIfPresent(String.self, forKey: .countryName)
        latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
        timezone = try values.decodeIfPresent(String.self, forKey: .timezone)
        city = try values.contains(.city)
            ? values.decodeIfPresent(String.self, forKey: .city)
            : decoder.legacyRelation(String.self, .id)
        distance = try values.decode(Double.self, forKey: .distance)
        distanceMi = try values.decode(Double.self, forKey: .distanceMi)
        level = try values.decodeIfPresent(String.self, forKey: .level)
        grain = try values.decodeIfPresent(String.self, forKey: .grain)
        parent = try values.decodeIfPresent(CityParent.self, forKey: .parent)
        capitalOf = try values.decodeIfPresent(String.self, forKey: .capitalOf)
        elevation = try values.decodeIfPresent(Double.self, forKey: .elevation)
        elevationFt = try values.decodeIfPresent(Double.self, forKey: .elevationFt)
        population = try values.decodeIfPresent(Int.self, forKey: .population)
        populationObservedOn = try values.decodeIfPresent(String.self, forKey: .populationObservedOn)
        populationBasis = try values.decodeIfPresent(String.self, forKey: .populationBasis)
        area = try values.decodeIfPresent(Double.self, forKey: .area)
        landArea = try values.decodeIfPresent(Double.self, forKey: .landArea)
        waterArea = try values.decodeIfPresent(Double.self, forKey: .waterArea)
    }
}

public struct CitySearch: Codable, Sendable {
	public let q: String
	public let match: String?
	public let country: String?
	public let state: String?
	public let cities: [City]
	public let type: String?
	public let grain: String?
	public let aliases: Bool?
	/// Returned only when cursor paging was requested.
	public let nextCursor: String?
	public let next: String?
	public let level: String?
}

public struct CityNearby: Codable, Sendable {
	public let cityName: String?
	public let next: String?
	public let city: String?
	public let state: String?
	public let country: String?
	public let radius: Double
	public let unit: String
	public let nearby: [CityNearest]
	/// Returned only when cursor paging was requested.
	public let nextCursor: String?
}

/// An area's share of ZIP addresses, with category shares measured independently.
public struct PostalMetro: Codable, Sendable {
	public let code: String
	public let name: String
	public let type: String
	public let share: Double?
	public let residentialShare: Double?
	public let businessShare: Double?
	public let otherShare: Double?
	public let sharePercent: Double?
}

/// A supported postal locality choice, independent of the scalar city.
public struct PostalLocality: Codable, Sendable {
	public let city: String?
	public let cityName: String?
	public let state: String
	public let stateName: String
}

public struct Postal: Codable, Sendable {
	public let map: String?
	public let postal: String
	public let city: String?
	public let cityName: String?
	public let cityNameLocal: String?
	/// Nil is unknown. An empty list has no eligible choices. One choice does not imply city.
	public let localities: [PostalLocality]?
	public let county: String?
	public let countyName: String?
	public let countyNameLocal: String?
	public let state: String?
	public let stateName: String?
	public let stateNameLocal: String?
	public let country: String
	public let countryName: String?
	public let latitude: Double?
	public let longitude: Double?
	public let timezone: String?

	/// Open ZIP type, including future values. Nil is unknown or absent.
	public let type: String?
	public let elevation: Double?
	public let elevationFt: Double?
	public let population: Int?
	public let populationPeriod: String? = nil
	public let area: Double?
	public let landArea: Double?
	public let waterArea: Double?
	public let currency: String?
	public let neighbors: [String]?
	public let metros: [PostalMetro]?
	public let propertyTax: PostalPropertyTax?
	public let tax: PostalTax?

    /// Legacy source spelling. The encoded response uses only county.
    public var district: String? { county }
    /// Legacy source spelling. The encoded response uses only countyName.
    public var districtName: String? { countyName }
    /// Legacy source spelling. The encoded response uses only countyNameLocal.
    public var districtNameLocal: String? { countyNameLocal }
    private enum CodingKeys: String, CodingKey { case map, postal, city, cityName, cityNameLocal, localities, county, countyName, countyNameLocal, state, stateName, stateNameLocal, country, countryName, latitude, longitude, timezone, type, elevation, elevationFt, population, area, landArea, waterArea, currency, neighbors, metros, propertyTax, tax }
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        map = try values.decodeIfPresent(String.self, forKey: .map)
        postal = try values.decode(String.self, forKey: .postal)
        city = try values.decodeIfPresent(String.self, forKey: .city)
        cityName = try values.decodeIfPresent(String.self, forKey: .cityName)
        cityNameLocal = try values.decodeIfPresent(String.self, forKey: .cityNameLocal)
        localities = try values.decodeIfPresent([PostalLocality].self, forKey: .localities)
        county = try decodeCountyWire(String.self, from: decoder, canonical: "county", legacy: "district")
        countyName = try decodeCountyWire(String.self, from: decoder, canonical: "countyName", legacy: "districtName")
        countyNameLocal = try decodeCountyWire(String.self, from: decoder, canonical: "countyNameLocal", legacy: "districtNameLocal")
        state = try values.decodeIfPresent(String.self, forKey: .state)
        stateName = try values.decodeIfPresent(String.self, forKey: .stateName)
        stateNameLocal = try values.decodeIfPresent(String.self, forKey: .stateNameLocal)
        country = try values.decode(String.self, forKey: .country)
        countryName = try values.decodeIfPresent(String.self, forKey: .countryName)
        latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
        timezone = try values.decodeIfPresent(String.self, forKey: .timezone)
        type = try values.decodeIfPresent(String.self, forKey: .type)
        elevation = try values.decodeIfPresent(Double.self, forKey: .elevation)
        elevationFt = try values.decodeIfPresent(Double.self, forKey: .elevationFt)
        population = try values.decodeIfPresent(Int.self, forKey: .population)
        area = try values.decodeIfPresent(Double.self, forKey: .area)
        landArea = try values.decodeIfPresent(Double.self, forKey: .landArea)
        waterArea = try values.decodeIfPresent(Double.self, forKey: .waterArea)
        currency = try values.decodeIfPresent(String.self, forKey: .currency)
        neighbors = try values.decodeIfPresent([String].self, forKey: .neighbors)
        metros = try values.decodeIfPresent([PostalMetro].self, forKey: .metros)
        propertyTax = try values.decodeIfPresent(PostalPropertyTax.self, forKey: .propertyTax)
        tax = try values.decodeIfPresent(PostalTax.self, forKey: .tax)
    }
}

public struct PostalNearbyItem: Codable, Sendable {
	public let map: String?
	public let postal: String
	public let city: String?
	public let cityName: String?
	public let state: String?
	public let country: String
	public let distance: Double
	public let distanceMi: Double
	public let metros: [PostalMetro]?
}

public struct PostalNearby: Codable, Sendable {
	public let postal: String
	public let country: String
	public let radius: Double
	public let unit: String
	public let nearby: [PostalNearbyItem]
	public let metros: [PostalMetro]?
}

public struct PostalDistanceEnd: Codable, Sendable {
	public let postal: String
	public let city: String?
	public let cityName: String?
	public let metros: [PostalMetro]?
}

public struct PostalDistance: Codable, Sendable {
	public let country: String
	public let from: PostalDistanceEnd
	public let to: PostalDistanceEnd
	public let distance: Double
	public let distanceMi: Double
}

public struct EmailDeep: Codable, Sendable {
	/// Suggested first name. Not a verified identity.
	public let firstName: String?
	public let noReply: Bool?
	public let tag: String?
	public let mailProvider: String?
	public let deliverable: Bool?
	public let catchall: Bool?
	/// Mailbox status: deliverable, undeliverable or risky. Null when unavailable.
	public let status: String?
	/// Why the address received this result, such as mailbox_full or mailbox_not_found. Null when unavailable.
	public let reason: String?
}

public struct Email: Codable, Sendable {
	public let email: String
	/// Suggested full address when the host is a known misspelling. Never a guess.
	public let didyoumean: String?
	public let valid: Bool
	public let free: Bool
	public let domain: String?
	public let domainType: String?
	public let domainValid: Bool?
	public let role: Bool
	public let disposable: Bool
	public let firstName: String?
	public let noReply: Bool?
	public let tag: String?
	public let mailProvider: String?
	public let deliverable: Bool?
	public let catchall: Bool?
	public let status: String?
	public let reason: String?
}





























































/// Optional numbering-plan location context, pooled on every plan.
public struct PhoneDeep: Codable, Sendable {
	public let state: String?
	public let stateName: String?
	public let timezone: String?
}

public struct Phone: Codable, Sendable {
	public let phone: String?
	public let valid: Bool
	public let country: String?
	public let type: String?
	public let national: String?
	public let international: String?
	public let state: String?
	public let stateName: String?
	public let timezone: String?
}

public struct Carrier: Codable, Sendable {
	public let cityName: String?
	public let phone: String?
	public let valid: Bool
	public let country: String?
	public let type: String?
	public let carrier: String?
	public let national: String?
	public let international: String?
	public let timezone: String?
	public let burner: Bool?
	public let city: String?
	public let state: String?
	public let stateName: String?
}

public struct Caller: Codable, Sendable {
	public let phone: String?
	public let valid: Bool
	public let country: String?
	public let type: String?
	public let national: String?
	public let international: String?
	public let state: String?
	public let stateName: String?
	public let timezone: String?
	/// CNAM record verbatim (all-caps telco artifact). Nil when no record,
	/// outside NANP, or invalid.
	public let caller: String?
}

public struct HLR: Codable, Sendable {
	public let phone: String?
	public let valid: Bool
	public let country: String?
	public let type: String?
	public let national: String?
	public let international: String?
	public let state: String?
	public let stateName: String?
	public let timezone: String?
	/// Assigned to a subscriber at the last check. Nil means unconfirmed.
	public let live: Bool?
	/// Handset reachable at the last check. Nil means unconfirmed.
	public let connected: Bool?
	public let roaming: Bool?
	public let roamingNetwork: String?
	public let roamingCountry: String?
	public let network: String?
	public let originalNetwork: String?
	public let mcc: String?
	public let mnc: String?
	public let assigned: Bool?
	public let reachable: Bool?
}

public struct MXRecord: Codable, Sendable {
	public let priority: Int
	public let host: String
}

public struct StackTechnology: Codable, Sendable {
	public let technology: String
	public let name: String
	public let version: String?
}

public struct StackDeep: Codable, Sendable {}

public struct Stack: Codable, Sendable {
	public let domain: String
	public let url: String
	public let checkedAt: String?
	public let cms: [StackTechnology]?
	public let servers: [StackTechnology]?
	public let frameworks: [StackTechnology]?
	public let ecommerce: [StackTechnology]?
	public let analytics: [StackTechnology]?
	public let chat: [StackTechnology]?
	public let payments: [StackTechnology]?
	public let hosting: [StackTechnology]?
	
}

extension Stack {
	private enum CodingKeys: String, CodingKey {
		case domain, url, checkedAt, cms, servers, frameworks, ecommerce, analytics, chat, payments, hosting
	}
	public init(from decoder: any Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		domain = try values.decode(String.self, forKey: .domain)
		url = try values.decode(String.self, forKey: .url)
		checkedAt = try values.decodeIfPresent(String.self, forKey: .checkedAt)
		cms = try values.decodeIfPresent([StackTechnology].self, forKey: .cms)
		servers = try values.decodeIfPresent([StackTechnology].self, forKey: .servers)
		frameworks = try values.decodeIfPresent([StackTechnology].self, forKey: .frameworks)
		ecommerce = try values.decodeIfPresent([StackTechnology].self, forKey: .ecommerce)
		analytics = try values.decodeIfPresent([StackTechnology].self, forKey: .analytics)
		chat = try values.decodeIfPresent([StackTechnology].self, forKey: .chat)
		payments = try values.decodeIfPresent([StackTechnology].self, forKey: .payments)
		hosting = try values.decodeIfPresent([StackTechnology].self, forKey: .hosting)
	}
	public func encode(to encoder: any Encoder) throws {
		var values = encoder.container(keyedBy: CodingKeys.self)
		try values.encode(domain, forKey: .domain)
		try values.encode(url, forKey: .url)
		try values.encode(checkedAt, forKey: .checkedAt)
		try values.encode(cms, forKey: .cms)
		try values.encode(servers, forKey: .servers)
		try values.encode(frameworks, forKey: .frameworks)
		try values.encode(ecommerce, forKey: .ecommerce)
		try values.encode(analytics, forKey: .analytics)
		try values.encode(chat, forKey: .chat)
		try values.encode(payments, forKey: .payments)
		try values.encode(hosting, forKey: .hosting)
	}

}

public struct DomainRegistration: Codable, Sendable {
	public let created: String?
	public let updated: String?
	public let expires: String?
	public let registrar: String?
	public let status: [String]?
	public let dnssec: Bool?
}

public struct DomainDeep: Codable, Sendable {
	public let registration: DomainRegistration?
}

public struct Domain: Codable, Sendable {
	public let domain: String
	/// True means unregistered, false means registered, nil means unknown.
	public let available: Bool?
	public let registration: DomainRegistration?
	public let registered: Bool?
}

/// Domain availability with nil for an unknown registration result.
public struct DomainResult: Codable, Sendable {
	public let domain: String
	public let registered: Bool?
	public let available: Bool?
	public let registration: DomainRegistration?
}

public struct ASN: Codable, Sendable {
	public let asn: UInt32
	public let name: String?
	public let country: String?
	public let countryName: String?
}


/// Network identity. Nil brand means unknown or ambiguous.
public struct Card: Codable, Sendable {
	public let bin: String
	public let brand: String?
	public let brandName: String?
	public let logo: String
	public let prefix: String?
	public let issuer: String?
	public let country: String?
	public let type: String?
	public let prepaid: Bool?
}

/// Optional recorded issuer details. Nil fields mean unknown.
public struct CardDeep: Codable, Sendable {
	public let prefix: String?
	public let issuer: String?
	public let country: String?
	public let type: String?
	public let prepaid: Bool?
}

/// A published DNS record. Value retains DNS presentation syntax, including TXT quoting.
public struct DNSRecord: Codable, Sendable {
	public let name: String
	public let type: String
	public let ttl: UInt32
	public let value: String
}

public struct DNS: Codable, Sendable {
	public let domain: String
	public let records: [DNSRecord]
}

public struct MX: Codable, Sendable {
	public let domain: String
	public let mx: [MXRecord]
}

public struct UseragentClient: Codable, Sendable {
	public let icon: String?
	public let name: String?
	public let type: String?
	public let version: String?
	public let category: String?
	public let vendor: String?
	public let url: String?
	public let engine: UseragentEngineDeep?
	public let brands: [UseragentBrowserBrand]
}

public struct UseragentDeviceDeep: Codable, Sendable {
	public let brandIcon: String?
	public let icon: String?
	public let architecture: String?
	public let type: String?
	public let brand: String?
	public let model: String?
	public let cpu: String?
	public let touchscreen: Bool?
}

public struct UseragentOSDeep: Codable, Sendable {
	public let icon: String?
	public let name: String?
	public let version: String?
	public let platform: String?
}

public struct UseragentBrowserBrand: Codable, Sendable {
	public let brand: String
	public let version: String
}

public struct UseragentBrowserDeep: Codable, Sendable {
	public let name: String?
	public let version: String?
	public let type: String?
	public let brands: [UseragentBrowserBrand]?
}

public struct UseragentEngineDeep: Codable, Sendable {
	public let icon: String?
	public let name: String?
	public let version: String?
}

public struct UseragentBot: Codable, Sendable {
	public let name: String?
	public let category: String?
	public let vendor: String?
	public let url: String?
}

public struct UseragentDeep: Codable, Sendable {
	public let device: UseragentDeviceDeep?
	public let os: UseragentOSDeep?
	public let browser: UseragentBrowserDeep?
	public let engine: UseragentEngineDeep?
	public let headless: Bool?
	public let bot: UseragentBot?
	public let ai: Bool?
}

public struct Useragent: Codable, Sendable {
	public let client: UseragentClient?
	public let useragent: String
	public let device: UseragentDeviceDeep?
	public let os: UseragentOSDeep?
	public let browser: UseragentBrowserDeep?
	public let bot: Bool
	public let mobile: Bool
	public let engine: UseragentEngineDeep?
	public let headless: Bool?
	public let ai: Bool?
	public let botDetails: UseragentBot?
}


/// One language by BCP 47 shortest code (en) or ISO 639-3 (eng). Codes are lowercase.
public struct Language: Codable, Sendable {
	public let language: String
	public let name: String?
	public let nameLocal: String?
	public let script: String?
	public let direction: String

	public let iso3: String?
	public let countries: [String]?
	
	private enum CodingKeys: String, CodingKey {
		case countries
		case direction
		case iso3 = "isoAlpha3"
		case language
		case name
		case nameLocal
		case script
	}
}

/// A parsed person name. Junk input returns valid false, never an error.
/// Gender comes from dictionary data and is nil when the data does not decide.
public struct Name: Codable, Sendable {
	public let name: String
	public let valid: Bool
	public let prefix: String?
	public let first: String?
	public let middle: String?
	public let last: String?
	public let suffix: String?
	public let gender: String?
	public let salutation: String?
	public let short: String?
	public let directory: String?
	public let initials: String?
}


// Clock responses from 2.3 onward use datetime; 2.2 clients still encode at.
private enum TimeTimestampKey: String, CodingKey { case at, datetime }

private func timeTimestampKeys(_ decoder: any Decoder) throws -> (KeyedDecodingContainer<TimeTimestampKey>, TimeTimestampKey) {
	let values = try decoder.container(keyedBy: TimeTimestampKey.self)
	return (values, values.contains(.datetime) ? .datetime : .at)
}

public struct TimezoneNextDST: Codable, Sendable {
	public let datetime: String
	public let dst: Bool
	public let offset: String
	public let abbreviation: String?

	public init(from decoder: any Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		let (clock, key) = try timeTimestampKeys(decoder)
		datetime = try clock.decode(String.self, forKey: key)
		dst = try values.decode(Bool.self, forKey: .dst)
		offset = try values.decode(String.self, forKey: .offset)
		abbreviation = try values.decodeIfPresent(String.self, forKey: .abbreviation)
	}
	public var at: String { datetime }
}

public typealias Time = Timezone

/// Serving timezone IDs and their pinned rule edition.
public struct TimeZones: Codable, Sendable {
	public let timezoneDatabaseVersion: String
	public let timezones: [String]?
	public let datetime: String?
	public let zones: [TimeZoneEntry]?

	private enum CodingKeys: String, CodingKey { case timezoneDatabaseVersion, timezones, datetime, zones }
	public init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		timezoneDatabaseVersion = values.contains(.timezoneDatabaseVersion) ? try values.decode(String.self, forKey: .timezoneDatabaseVersion) : ""
		timezones = try values.decodeIfPresent([String].self, forKey: .timezones)
		let (clock, key) = try timeTimestampKeys(decoder)
		datetime = try clock.decodeIfPresent(String.self, forKey: key)
		zones = try values.decodeIfPresent([TimeZoneEntry].self, forKey: .zones)
	}
	public func encode(to encoder: Encoder) throws {
		var values = encoder.container(keyedBy: CodingKeys.self)
		if !timezoneDatabaseVersion.isEmpty { try values.encode(timezoneDatabaseVersion, forKey: .timezoneDatabaseVersion) }
		try values.encodeIfPresent(timezones, forKey: .timezones)
		try values.encodeIfPresent(datetime, forKey: .datetime)
		try values.encodeIfPresent(zones, forKey: .zones)
	}
	public var at: String? { datetime }
}

public struct Timezone: Codable, Sendable {
	public let location: TimeLocation?
	public let latitude: Double?
	public let longitude: Double?
	public let timezone: String?
	public let abbreviation: String?
	public let offset: String?
	public let dst: Bool?
	public let datetime: String?
	public let unix: Int64?
	public let to: [TimezoneConversionTarget]?
	public let targets: [TimezoneConversionTarget]?
	public let standardOffset: String?
	public let standardOffsetSeconds: Int?
	public let dstOffsetSeconds: Int?
	public let season: TimeSeason?
	public let timezoneDatabaseVersion: String?
	public let resolution: TimeResolution?
	public let name: String?
	public let offsetMinutes: Int?
	public let offsetSeconds: Int?
	public let nextDst: TimezoneNextDST?

	public init(from decoder: any Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		let (clock, key) = try timeTimestampKeys(decoder)
		location = try values.decodeIfPresent(TimeLocation.self, forKey: .location)
		latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
		longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
		timezone = try values.decodeIfPresent(String.self, forKey: .timezone)
		abbreviation = try values.decodeIfPresent(String.self, forKey: .abbreviation)
		offset = try values.decodeIfPresent(String.self, forKey: .offset)
		dst = try values.decodeIfPresent(Bool.self, forKey: .dst)
		datetime = try clock.decodeIfPresent(String.self, forKey: key)
		unix = try values.decodeIfPresent(Int64.self, forKey: .unix)
		if let legacy = try? values.decode(TimezoneConversionTarget.self, forKey: .to) {
            to = [legacy]
        } else {
            to = try values.decodeIfPresent([TimezoneConversionTarget].self, forKey: .to)
        }
		targets = try values.decodeIfPresent([TimezoneConversionTarget].self, forKey: .targets)
		standardOffset = try values.decodeIfPresent(String.self, forKey: .standardOffset)
		standardOffsetSeconds = try values.decodeIfPresent(Int.self, forKey: .standardOffsetSeconds)
		dstOffsetSeconds = try values.decodeIfPresent(Int.self, forKey: .dstOffsetSeconds)
		season = try values.decodeIfPresent(TimeSeason.self, forKey: .season)
		timezoneDatabaseVersion = try values.decodeIfPresent(String.self, forKey: .timezoneDatabaseVersion)
		resolution = try values.decodeIfPresent(TimeResolution.self, forKey: .resolution)
		name = try values.decodeIfPresent(String.self, forKey: .name)
		offsetMinutes = try values.decodeIfPresent(Int.self, forKey: .offsetMinutes)
		offsetSeconds = try values.decodeIfPresent(Int.self, forKey: .offsetSeconds)
		nextDst = try values.decodeIfPresent(TimezoneNextDST.self, forKey: .nextDst)
	}
	public var at: String? { datetime }
}

public struct TimezoneConversionTarget: Codable, Sendable {
	public let timezone: String
	public let abbreviation: String?
	public let offset: String
	public let dst: Bool
	public let datetime: String
	public let unix: Int64?
	public let name: String?
	public let offsetMinutes: Int?
	public let offsetSeconds: Int?

	public init(from decoder: any Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		let (clock, key) = try timeTimestampKeys(decoder)
		timezone = try values.decode(String.self, forKey: .timezone)
		abbreviation = try values.decodeIfPresent(String.self, forKey: .abbreviation)
		offset = try values.decode(String.self, forKey: .offset)
		dst = try values.decode(Bool.self, forKey: .dst)
		datetime = try clock.decode(String.self, forKey: key)
		unix = try values.decodeIfPresent(Int64.self, forKey: .unix)
		name = try values.decodeIfPresent(String.self, forKey: .name)
		offsetMinutes = try values.decodeIfPresent(Int.self, forKey: .offsetMinutes)
		offsetSeconds = try values.decodeIfPresent(Int.self, forKey: .offsetSeconds)
	}
	public var at: String { datetime }
}

/// Calendar facts. Ambiguous or invalid input has valid false and nil calendar fields.
public struct DateInfo: Codable, Sendable {
	public let date: String
	public let valid: Bool
	public let unix: Int64?
	public let to: String?
	public let days: Int?
	public let year: Int?
	public let month: Int?
	public let monthName: String?
	public let day: Int?
	public let weekday: Int?
	public let weekdayName: String?
	public let week: Int?
	public let weekYear: Int?
	public let dayOfYear: Int?
	public let quarter: Int?
	public let leap: Bool?
	public let daysInMonth: Int?
}

public struct Holiday: Codable, Sendable {
	public let date: String
	public let name: String
	public let nameLocal: String?
	/// public for an official day off, observance for cultural days.
	public let type: String
	public let regions: [String]?
	public let substitute: Bool
}

public struct HolidayYear: Codable, Sendable {
	public let country: String
	public let year: Int
	public let holidays: [Holiday]
	public let month: Int?
}

public struct HolidayDate: Codable, Sendable {
	public let country: String
	public let date: String
	public let holiday: Holiday?
	public let holidays: [Holiday]
	public let completeness: String?
}

public struct Elevation: Codable, Sendable {
	public let latitude: Double
	public let longitude: Double
	public let elevation: Double?
	public let elevationFt: Double?
	public let resolution: Double?
}

/// Electoral district at the requested coordinates. Codes preserve leading zeros.
public struct PointElectoral: Codable, Sendable {
	public let code: String
	public let name: String?
	public let congress: Int?
}

public struct PointDeep: Codable, Sendable {
	public let nearest: PointCity?
	public let elevation: Double?
	public let elevationFt: Double?
	public let resolution: Double?
	public let electoral: PointElectoral?

    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        nearest = try values.contains(.nearest)
            ? values.decodeIfPresent(PointCity.self, forKey: .nearest)
            : decoder.legacyRelation(PointCity.self, .city)
        elevation = try values.decodeIfPresent(Double.self, forKey: .elevation)
        elevationFt = try values.decodeIfPresent(Double.self, forKey: .elevationFt)
        resolution = try values.decodeIfPresent(Double.self, forKey: .resolution)
        electoral = try values.decodeIfPresent(PointElectoral.self, forKey: .electoral)
    }
}

public struct Point: Codable, Sendable {
	public let nearest: PointCity?
	public let latitude: Double
	public let longitude: Double
	public let country: String?
	public let countryName: String?
	public let state: String?
	public let stateName: String?
	public let county: String?
	public let countyName: String?

	public let timezone: String?
	public let elevation: Double?
	public let elevationFt: Double?
	public let resolution: Double?
	public let electoral: PointElectoral?

    /// Legacy source spelling. The encoded response uses only county.
    public var district: String? { county }
    /// Legacy source spelling. The encoded response uses only countyName.
    public var districtName: String? { countyName }
    private enum CodingKeys: String, CodingKey { case nearest, latitude, longitude, country, countryName, state, stateName, county, countyName, timezone, elevation, elevationFt, resolution, electoral }
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        nearest = try values.contains(.nearest)
            ? values.decodeIfPresent(PointCity.self, forKey: .nearest)
            : decoder.legacyRelation(PointCity.self, .city)
        latitude = try values.decode(Double.self, forKey: .latitude)
        longitude = try values.decode(Double.self, forKey: .longitude)
        country = try values.decodeIfPresent(String.self, forKey: .country)
        countryName = try values.decodeIfPresent(String.self, forKey: .countryName)
        state = try values.decodeIfPresent(String.self, forKey: .state)
        stateName = try values.decodeIfPresent(String.self, forKey: .stateName)
        county = try decodeCountyWire(String.self, from: decoder, canonical: "county", legacy: "district")
        countyName = try decodeCountyWire(String.self, from: decoder, canonical: "countyName", legacy: "districtName")
        timezone = try values.decodeIfPresent(String.self, forKey: .timezone)
        elevation = try values.decodeIfPresent(Double.self, forKey: .elevation)
        elevationFt = try values.decodeIfPresent(Double.self, forKey: .elevationFt)
        resolution = try values.decodeIfPresent(Double.self, forKey: .resolution)
        electoral = try values.decodeIfPresent(PointElectoral.self, forKey: .electoral)
    }
}

public struct WeatherForecastPeriod: Codable, Sendable {
	public let name: String
	public let start: String?
	public let end: String?
	public let daytime: Bool?
	public let temperature: Double?
	public let temperatureF: Double?
	public let precipitationChance: Double?
	public let windSpeed: Double?
	public let windSpeedMph: Double?
	public let windDirection: Double?
	public let condition: String?
	public let conditionName: String?
	public let conditionEmoji: String?
}

public struct WeatherAlert: Codable, Sendable {
	public let event: String
	public let severity: String?
	public let urgency: String?
	public let headline: String?
	public let onset: String?
	public let expires: String?
}

public struct WeatherHour: Codable, Sendable {
	public let at: String?
	public let daytime: Bool?
	public let temperature: Double?
	public let temperatureF: Double?
	public let humidity: Double?
	public let precipitationChance: Double?
	public let windSpeed: Double?
	public let windSpeedMph: Double?
	public let windDirection: Double?
	public let condition: String?
	public let conditionName: String?
	public let conditionEmoji: String?
	public let feelsLike: Double?
	public let feelsLikeF: Double?
	public let windGust: Double?
	public let windGustMph: Double?
}

public struct WeatherDeep: Codable, Sendable {
	public let forecast: [WeatherForecastPeriod]?
	public let alerts: [WeatherAlert]?
	public let hours: [WeatherHour]?
	public let history: WeatherHistory?
	public let minutes: [WeatherMinute]?
	public let days: [WeatherDay]?
	public let air: WeatherAir?
	public let current: WeatherCurrentDetails?
}

public struct WeatherHistory: Codable, Sendable {
	public let date: String?
	public let high: Double?
	public let highF: Double?
	public let low: Double?
	public let lowF: Double?
	public let precipitation: Double?
	public let precipitationIn: Double?
	public let windMax: Double?
	public let windMaxMph: Double?
	public let sunrise: String?
	public let sunset: String?
	public let moonPhase: String?
	public let moonPhaseName: String?
	public let moonPhaseEmoji: String?
}

public struct WeatherCurrent: Codable, Sendable {
	public let temperature: Double?
	public let temperatureF: Double?
	public let feelsLike: Double?
	public let feelsLikeF: Double?
	public let humidity: Double?
	public let windSpeed: Double?
	public let windSpeedMph: Double?
	public let windDirection: Double?
	public let condition: String?
	public let conditionName: String?
	public let conditionEmoji: String?
	public let observedAt: String?

public let dewpoint: Double?
	public let dewpointF: Double?
	public let windGust: Double?
	public let windGustMph: Double?
	public let pressure: Double?
	public let pressureInhg: Double?
	public let visibility: Double?
	public let visibilityMi: Double?
}

public struct WeatherStation: Codable, Sendable {
	public let id: String
	public let name: String?
	public let distance: Double?
	public let distanceMi: Double?
}

public struct Weather: Codable, Sendable {
	public let latitude: Double
	public let longitude: Double
	public let current: WeatherCurrent
	public let station: WeatherStation?
	public let forecast: [WeatherForecastPeriod]?
	public let alerts: [WeatherAlert]?
	public let hours: [WeatherHour]?
	public let history: WeatherHistory?
	public let minutes: [WeatherMinute]?
	public let days: [WeatherDay]?
	public let air: WeatherAir?
}

public struct EmojiSkin: Codable, Sendable {
	public let emoji: String
	public let tone: String
	public let unicode: String?
	public let hex: String?
}

public struct Emoji: Codable, Sendable {
	public let emoji: String
	public let name: String?
	public let shortcodes: [String]
	public let category: String?
	public let artwork: [String: EmojiArtwork]?
	public let subcategory: String?
	public let base: String?
	public let variants: [EmojiVariant]?
	public let codepoints: [String]?
	public let hex: String?
	public let status: String?
	public let version: String?
	public let keywords: [String]?
	public let skins: [EmojiSkin]?
}

public struct EmojiSearch: Codable, Sendable {
	public let total: Int?
	public let nextOffset: Int?
	public let q: String?
	public let emojis: [Emoji]
	public let next: String?
}

public struct WeatherMinute: Codable, Sendable {
	public let at: String?
	/// Instantaneous precipitation rate in mm/hour.
	public let precipitationRate: Double?
	/// Instantaneous precipitation rate in inches/hour.
	public let precipitationRateIn: Double?
	public let type: String?

	private enum CodingKeys: String, CodingKey {
		case at, type
		case precipitationRate = "precipitation_rate"
		case precipitationRateIn = "precipitation_rate_in"
	}

	public init(from decoder: any Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		at = try values.decodeIfPresent(String.self, forKey: .at)
		type = try values.decodeIfPresent(String.self, forKey: .type)
		precipitationRate = try decodeISOWire(Double.self, from: decoder,
			canonical: "precipitation_rate", camelCase: "precipitationRate", legacy: ["precipitation"])
		precipitationRateIn = try decodeISOWire(Double.self, from: decoder,
			canonical: "precipitation_rate_in", camelCase: "precipitationRateIn", legacy: ["precipitation_in", "precipitationIn"])
	}

	public func encode(to encoder: any Encoder) throws {
		var values = encoder.container(keyedBy: CodingKeys.self)
		try values.encodeIfPresent(at, forKey: .at)
		try values.encodeIfPresent(precipitationRate, forKey: .precipitationRate)
		try values.encodeIfPresent(precipitationRateIn, forKey: .precipitationRateIn)
		try values.encodeIfPresent(type, forKey: .type)
	}
}

public struct WeatherDay: Codable, Sendable {
	public let date: String?
	public let high: Double?
	public let highF: Double?
	public let low: Double?
	public let lowF: Double?
	public let precipitationChance: Double?
	public let condition: String?
	public let conditionName: String?
	public let conditionEmoji: String?
	public let sunrise: String?
	public let sunset: String?
	public let moonPhase: String?
	public let moonPhaseName: String?
	public let moonPhaseEmoji: String?
}

public struct WeatherAir: Codable, Sendable {
	public let aqi: Double?
	public let aqiName: String?
	public let pm25: Double?
	public let pm10: Double?
}

public struct Address: Codable, Sendable {
	public let cityName: String?
	public let address: String?
	public let valid: Bool
	public let registered: Bool?
	public let number: String?
	public let street: String?
	public let unit: String?
	public let city: String?
	public let county: String?
	public let countyName: String?
	public let state: String?
	public let stateName: String?
	public let postal: String?
	public let country: String?
	public let countryName: String?
	public let latitude: Double?
	public let longitude: Double?
	

    /// Legacy source spelling. The encoded response uses only county.
    public var district: String? { county }
    /// Legacy source spelling. The encoded response uses only countyName.
    public var districtName: String? { countyName }
    private enum CodingKeys: String, CodingKey { case cityName, address, valid, registered, number, street, unit, city, county, countyName, state, stateName, postal, country, countryName, latitude, longitude, electoral }
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        cityName = try values.decodeIfPresent(String.self, forKey: .cityName)
        address = try values.decodeIfPresent(String.self, forKey: .address)
        valid = try values.decode(Bool.self, forKey: .valid)
        registered = try values.decodeIfPresent(Bool.self, forKey: .registered)
        number = try values.decodeIfPresent(String.self, forKey: .number)
        street = try values.decodeIfPresent(String.self, forKey: .street)
        unit = try values.decodeIfPresent(String.self, forKey: .unit)
        city = try values.decodeIfPresent(String.self, forKey: .city)
        county = try decodeCountyWire(String.self, from: decoder, canonical: "county", legacy: "district")
        countyName = try decodeCountyWire(String.self, from: decoder, canonical: "countyName", legacy: "districtName")
        state = try values.decodeIfPresent(String.self, forKey: .state)
        stateName = try values.decodeIfPresent(String.self, forKey: .stateName)
        postal = try values.decodeIfPresent(String.self, forKey: .postal)
        country = try values.decodeIfPresent(String.self, forKey: .country)
        countryName = try values.decodeIfPresent(String.self, forKey: .countryName)
        electoral = try values.decodeIfPresent(PointElectoral.self, forKey: .electoral)
        latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
    }
	public let electoral: PointElectoral?
}

public struct AddressSuggestion: Codable, Sendable {
	public let cityName: String?
	public let address: String
	public let number: String?
	public let street: String?
	public let unit: String?
	public let city: String?
	public let state: String?
	public let postal: String?
	public let latitude: Double?
	public let longitude: Double?
}

public struct AddressSearch: Codable, Sendable {
	public let cityName: String?
	public let q: String
	public let postal: String?
	public let city: String?
	public let state: String?
	public let country: String?
	public let addresses: [AddressSuggestion]
	/// Why suggestions are empty: more_input, missing_context or no_matches. Null with suggestions. Open to future values. Operational failures are errors.
	public let reason: String?
}

public struct CompanyCountry: Codable, Sendable {
	public let name: String?
	public let blocs: [String]
	/// Levy name, such as VAT, GST or sales tax. Null when unknown or not applicable.
	public let tax: String?
}

public struct CompanyDeep: Codable, Sendable {
	public let activity: String?
	public let stateName: String?
	public let countryName: String?
	public let vat: String?
	public let gst: Bool?
	public let acn: String?
	public let siren: String?
	public let siege: Bool?
	public let kind: String?
	public let invoice: String?
}

public struct Company: Codable, Sendable {
	public let company: String?
	public let valid: Bool
	public let registered: Bool?
	public let country: String?
	public let type: String?
	public let name: String?
	public let active: Bool?
	public let address: String?
	public let city: String?
	public let state: String?
	public let postal: String?
	public let activity: String?
	public let stateName: String?
	public let countryName: String?
	public let vat: String?
	public let gst: Bool?
	public let acn: String?
	public let siren: String?
	public let siege: Bool?
	public let kind: String?
	public let invoice: String?
}

public struct AddressDeep: Codable, Sendable {
	public let electoral: PointElectoral?
}


public struct NAICSChild: Codable, Sendable {
	public let naics: String
	public let name: String
}

/// A classification exclusion. Generic exclusions can have no linked codes.
public struct NAICSExclusion: Codable, Sendable {
	public let description: String
	public let codes: [NAICSChild]
}

/// A query token corrected only during typo fallback.
public struct NAICSCorrection: Codable, Sendable {
	public let from: String
	public let to: String
}

/// The actual title, activity term or code that matched a search.
public struct NAICSMatch: Codable, Sendable {
	/// Currently name, term or naics. Future fields remain decodable.
	public let field: String
	public let text: String
	/// Empty for exact, plural and prefix matches.
	public let corrections: [NAICSCorrection]
}

public struct NAICS: Codable, Sendable {
	public let naics: String
	public let name: String
	public let level: Int
	public let parent: String?
	public let parentName: String?
	public let year: Int
	public let country: String
	public let description: String?
	public let children: [NAICSChild]?
	public let exclusions: [NAICSExclusion]?
}

public struct NAICSSearch: Codable, Sendable {
	public let q: String
	public let year: Int
	public let country: String
	public let results: [NAICSSearchItem]?
	public let industries: [NAICSSearchItem]?
}


public struct CountryDeep: Codable, Sendable {
	/// Latest available GDP and GDP per person in current US dollars.
	public let gdp: Double?
	public let gdpPerCapita: Double?
	/// Annual percent change; negative values indicate decline.
	public let populationGrowth: Double?
	/// Shares of population, from 0 to 100.
	public let urbanPopulation: Double?
	public let internetUsers: Double?
	public let iso3: String?
	public let numeric: Int?
	public let fullName: String?
	public let demonym: String?
	public let capital: String?
	public let capitalLat: Double?
	public let capitalLon: Double?
	public let region: String?
	public let subregion: String?
	public let population: Int?
	@available(*, deprecated, message: "No longer returned; retained for source compatibility")
	public let populationPeriod: String? = nil
	public let area: Double?
	/// Land area in km2.
	public let landArea: Double?
	/// Water area in km2.
	public let waterArea: Double?
	/// Coastline length in km. Zero is a known landlocked coastline.
	public let coastline: Double?
	/// Mean elevation in metres above sea level.
	public let elevation: Double?
	public let lowestPoint: CountryElevationPoint?
	public let highestPoint: CountryElevationPoint?
	public let tld: String?
	public let borders: [String]?
	public let blocs: [String]?
	public let tax: CountryTax?
	public var taxRate: Double? { tax?.rate }
	/// Historical flat payload only; omitted from current encoding.
	public let taxIdFormat: String?
	public let taxIdRegex: String?
	public let weekStart: String?
	public let units: String?
	public let drivingSide: String?
	public let plugs: [String]?
	public let voltage: Int?
	public let frequency: Int?
	public let emergency: CountryEmergency?
	public let postalFormat: String?
	public let postalRegex: String?
	public let ioc: String?
	public let fifa: String?
	public let plate: String?

	private enum CodingKeys: String, CodingKey {
		case iso3 = "isoAlpha3"
		case numeric = "isoNumeric"
		case gdpUsd, gdpPerCapitaUsd, populationGrowthPercent, urbanPopulationPercent, internetUsersPercent, elevationAverage, gdp, gdpPerCapita, populationGrowth, urbanPopulation, internetUsers,  fullName, demonym, capital, capitalLat, capitalLon, region, subregion, population, area, landArea, waterArea, coastline, elevation, lowestPoint, highestPoint, tld, borders, blocs, tax, weekStart, units, drivingSide, plugs, voltage, frequency, emergency, postalFormat, postalRegex, ioc, fifa, plate
	}
	public let gdpUsd: Double?
	public let gdpPerCapitaUsd: Double?
	public let populationGrowthPercent: Double?
	public let urbanPopulationPercent: Double?
	public let internetUsersPercent: Double?
	/// Average terrain elevation in meters above sea level.
	public let elevationAverage: Double?
 private enum LegacyTaxKeys:String,CodingKey {case taxRate,taxIdFormat,taxIdRegex}
 public init(from decoder:any Decoder)throws {
  let values=try decoder.container(keyedBy:CodingKeys.self)
  gdp=try values.decodeIfPresent(Double.self,forKey:.gdp)
  gdpPerCapita=try values.decodeIfPresent(Double.self,forKey:.gdpPerCapita)
  populationGrowth=try values.decodeIfPresent(Double.self,forKey:.populationGrowth)
  urbanPopulation=try values.decodeIfPresent(Double.self,forKey:.urbanPopulation)
  internetUsers=try values.decodeIfPresent(Double.self,forKey:.internetUsers)
  iso3 = try decodeISOWire(String.self, from: decoder, canonical: "iso_alpha3", camelCase: "isoAlpha3", legacy: ["iso3"])
  numeric = try decodeISOWire(Int.self, from: decoder, canonical: "iso_numeric", camelCase: "isoNumeric", legacy: ["numeric"])
  fullName=try values.decodeIfPresent(String.self,forKey:.fullName)
  demonym=try values.decodeIfPresent(String.self,forKey:.demonym)
  capital=try values.decodeIfPresent(String.self,forKey:.capital)
  capitalLat=try values.decodeIfPresent(Double.self,forKey:.capitalLat)
  capitalLon=try values.decodeIfPresent(Double.self,forKey:.capitalLon)
  region=try values.decodeIfPresent(String.self,forKey:.region)
  subregion=try values.decodeIfPresent(String.self,forKey:.subregion)
  population=try values.decodeIfPresent(Int.self,forKey:.population)
  area=try values.decodeIfPresent(Double.self,forKey:.area)
  landArea=try values.decodeIfPresent(Double.self,forKey:.landArea)
  waterArea=try values.decodeIfPresent(Double.self,forKey:.waterArea)
  coastline=try values.decodeIfPresent(Double.self,forKey:.coastline)
  elevation=try values.decodeIfPresent(Double.self,forKey:.elevation)
  lowestPoint=try values.decodeIfPresent(CountryElevationPoint.self,forKey:.lowestPoint)
  highestPoint=try values.decodeIfPresent(CountryElevationPoint.self,forKey:.highestPoint)
  tld=try values.decodeIfPresent(String.self,forKey:.tld)
  borders=try values.decodeIfPresent([String].self,forKey:.borders)
  blocs=try values.decodeIfPresent([String].self,forKey:.blocs)
  weekStart=try values.decodeIfPresent(String.self,forKey:.weekStart)
  units=try values.decodeIfPresent(String.self,forKey:.units)
  drivingSide=try values.decodeIfPresent(String.self,forKey:.drivingSide)
  plugs=try values.decodeIfPresent([String].self,forKey:.plugs)
  voltage=try values.decodeIfPresent(Int.self,forKey:.voltage)
  frequency=try values.decodeIfPresent(Int.self,forKey:.frequency)
  emergency=try values.decodeIfPresent(CountryEmergency.self,forKey:.emergency)
  postalFormat=try values.decodeIfPresent(String.self,forKey:.postalFormat)
  postalRegex=try values.decodeIfPresent(String.self,forKey:.postalRegex)
  ioc=try values.decodeIfPresent(String.self,forKey:.ioc)
  fifa=try values.decodeIfPresent(String.self,forKey:.fifa)
  plate=try values.decodeIfPresent(String.self,forKey:.plate)
  gdpUsd=try values.decodeIfPresent(Double.self,forKey:.gdpUsd)
  gdpPerCapitaUsd=try values.decodeIfPresent(Double.self,forKey:.gdpPerCapitaUsd)
  populationGrowthPercent=try values.decodeIfPresent(Double.self,forKey:.populationGrowthPercent)
  urbanPopulationPercent=try values.decodeIfPresent(Double.self,forKey:.urbanPopulationPercent)
  internetUsersPercent=try values.decodeIfPresent(Double.self,forKey:.internetUsersPercent)
  elevationAverage=try values.decodeIfPresent(Double.self,forKey:.elevationAverage)
  let legacy=try decoder.container(keyedBy:LegacyTaxKeys.self)
  if let nested=try? values.decode(CountryTax.self,forKey:.tax) { tax=nested;taxIdFormat=nil;taxIdRegex=nil }
  else {
   let name=try values.decodeIfPresent(String.self,forKey:.tax)
   tax=name != nil || legacy.contains(.taxRate) || legacy.contains(.taxIdFormat) || legacy.contains(.taxIdRegex)
    ? CountryTax(name:name,rate:try legacy.decodeIfPresent(Double.self,forKey:.taxRate)) : nil
   taxIdFormat=try legacy.decodeIfPresent(String.self,forKey:.taxIdFormat)
   taxIdRegex=try legacy.decodeIfPresent(String.self,forKey:.taxIdRegex)
  }
 }

}

public struct CountryElevationPoint: Codable, Sendable {
	public let name: String?
	/// Elevation in metres above sea level. Values below sea level are negative.
	public let elevation: Double
}


public struct CountryEmergency: Codable, Sendable {
	public let police: String?
	public let ambulance: String?
	public let fire: String?
}


public struct StateTax: Codable, Sendable {
	public let name: String?
	/// Reference rate in percent.
	public let rate: Double?
}

public struct PostalTax: Codable, Sendable {
	public let name: String?
	/// Combined ZIP rate and its components, in percent.
	public let rate: Double?
	public let rateState: Double?
	public let rateCounty: Double?
	public let rateCity: Double?
	public let rateSpecial: Double?
}

public struct StateDeep: Codable, Sendable {
 public let population:Int?
 @available(*,deprecated,message:"No longer returned; retained for source compatibility")
 public let populationPeriod:String? = nil
 public let area:Double?
 public let tax:StateTax?
 /// Historical Deep read members retained for existing source consumers.
 public let fips:String?
 public let capital:String?
 public let areaCodes:[String]?
 public var taxRate:Double? {tax?.rate}
 private enum CodingKeys:String,CodingKey {case population,area,tax}
 private enum LegacyKeys:String,CodingKey {case fips,capital,areaCodes,taxRate}
 public init(from decoder:any Decoder)throws {
  let values=try decoder.container(keyedBy:CodingKeys.self)
  let legacy=try decoder.container(keyedBy:LegacyKeys.self)
  population=try values.decodeIfPresent(Int.self,forKey:.population)
  area=try values.decodeIfPresent(Double.self,forKey:.area)
  fips=try legacy.decodeIfPresent(String.self,forKey:.fips)
  capital=try legacy.decodeIfPresent(String.self,forKey:.capital)
  areaCodes=try legacy.decodeIfPresent([String].self,forKey:.areaCodes)
  if let nested=try? values.decode(StateTax.self,forKey:.tax) {tax=nested}
  else {
   let name=try values.decodeIfPresent(String.self,forKey:.tax)
   let rate=try legacy.decodeIfPresent(Double.self,forKey:.taxRate)
   tax=name != nil || rate != nil ? StateTax(name:name,rate:rate) : nil
  }
 }
}


public struct StateCountyDeep: Codable, Sendable {
	public let population: Int?
	@available(*, deprecated, message: "No longer returned; retained for source compatibility")
	public let populationPeriod: String? = nil


	private enum CodingKeys: String, CodingKey {
		case population
	}
}


public struct CountyDeep: Codable, Sendable {
	public let population: Int?
	@available(*, deprecated, message: "No longer returned; retained for source compatibility")
	public let populationPeriod: String? = nil
	public let area: Double?
	public let landArea: Double?
	public let waterArea: Double?
	public let seat: CountySeat?
	/// Median annual property tax payable on owner-occupied homes in this statistical area. Null when unsupported, missing or censored.
	public let propertyTax: PropertyTax?

	private enum CodingKeys: String, CodingKey {
		case population, area, landArea, waterArea, seat, propertyTax
	}
}


public struct CityDeep: Codable, Sendable {
	public let capitalOf: String?
	public let elevation: Double?
	public let elevationFt: Double?
	public let population: Int?
	@available(*, deprecated, message: "No longer returned; retained for source compatibility")
	public let populationPeriod: String? = nil
	/// Exact date and published counting basis, only for an admitted dated observation.
	public let populationObservedOn: String?
	public let populationBasis: String?
	public let area: Double?
	public let landArea: Double?
	public let waterArea: Double?

	private enum CodingKeys: String, CodingKey {
		case capitalOf, elevation, elevationFt, population, populationObservedOn, populationBasis, area, landArea, waterArea
	}
}


/// Postal-area property-tax estimate. Currency belongs to the surrounding Postal profile.
public struct PostalPropertyTax: Codable, Sendable {
	/// Median annual tax payable, not a rate or an individual property bill.
	public let annualMedian: Double
	/// Present only in older richer responses. Current Postal currency is in the surrounding profile.
	public let currency: String?
	/// Present only when an older response supplies its reporting period.
	public let period: String?
}

public struct PostalDeep: Codable, Sendable {
	public let elevation: Double?
	public let elevationFt: Double?
	public let population: Int?
	@available(*, deprecated, message: "No longer returned; retained for source compatibility")
	public let populationPeriod: String? = nil
	public let area: Double?
	public let landArea: Double?
	public let waterArea: Double?
	public let currency: String?
	/// Same-country postal codes, preserving leading zeros and source order.
	public let neighbors: [String]?
	public let metros: [PostalMetro]?
	public let tax: PostalTax?
	/// Median annual property tax payable on owner-occupied homes in this statistical area. Null when unsupported, missing or censored.
	public let propertyTax: PostalPropertyTax?

	private enum CodingKeys: String, CodingKey {
		case elevation, elevationFt, population, area, landArea, waterArea, currency, neighbors, metros, tax, propertyTax
	}
}


public struct PostalMetroDeep: Codable, Sendable {
	public let metros: [PostalMetro]?
}





public struct CarrierDeep: Codable, Sendable {
	public let city: String?
	public let state: String?
	public let stateName: String?
}


public struct HLRDeep: Codable, Sendable {
	public let roaming: Bool?
	public let roamingNetwork: String?
	public let roamingCountry: String?
	public let network: String?
	public let originalNetwork: String?
	public let mcc: String?
	public let mnc: String?
}


public struct LanguageDeep: Codable, Sendable {
 /// Historical Deep read members; current canonical responses keep these facts in Core.
 public let iso3:String?
 public let countries:[String]?
 private enum LegacyKeys:String,CodingKey {case countries}
 public init(from decoder:any Decoder)throws {
  iso3=try decodeISOWire(String.self,from:decoder,canonical:"iso_alpha3",camelCase:"isoAlpha3",legacy:["iso3"])
  countries=try decoder.container(keyedBy:LegacyKeys.self).decodeIfPresent([String].self,forKey:.countries)
 }
 public func encode(to encoder:any Encoder)throws {_ = encoder.container(keyedBy:LegacyKeys.self)}
}


public struct NameDeep: Codable, Sendable {
	public let gender: String?
	public let short: String?
	public let directory: String?
	public let initials: String?
}


public struct TimeResolutionAlternative: Codable, Sendable {
	public let datetime: String?
	public let unix: Int64?
	public let offset: String?

	public init(from decoder: any Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		let (clock, key) = try timeTimestampKeys(decoder)
		datetime = try clock.decodeIfPresent(String.self, forKey: key)
		unix = try values.decodeIfPresent(Int64.self, forKey: .unix)
		offset = try values.decodeIfPresent(String.self, forKey: .offset)
	}
	public var at: String? { datetime }
}

public struct TimeResolution: Codable, Sendable {
	public let kind: String?
	public let policy: String?
	public let adjustmentSeconds: Int?
	public let alternatives: [TimeResolutionAlternative]?
}

public struct TimezoneDeep: Codable, Sendable {
	public let standardOffset: String?
	public let standardOffsetSeconds: Int?
	public let dstOffsetSeconds: Int?
	public let season: TimeSeason?
	public let timezoneDatabaseVersion: String?
	public let resolution: TimeResolution?
	public let name: String?
	public let offsetMinutes: Int?
	public let offsetSeconds: Int?
	public let nextDst: TimezoneNextDST?
}


public struct TimezoneConversionTargetDeep: Codable, Sendable {
	public let name: String?
	public let offsetMinutes: Int?
	public let offsetSeconds: Int?
}


public struct DateInfoDeep: Codable, Sendable {
	public let year: Int?
	public let month: Int?
	public let monthName: String?
	public let day: Int?
	public let weekday: Int?
	public let weekdayName: String?
	public let week: Int?
	public let weekYear: Int?
	public let dayOfYear: Int?
	public let quarter: Int?
	public let leap: Bool?
	public let daysInMonth: Int?
}


public struct PointCity: Codable, Sendable {
	public let city: String?
	public let name: String
	public let nameLocal: String?
	public let type: String?
	public let state: String?
	public let stateName: String?
	public let country: String
	public let countryName: String?
	public let latitude: Double?
	public let longitude: Double?
	public let distance: Double
	public let distanceMi: Double

    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        city = try values.contains(.city)
            ? values.decodeIfPresent(String.self, forKey: .city)
            : decoder.legacyRelation(String.self, .id)
        name = try values.decode(String.self, forKey: .name)
        nameLocal = try values.decodeIfPresent(String.self, forKey: .nameLocal)
        type = try values.decodeIfPresent(String.self, forKey: .type)
        state = try values.decodeIfPresent(String.self, forKey: .state)
        stateName = try values.decodeIfPresent(String.self, forKey: .stateName)
        country = try values.decode(String.self, forKey: .country)
        countryName = try values.decodeIfPresent(String.self, forKey: .countryName)
        latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
        distance = try values.decode(Double.self, forKey: .distance)
        distanceMi = try values.decode(Double.self, forKey: .distanceMi)
    }
}


public struct WeatherCurrentDetails: Codable, Sendable {
	public let dewpoint: Double?
	public let dewpointF: Double?
	public let windGust: Double?
	public let windGustMph: Double?
	public let pressure: Double?
	public let pressureInhg: Double?
	public let visibility: Double?
	public let visibilityMi: Double?
}


public struct EmojiDeep: Codable, Sendable {
	public let artwork: [String: EmojiArtwork]?
	public let subcategory: String?
	public let base: String?
	public let variants: [EmojiVariant]?
	public let codepoints: [String]?
	public let hex: String?
	public let status: String?
	public let version: String?
	public let keywords: [String]?
	public let skins: [EmojiSkin]?
}


public struct NAICSDeep: Codable, Sendable {
	public let description: String?
	public let children: [NAICSChild]?
	public let exclusions: [NAICSExclusion]?
}


public struct NAICSSearchItem: Codable, Sendable {
	public let naics: String
	public let name: String
	public let level: Int
	public let parent: String?
	public let parentName: String?

	public let match: NAICSMatch?
	public let description: String?
	public let children: [NAICSChild]?
	public let exclusions: [NAICSExclusion]?
}

/// Property-tax estimate for an area, not a specific property.
public struct PropertyTax: Codable, Sendable {
	/// Median annual tax payable, in currency units adjusted to the final year of period. Not a tax rate or an individual property bill.
	public let annualMedian: Double
	/// ISO 4217 currency code, currently USD.
	public let currency: String
	/// Reporting period, YYYY-YYYY. Monetary amounts use the final year of this period.
	public let period: String
}

public struct TimeZoneEntry: Codable, Sendable {
	public let timezone: String
	public let countries: [String]
	public let area: String?
	public let abbreviation: String?
	public let offset: String
	public let offsetSeconds: Int
	public let dst: Bool
	public let observesDst: Bool
}
public struct TimeTransitionState: Codable, Sendable {
	public let datetime: String?
	public let offset: String?
	public let offsetSeconds: Int?
	public let abbreviation: String?
	public let dst: Bool?

	public init(from decoder: any Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		let (clock, key) = try timeTimestampKeys(decoder)
		datetime = try clock.decodeIfPresent(String.self, forKey: key)
		offset = try values.decodeIfPresent(String.self, forKey: .offset)
		offsetSeconds = try values.decodeIfPresent(Int.self, forKey: .offsetSeconds)
		abbreviation = try values.decodeIfPresent(String.self, forKey: .abbreviation)
		dst = try values.decodeIfPresent(Bool.self, forKey: .dst)
	}
	public var at: String? { datetime }
}
public struct TimeTransition: Codable, Sendable {
	public let datetime: String?
	public let before: TimeTransitionState?
	public let after: TimeTransitionState?
	public let changeSeconds: Int?

	public init(from decoder: any Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		let (clock, key) = try timeTimestampKeys(decoder)
		datetime = try clock.decodeIfPresent(String.self, forKey: key)
		before = try values.decodeIfPresent(TimeTransitionState.self, forKey: .before)
		after = try values.decodeIfPresent(TimeTransitionState.self, forKey: .after)
		changeSeconds = try values.decodeIfPresent(Int.self, forKey: .changeSeconds)
	}
	public var at: String? { datetime }
}
public struct TimeSeason: Codable, Sendable {
	public let start: TimeTransition?
	public let end: TimeTransition?
}

public struct TimeLocationInput: Codable, Sendable {
	public let type: String
	public let value: String
}
public struct TimeLocationCandidate: Codable, Sendable {
	public let city: String?
	public let name: String?
	public let country: String?
	public let state: String?
	public let timezone: String?
	public let latitude: Double?
	public let longitude: Double?

    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        city = try values.contains(.city)
            ? values.decodeIfPresent(String.self, forKey: .city)
            : decoder.legacyRelation(String.self, .id)
        name = try values.decodeIfPresent(String.self, forKey: .name)
        country = try values.decodeIfPresent(String.self, forKey: .country)
        state = try values.decodeIfPresent(String.self, forKey: .state)
        timezone = try values.decodeIfPresent(String.self, forKey: .timezone)
        latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
    }
}
public struct TimeLocation: Codable, Sendable {
	public let city: String?
	public let input: TimeLocationInput?
	public let status: String?
	public let candidates: [TimeLocationCandidate]
	public let truncated: Bool
	public let source: String
	public let name: String?
	public let country: String?
	public let state: String?
	public let latitude: Double?
	public let longitude: Double?

	private enum CodingKeys: String, CodingKey { case city, input, status, candidates, truncated, source, name, country, state, latitude, longitude }
	public init(from decoder: any Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
        city = try values.contains(.city)
            ? values.decodeIfPresent(String.self, forKey: .city)
            : decoder.legacyRelation(String.self, .id)
		input = try values.decodeIfPresent(TimeLocationInput.self, forKey: .input)
		status = try values.decodeIfPresent(String.self, forKey: .status)
		candidates = try values.decodeIfPresent([TimeLocationCandidate].self, forKey: .candidates) ?? []
		truncated = try values.decodeIfPresent(Bool.self, forKey: .truncated) ?? false
		source = values.contains(.source) ? try values.decode(String.self, forKey: .source) : ""
		name = try values.decodeIfPresent(String.self, forKey: .name)
		country = try values.decodeIfPresent(String.self, forKey: .country)
		state = try values.decodeIfPresent(String.self, forKey: .state)
		latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)
		longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
	}
	public func encode(to encoder: any Encoder) throws {
		var values = encoder.container(keyedBy: CodingKeys.self)
        try values.encodeIfPresent(city, forKey: .city)
		try values.encodeIfPresent(input, forKey: .input)
		try values.encodeIfPresent(status, forKey: .status)
		if status != nil {
			try values.encode(candidates, forKey: .candidates)
			try values.encode(truncated, forKey: .truncated)
		}
		if !source.isEmpty { try values.encode(source, forKey: .source) }
		try values.encodeIfPresent(name, forKey: .name)
		try values.encodeIfPresent(country, forKey: .country)
		try values.encodeIfPresent(state, forKey: .state)
		try values.encodeIfPresent(latitude, forKey: .latitude)
		try values.encodeIfPresent(longitude, forKey: .longitude)
	}
}

// Industry names for the existing US NAICS response contract.
public typealias Industry = NAICS
public typealias IndustryChild = NAICSChild
public typealias IndustryCorrection = NAICSCorrection
public typealias IndustryDeep = NAICSDeep
public typealias IndustryExclusion = NAICSExclusion
public typealias IndustryMatch = NAICSMatch
public typealias IndustrySearch = NAICSSearch
























public struct EmojiSearchOptions: Sendable {
	public var limit: Int?
	public var deep: Bool
	public var lang: String?
	public var category: String?
	public var subcategory: String?
	public var version: String?
	public var maxVersion: String?
	public var includeSkinTones: Bool?
	public var offset: Int?
	public init(limit: Int? = nil, deep: Bool = false, lang: String? = nil, category: String? = nil, subcategory: String? = nil, version: String? = nil, maxVersion: String? = nil, includeSkinTones: Bool? = nil, offset: Int? = nil) {
		self.limit = limit; self.deep = deep; self.lang = lang; self.category = category; self.subcategory = subcategory; self.version = version; self.maxVersion = maxVersion; self.includeSkinTones = includeSkinTones; self.offset = offset
	}
}
public typealias EmojiBrowseOptions = EmojiSearchOptions
public struct EmojiBrowse: Codable, Sendable {
	public let emojis: [Emoji]
	public let total: Int
	public let nextOffset: Int?
	public let next: String?
}
public struct EmojiVariant: Codable, Sendable {
	public let emoji: String
	public let tones: [String]
	public let unicode: String?
	public let hex: String?
}
public struct EmojiCategory: Codable, Sendable { public let category: String; public let subcategories: [String] }
public struct EmojiCategories: Codable, Sendable { public let categories: [EmojiCategory] }
/// UTF-16 code-unit positions. End is exclusive.
public struct EmojiPosition: Codable, Sendable { public let start: Int; public let end: Int }
public struct EmojiParseItem: Codable, Sendable {
	public let emoji: String
	public let name: String?
	public let shortcodes: [String]
	public let category: String?

	public let positions: [EmojiPosition]
	public let artwork: [String: EmojiArtwork]?
	public let subcategory: String?
	public let base: String?
	public let variants: [EmojiVariant]?
	public let codepoints: [String]?
	public let hex: String?
	public let status: String?
	public let version: String?
	public let keywords: [String]?
	public let skins: [EmojiSkin]?
}
public struct EmojiParse: Codable, Sendable { public let emojis: [EmojiParseItem] }

public struct EmojiArtwork: Codable, Sendable {
	public let license: String?
	public let licenseUrl: String?
	public let attribution: String?
	public let svg: String?
	public let png: [String: String]?
}

public struct EmojiCompleteness: Codable, Sendable {
 public let complete: Bool?
}

public struct EmojiSource: Codable, Sendable {
	public let id: String
	public let version: String?
	public let sourceUrl: String
	public let license: String
	public let licenseUrl: String
}

public struct EmojiNotice: Codable, Sendable {
	public let id: String
	public let license: String
	public let notice: String
}

public struct EmojiArtworkCoverage: Codable, Sendable {
	public let svg: Int
	public let png: Int
}

public struct EmojiFlagLicense: Codable, Sendable {
	public let license: String?
	public let licenseUrl: String?
	public let description: String?
}

public struct EmojiArtworkSource: Codable, Sendable {
	public let style: String
	public let version: String?
	public let unicodeVersion: String?
	public let sourceUrl: String
	public let license: String
	public let licenseUrl: String
	public let attribution: String
	public let loadedCoverage: EmojiArtworkCoverage?
	public let flagLicense: EmojiFlagLicense?
	public let notices: [String]
}

public struct EmojiMetadata: Codable, Sendable {
	public let edition: String
	public let maxVersion: String?
	public let sourceVersion: String
	public let total: Int
	public let completeness: EmojiCompleteness
	public let sources: [EmojiSource]
	public let artworkSources: [EmojiArtworkSource]
	public let notices: [EmojiNotice]

	private enum CodingKeys: String, CodingKey { case edition, maxVersion, sourceVersion, total, completeness, sources, artworkSources, notices }
	public init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		edition = try values.decode(String.self, forKey: .edition)
		maxVersion = try values.decodeIfPresent(String.self, forKey: .maxVersion)
		sourceVersion = values.contains(.sourceVersion) ? try values.decode(String.self, forKey: .sourceVersion) : ""
		total = try values.decode(Int.self, forKey: .total)
		completeness = try values.decode(EmojiCompleteness.self, forKey: .completeness)
		sources = try values.decode([EmojiSource].self, forKey: .sources)
		artworkSources = try values.decode([EmojiArtworkSource].self, forKey: .artworkSources)
		notices = try values.decode([EmojiNotice].self, forKey: .notices)
	}
	public func encode(to encoder: Encoder) throws {
		var values = encoder.container(keyedBy: CodingKeys.self)
		try values.encode(edition, forKey: .edition)
		try values.encodeIfPresent(maxVersion, forKey: .maxVersion)
		if !sourceVersion.isEmpty { try values.encode(sourceVersion, forKey: .sourceVersion) }
		try values.encode(total, forKey: .total)
		try values.encode(completeness, forKey: .completeness)
		try values.encode(sources, forKey: .sources)
		try values.encode(artworkSources, forKey: .artworkSources)
		try values.encode(notices, forKey: .notices)
	}
}

public struct EmojiCatalog: Codable, Sendable {
 public let localization: EmojiCatalogLocalization?
	public let scope: EmojiCatalogScope?
	public let search: EmojiCatalogSearchFacts?
	public let metadata: EmojiMetadata
	public let total: Int
	public let emojis: [Emoji]
	public let forms: [String: String]
	public let shortcodes: [String: [String: [String]]]
	public let legacy: [String: String]
}

public struct EmojiCatalogOptions: Sendable {


	public var lang: String?
	public var category: String?
	public var subcategory: String?
	public var version: String?
	public var maxVersion: String?
	public var includeSkinTones: Bool?
	public init(lang: String? = nil, category: String? = nil, subcategory: String? = nil, version: String? = nil, maxVersion: String? = nil, includeSkinTones: Bool? = nil) {
		self.lang = lang; self.category = category; self.subcategory = subcategory; self.version = version; self.maxVersion = maxVersion; self.includeSkinTones = includeSkinTones
	}
}

public struct EmojiCatalogScope: Codable, Sendable {
	public let filters: [String:String]
	public let completeInventory: Bool
}

public struct EmojiNativeSearchFacts: Codable, Sendable {
 public let order: Int?
	public let name: String?
	public let keywords: [String]
}

public struct EmojiCatalogSearchFacts: Codable, Sendable {
 public let localizedKeywords: [String]?
	public let native: [String:EmojiNativeSearchFacts]
}

public struct EmojiUnresolved: Codable, Sendable {
	public let emoji: String?
	public let shortcode: String?
	public let start: Int
	public let end: Int
	public let reason: String
}

public struct EmojiConversion: Codable, Sendable {
	public let text: String
	public let unresolved: [EmojiUnresolved]
}

public struct EmojiCatalogLocalization: Codable, Sendable {
 public let requestedLocale: String?
 public let resolvedLocale: String?
 public let translatedNames: Int
 public let translatedKeywords: Int
 public let fallbackNames: Int
 public let fallbackKeywords: Int
}

public struct EmojiShortcodeSourceMetadata: Codable, Sendable {
 public let records: Int
 public let missingRecords: Int
 public let ambiguousAliases: Int
}


public struct CityOptions: Sendable {
	public let romanized: Bool
	public let country: String?
	public let state: String?
	public let type: String?
	public let level: String?
	@available(*, deprecated, renamed: "level")
	public var grain: String? { level }
	public let aliases: Bool
	public let hierarchy: Bool
	public let ambiguity: String?
	public let deep: Bool
	public let lang: String?
	public init(country: String? = nil, state: String? = nil, type: String? = nil, grain: String? = nil, aliases: Bool = false, hierarchy: Bool = false, ambiguity: String? = nil, deep: Bool = false, lang: String? = nil, romanized: Bool) {
		self.country = country; self.state = state; self.type = type; self.level = grain
		self.aliases = aliases; self.hierarchy = hierarchy; self.ambiguity = ambiguity
		self.deep = deep; self.lang = lang; self.romanized = romanized
	}
	public init(country: String? = nil, state: String? = nil, type: String? = nil, grain: String? = nil, aliases: Bool = false, hierarchy: Bool = false, ambiguity: String? = nil, deep: Bool = false, lang: String? = nil) {
		self.init(country: country, state: state, type: type, grain: grain, aliases: aliases, hierarchy: hierarchy, ambiguity: ambiguity, deep: deep, lang: lang, romanized: false)
	}
	public init(country: String? = nil, state: String? = nil, type: String? = nil, level: String, aliases: Bool = false, hierarchy: Bool = false, ambiguity: String? = nil, deep: Bool = false, lang: String? = nil, romanized: Bool = false) {
		self.init(country: country, state: state, type: type, grain: level, aliases: aliases, hierarchy: hierarchy, ambiguity: ambiguity, deep: deep, lang: lang, romanized: romanized)
	}
}

public struct CityCollectionOptions: Sendable {
	public let country: String?
	public let state: String?
	public let type: String?
	public let level: String?
	@available(*, deprecated, renamed: "level")
	public var grain: String? { level }
	public let aliases: Bool
	public let hierarchy: Bool
	public let ambiguity: String?
	public let minPopulation: Int64?
	public let maxPopulation: Int64?

	/// west,south,east,north; west greater than east crosses the date line.
	public let bbox: String?
	public let sort: String?

	public let page: Bool
	public let cursor: String?
	public let deep: Bool
	public let lang: String?
	public let countries: [String]?
	public let excludeCountries: [String]?
	public let timezones: [String]?
	public let minElevation: Double?
	public let maxElevation: Double?
	public let romanized: Bool
	public let match: String?
	public let maxDistance: Int?

	public init(country: String? = nil, state: String? = nil, type: String? = nil, grain: String? = nil, aliases: Bool = false, hierarchy: Bool = false, ambiguity: String? = nil, minPopulation: Int64? = nil, maxPopulation: Int64? = nil, bbox: String? = nil, sort: String? = nil, page: Bool = false, cursor: String? = nil, deep: Bool = false, lang: String? = nil, countries: [String]? = nil, excludeCountries: [String]? = nil, timezones: [String]? = nil, minElevation: Double? = nil, maxElevation: Double? = nil, match: String? = nil, maxDistance: Int? = nil, romanized: Bool = false) {
		self.country = country; self.state = state; self.type = type; self.level = grain
		self.aliases = aliases; self.hierarchy = hierarchy; self.ambiguity = ambiguity
		self.minPopulation = minPopulation; self.maxPopulation = maxPopulation; self.bbox = bbox; self.sort = sort; self.page = page; self.cursor = cursor
		self.deep = deep; self.lang = lang
		self.countries = countries; self.excludeCountries = excludeCountries; self.timezones = timezones
		self.minElevation = minElevation; self.maxElevation = maxElevation; self.match = match; self.maxDistance = maxDistance; self.romanized = romanized
	}
	public init(country: String? = nil, state: String? = nil, type: String? = nil, level: String, aliases: Bool = false, hierarchy: Bool = false, ambiguity: String? = nil, minPopulation: Int64? = nil, maxPopulation: Int64? = nil, bbox: String? = nil, sort: String? = nil, page: Bool = false, cursor: String? = nil, deep: Bool = false, lang: String? = nil, countries: [String]? = nil, excludeCountries: [String]? = nil, timezones: [String]? = nil, minElevation: Double? = nil, maxElevation: Double? = nil, match: String? = nil, maxDistance: Int? = nil, romanized: Bool = false) {
		self.init(country: country, state: state, type: type, grain: level, aliases: aliases, hierarchy: hierarchy, ambiguity: ambiguity, minPopulation: minPopulation, maxPopulation: maxPopulation, bbox: bbox, sort: sort, page: page, cursor: cursor, deep: deep, lang: lang, countries: countries, excludeCountries: excludeCountries, timezones: timezones, minElevation: minElevation, maxElevation: maxElevation, match: match, maxDistance: maxDistance, romanized: romanized)
	}
}

public struct CityParent: Codable, Sendable {
	public let level: String?
	public let city: String?
	public let name: String?
	public let nameLocal: String?
	public let country: String
	public let state: String?
	public let type: String?
	public let grain: String?

    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        level = try values.decodeIfPresent(String.self, forKey: .level)
        city = try values.contains(.city)
            ? values.decodeIfPresent(String.self, forKey: .city)
            : decoder.legacyRelation(String.self, .id)
        name = try values.decodeIfPresent(String.self, forKey: .name)
        nameLocal = try values.decodeIfPresent(String.self, forKey: .nameLocal)
        country = try values.decode(String.self, forKey: .country)
        state = try values.decodeIfPresent(String.self, forKey: .state)
        type = try values.decodeIfPresent(String.self, forKey: .type)
        grain = try values.decodeIfPresent(String.self, forKey: .grain)
    }
}

public struct CityList: Codable, Sendable {

    public let cities: [City]


    public let nextCursor: String?
    public let q: String?
    public let country: String?
    public let state: String?
    public let type: String?
    public let grain: String?
	public let next: String?
	public let level: String?
}

public struct CityNearbyCoordinates: Codable, Sendable {

    public let nearby: [CityNearest]


    public let nextCursor: String?
    public let latitude: Double
    public let longitude: Double
    public let radius: Double
    public let unit: String
	public let next: String?
}


public struct Currency: Codable, Sendable {
	public let currency: String?
	public let isoNumeric: Int?
	public let name: String?
	public let namePlural: String?
	public let symbol: String?
	public let symbolNative: String?
	public let digits: Int?
	public let countries: [String]?
	
}

public struct CurrencyRate: Codable, Sendable {
	public let base: String
	public let quote: String
	public let rate: Double
	public let date: String?
	public let amount: Double?
	public let converted: Double?
	public let source: String?
}

public struct CurrencyDeep: Codable, Sendable {}



/// Legacy type spelling; use StateCountyItem.
public typealias StateDistrictItem = StateCountyItem

/// Legacy type spelling; use StateCounties.
public typealias StateDistricts = StateCounties

/// Legacy type spelling; use County.
public typealias District = County

/// Legacy type spelling; use CountyDeep.
public typealias DistrictDeep = CountyDeep

/// Legacy type spelling; use StateCountyDeep.
public typealias StateDistrictDeep = StateCountyDeep

public struct CityReference: Codable, Sendable {
    public let city: String
}
public struct CompanyReference: Codable, Sendable {
    public let company: String
    public init(from decoder: Decoder) throws {
        if let text = try? decoder.singleValueContainer().decode(String.self) { company = text }
        else { company = try decoder.container(keyedBy: CodingKeys.self).decode(String.self, forKey: .company) }
    }
}
public struct CountySeat: Codable, Sendable {
    public let city: String?
    public let name: String
    public init(from decoder: Decoder) throws {
        if let text = try? decoder.singleValueContainer().decode(String.self) { name = text; city = nil }
        else {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            city = try values.decodeIfPresent(String.self, forKey: .city)
            name = try values.decode(String.self, forKey: .name)
        }
    }
}

// Historical keys stay out of public properties and encoded results.
enum LegacyRelationKey: String, CodingKey { case id, city, cityId, parentId }

extension Decoder {
    func legacyRelation<T: Decodable>(_ type: T.Type, _ key: LegacyRelationKey) throws -> T? {
        try container(keyedBy: LegacyRelationKey.self).decodeIfPresent(type, forKey: key)
    }
}
