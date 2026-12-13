import Foundation
import Testing
@testable import ParseAPI

@Suite struct CityFoundationTests {
	@Test func labeledCoordinatesSendLatitudeAndLongitudeInOrder() async throws {
		let stub = StubTransport(status: 404, body: #"{"code":"not_found"}"#)
		let client = try makeClient(stub)
		let calls: [(String, () async throws -> Void)] = [
			("/city", { _ = try await client.cityNearest(latitude: 12, longitude: -34) }),
			("/city", { _ = try await client.cityNearbyCoordinates(latitude: 12, longitude: -34) }),
			("/time", { _ = try await client.timeAt(latitude: 12, longitude: -34) }),
			("/timezone", { _ = try await client.timezoneAt(latitude: 12, longitude: -34) }),
			("/point", { _ = try await client.point(latitude: 12, longitude: -34) }),
			("/elevation", { _ = try await client.elevation(latitude: 12, longitude: -34) }),
			("/weather", { _ = try await client.weather(latitude: 12, longitude: -34) })
		]
		for (path, call) in calls {
			do { try await call(); Issue.record("Expected fixture error") }
			catch let e as ParseAPIError { #expect(e.code == "not_found") }
			let url = try #require(stub.requests.last?.url)
			let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
			#expect(url.path == path)
			#expect(items?.first { $0.name == "lat" }?.value == "12")
			#expect(items?.first { $0.name == "lon" }?.value == "-34")
		}
	}

	@Test func otherLookupChoicesFollowTheirErrorCode() async throws {
		let cases: [(String, KeyPath<LookupMatch, String?>, String)] = [
			(##"{"code":"ambiguous_company","matches":[{"id":"co_4qjm36kuqrnn","name":"TEEKAY CORP LTD"}]}"##, \.company, "co_4qjm36kuqrnn"),
			(##"{"code":"ambiguous_state","matches":[{"country":"AR","state":"F","name":"La Rioja","type":null}]}"##, \.state, "F"),
			(##"{"code":"ambiguous_county","matches":[{"country":"US","state":null,"county":"01129","name":"Washington County"}]}"##, \.county, "01129"),
			(##"{"code":"ambiguous_emoji","matches":[{"emoji":"#️⃣","name":"Keycap: #"}]}"##, \.emoji, "#️⃣"),
		]
		for (body, field, value) in cases {
			let client = try makeClient(StubTransport(status: 409, body: body))
			do { _ = try await client.city("fixture"); Issue.record("Expected conflict") }
			catch let e as ParseAPIError { #expect(e.matches?.first?[keyPath: field] == value) }
		}
		let client = try makeClient(StubTransport(status: 409, body: #"{"code":"ambiguous_postal","countries":["US",null,"gb","GB","XYZ"]}"#))
		do { _ = try await client.city("fixture"); Issue.record("Expected conflict") }
		catch let e as ParseAPIError { #expect(e.countries == ["US", "GB"]) }
	}

	@Test func selectedCityNeighborsUseTheExactID() async throws {
		let stub = StubTransport([
			(409, #"{"code":"ambiguous_city","matches":[{"id":"city_ybw9xzwp7qrq","state":"OR"}]}"#, [:]),
			(200, #"{"city":"Portland","country":"US","radius":5,"unit":"km","nearby":[],"next":"/city/page"}"#, [:])
		])
		let client = try makeClient(stub)
		do {
			_ = try await client.city("Portland")
			Issue.record("Expected ambiguity")
		} catch let error as ParseAPIError {
			let id = try #require(error.matches?.first?.city)
			let page = try await client.cityNearby(id: id, limit: 1)
			#expect(page.next == "/city/page")
		}
		#expect(stub.requests.map { $0.value(forHTTPHeaderField: "X-API-Version") } == ["2.5.0", "2.5.0"])
		#expect(stub.requests.last?.url?.path == "/city/id/city_ybw9xzwp7qrq/nearby")
		#expect(stub.requests.last?.url?.query == "limit=1")
	}


	private let core = #"{"id":"city_222222222222","name":"Fixture","country":"JP","distance":0,"distance_mi":0}"#
	private let rich = #"{"id":"city_222222222222","name":"Fixture","country":"JP","distance":0,"distance_mi":0,"grain":"subdivision","parent":{"id":"city_333333333333","name":null,"name_local":"市","country":"JP","state":"14","type":"city","grain":"municipality","future":true},"future":true,"population":0,"population_observed_on":"2025-12-31","population_basis":"registered_population"}"#

	@Test func optionalParentAndPopulationDecodeWithoutChangingOldBodies() throws {
		let decoder = JSONDecoder(); decoder.keyDecodingStrategy = .convertFromSnakeCase
		let old = try decoder.decode(City.self, from: Data(core.utf8))
 #expect(old.grain == nil && old.parent == nil)
		let city = try decoder.decode(City.self, from: Data(rich.utf8))
 #expect(city.grain == "subdivision" && city.parent?.city == "city_333333333333")
 #expect(city.parent?.name == nil && city.parent?.nameLocal == "市")
 #expect(city.population == 0 && city.populationObservedOn == "2025-12-31")
 #expect(city.populationBasis == "registered_population")
		let nearest = try decoder.decode(CityNearest.self, from: Data(rich.utf8))
 #expect(nearest.parent?.grain == "municipality" && nearest.distance == 0)
		let explicitNull = rich.replacingOccurrences(of: #""grain":"subdivision""#, with: #""grain":null"#)
 #expect(try decoder.decode(City.self, from: Data(explicitNull.utf8)).grain == nil)
	}

	@Test func optionsForwardToEachRouteAndExistingFunctionReferenceKeepsItsSignature() async throws {
		let options = CityOptions(country:"JP",state:"14",type:"ward",level:"subdivision",aliases:true,hierarchy:true,ambiguity:"error",deep:true,lang:"ja")
		let calls: [(String, (ParseAPI) async throws -> Void, [String:String])] = [
			("/city/Fixture", { _ = try await $0.city("Fixture", options:options) }, ["country":"JP","state":"14","type":"ward","level":"subdivision","aliases":"true","ambiguity":"error","lang":"ja"]),
			("/city/id/city_222222222222", { _ = try await $0.city(id: "city_222222222222", options: options) }, ["lang":"ja"]),
			("/city", { _ = try await $0.citySearch("Fi",limit:5,options:options) }, ["q":"Fi","limit":"5","country":"JP","state":"14","type":"ward","level":"subdivision","aliases":"true","lang":"ja"]),
			("/city", { _ = try await $0.cityNearest(0,0,options:options) }, ["lat":"0","lon":"0","country":"JP","state":"14","type":"ward","level":"subdivision","lang":"ja"]),
			("/city/Fixture/nearby", { _ = try await $0.cityNearby("Fixture",radius:10,unit:"km",limit:5,options:options) }, ["radius":"10","unit":"km","limit":"5","country":"JP","state":"14","type":"ward","level":"subdivision","aliases":"true","ambiguity":"error","lang":"ja"]),
		]
		for (path, call, expected) in calls {
			let body = path.contains("nearby") ? #"{"city":"Fixture","country":"JP","radius":10,"unit":"km","nearby":[]}"#
				: expected["q"] != nil ? #"{"q":"Fi","cities":[],"grain":"subdivision","type":"ward","aliases":true}"# : rich
			let stub = StubTransport(body:body)
			try await call(makeClient(stub))
			let parts = URLComponents(url:stub.requests[0].url!,resolvingAgainstBaseURL:false)!
 #expect(parts.path == path)
 #expect(Dictionary(uniqueKeysWithValues:parts.queryItems!.map{($0.name,$0.value!)}) == expected)
		}
		let stub = StubTransport(body:core), client = try makeClient(stub)
		let existing: (String,String?,String?,Bool) async throws -> City = client.city
		_ = try await existing("Fixture",nil,nil,false)
		_ = try await client.city("Fixture",options:CityOptions())
 #expect(stub.requests.allSatisfy{$0.url?.query == nil})
	}
}
