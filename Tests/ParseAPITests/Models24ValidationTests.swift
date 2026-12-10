import Foundation
import Testing
import ParseAPI

@Test func responseModels24() throws {
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("Fixtures/models24-cases.json")
    let rows = try #require(JSONSerialization.jsonObject(with: Data(contentsOf: fixture)) as? [[String: Any]])
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let encoder = JSONEncoder()
    encoder.keyEncodingStrategy = .convertToSnakeCase

    for row in rows {
        let name = try #require(row["model"] as? String)
        let mode = try #require(row["mode"] as? String)
        let body = try JSONSerialization.data(withJSONObject: row["body"]!)
        do {
            let model: any Encodable
            switch name {
            case "Industry": model = try decoder.decode(NAICS.self, from: body)
            case "IndustrySearch": model = try decoder.decode(NAICSSearch.self, from: body)
            case "Asn": model = try decoder.decode(ASN.self, from: body)
            case "Ip": model = try decoder.decode(IP.self, from: body)
            case "Continent": model = try decoder.decode(Continent.self, from: body)
            case "ContinentCountries": model = try decoder.decode(ContinentCountries.self, from: body)
            case "Country": model = try decoder.decode(Country.self, from: body)
            case "CountryStates": model = try decoder.decode(CountryStates.self, from: body)
            case "State": model = try decoder.decode(State.self, from: body)
            case "StateCounties": model = try decoder.decode(StateCounties.self, from: body)
            case "County": model = try decoder.decode(County.self, from: body)
            case "City": model = try decoder.decode(City.self, from: body)
            case "CitySearch": model = try decoder.decode(CitySearch.self, from: body)
            case "CityNearest": model = try decoder.decode(CityNearest.self, from: body)
            case "CityList": model = try decoder.decode(CityList.self, from: body)
            case "CityNearbyCoords": model = try decoder.decode(CityNearbyCoordinates.self, from: body)
            case "CityNearby": model = try decoder.decode(CityNearby.self, from: body)
            case "Postal": model = try decoder.decode(Postal.self, from: body)
            case "PostalNearby": model = try decoder.decode(PostalNearby.self, from: body)
            case "PostalDistance": model = try decoder.decode(PostalDistance.self, from: body)
            case "Address": model = try decoder.decode(Address.self, from: body)
            case "AddressSearch": model = try decoder.decode(AddressSearch.self, from: body)
            case "Email": model = try decoder.decode(Email.self, from: body)
            case "Card": model = try decoder.decode(Card.self, from: body)
            case "Phone": model = try decoder.decode(Phone.self, from: body)
            case "Carrier": model = try decoder.decode(Carrier.self, from: body)
            case "Caller": model = try decoder.decode(Caller.self, from: body)
            case "Hlr": model = try decoder.decode(HLR.self, from: body)
            case "CompanySearch": model = try decoder.decode(CompanySearch.self, from: body)
            case "CompanyProfile": model = try decoder.decode(CompanyProfile.self, from: body)
            case "Domain":
                let domain = try decoder.decode(Domain.self, from: body)
                let alternate = try decoder.decode(DomainResult.self, from: body)
                #expect(alternate.registered == domain.registered)
                model = domain
            case "Dns": model = try decoder.decode(DNS.self, from: body)
            case "Mx": model = try decoder.decode(MX.self, from: body)
            case "Useragent": model = try decoder.decode(Useragent.self, from: body)
            case "Currency": model = try decoder.decode(Currency.self, from: body)
            case "CurrencyRate": model = try decoder.decode(CurrencyRate.self, from: body)
            case "Language": model = try decoder.decode(Language.self, from: body)
            case "TimeZones": model = try decoder.decode(TimeZones.self, from: body)
            case "Time": model = try decoder.decode(Timezone.self, from: body)
            case "Timezone": model = try decoder.decode(Timezone.self, from: body)
            case "DateInfo": model = try decoder.decode(DateInfo.self, from: body)
            case "Elevation": model = try decoder.decode(Elevation.self, from: body)
            case "Point": model = try decoder.decode(Point.self, from: body)
            case "Weather": model = try decoder.decode(Weather.self, from: body)
            case "Emoji": model = try decoder.decode(Emoji.self, from: body)
            case "EmojiSearch": model = try decoder.decode(EmojiSearch.self, from: body)
            case "EmojiBrowse": model = try decoder.decode(EmojiBrowse.self, from: body)
            case "EmojiCategories": model = try decoder.decode(EmojiCategories.self, from: body)
            case "EmojiCatalog": model = try decoder.decode(EmojiCatalog.self, from: body)
            case "EmojiConversion": model = try decoder.decode(EmojiConversion.self, from: body)
            case "EmojiParse": model = try decoder.decode(EmojiParse.self, from: body)
            case "HolidayYear": model = try decoder.decode(HolidayYear.self, from: body)
            case "HolidayDate": model = try decoder.decode(HolidayDate.self, from: body)
            case "CityRelations": model = try decoder.decode(CityRelations.self, from: body)
            case "CityDistance": model = try decoder.decode(CityDistance.self, from: body)
            case "Name": model = try decoder.decode(Name.self, from: body)
            case "Stack": model = try decoder.decode(Stack.self, from: body)
            case "Company": model = try decoder.decode(Company.self, from: body)
            default: Issue.record("Unknown response model \(name)"); continue
            }
            let checks = try #require(row["checks"] as? [String: NSObject])
            if checks.isEmpty { continue }
            let fields = try #require(JSONSerialization.jsonObject(with: encoder.encode(model)) as? [String: NSObject])
            for (key, expected) in checks {
                #expect((fields[key] ?? NSNull()).isEqual(expected), Comment(rawValue: "\(name)/\(mode)/\(key)"))
            }
        } catch {
            Issue.record("\(name)/\(mode): \(error)")
        }
    }
}
