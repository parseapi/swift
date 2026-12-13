import Foundation
import Testing
@testable import ParseAPI

@Test func relations25() throws {
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let profile = try decoder.decode(CompanyProfile.self, from: Data(#"{"company":"co_23456789abc4","name":"Example Subsidiary","country":"US","website":null,"listings":[],"address":null,"parent":{"company":"co_23456789abc5"}}"#.utf8))
    #expect(profile.parent?.company == "co_23456789abc5")
    let point = try decoder.decode(Point.self, from: Data(#"{"latitude":39.77,"longitude":-104.9,"county":"08031","county_name":"Denver","state":"CO","state_name":"Colorado","country":"US","country_name":"United States","timezone":"America/Denver","elevation":1610,"elevation_ft":5282,"nearest":{"name":"Denver","name_local":null,"type":"city","state":"CO","state_name":"Colorado","country":"US","country_name":"United States","latitude":39.76185,"longitude":-104.881105,"distance":1.85,"distance_mi":1.15,"city":"city_ccvrzq54e65m"},"electoral":{"code":"0801","name":"Congressional District 1","congress":119}}"#.utf8))
    #expect(point.nearest?.city == "city_ccvrzq54e65m")
    let location = try decoder.decode(TimeLocation.self, from: Data(#"{"city":"city_ccvrzq54e65m","status":"resolved","name":"Denver","state":"CO","country":"US","latitude":39.76185,"longitude":-104.881105}"#.utf8))
    #expect(location.city == "city_ccvrzq54e65m")
    let carrier = try decoder.decode(Carrier.self, from: Data(#"{"phone":"+14153755556","valid":true,"country":"US","national":null,"international":null,"type":"mobile","carrier":"T-Mobile US","burner":false,"city":"city_4zmfcrw4prz6","state":"CA","state_name":"California","city_name":"San Francisco"}"#.utf8))
    #expect(carrier.cityName == "San Francisco")

    let legacy = try decoder.decode(CompanyProfile.self, from: Data(#"{"id":"co_23456789abc4","name":"Legacy","listings":[],"parent":"co_23456789abc5"}"#.utf8))
    #expect(legacy.company == "co_23456789abc4")
    #expect(legacy.parent?.company == "co_23456789abc5")
    let page = try decoder.decode(CityRelations.self, from: Data(#"{"city_id":"city_ccvrzq54e65m","parent_id":"city_4zmfcrw4prz6","relationship":"siblings","coverage":"partial","cities":[]}"#.utf8))
    #expect(page.city == "city_ccvrzq54e65m")
    #expect(page.parent?.city == "city_4zmfcrw4prz6")
}


@Test func taskAndBusinessDate() async throws {
    let stub = StubTransport(status: 200, body: #"{"task_id":"task_1"}"#)
    let client = try makeClient(stub)
    let result = try await client.taskLookup("task_1", input: ["input": .string("test")], requestId: "request-123")
    #expect(result["task_id"] == .string("task_1"))
    #expect(stub.requests.last?.httpMethod == "POST")
    #expect(stub.requests.last?.value(forHTTPHeaderField: "Idempotency-Key") == "request-123")
    _ = try await client.holidayBusinessDate("US", startDate: "2026-01-15", businessDays: -2, weekend: "0,6")
    #expect(stub.requests.last?.url?.query?.contains("business_days=-2") == true)
}
