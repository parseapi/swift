import Foundation
import Testing
@testable import ParseAPI

@Test func phoneFoundation() throws {
 let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Fixtures/phone-foundation.json")
 let data = try #require(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
 let decoder = JSONDecoder(); decoder.keyDecodingStrategy = .convertFromSnakeCase
 let carrier = try decoder.decode(Carrier.self, from: JSONSerialization.data(withJSONObject: data["carrier"]!))
 let caller = try decoder.decode(Caller.self, from: JSONSerialization.data(withJSONObject: data["caller"]!))
 let hlr = try decoder.decode(HLR.self, from: JSONSerialization.data(withJSONObject: data["hlr"]!))
 for value in [carrier.national, caller.national, hlr.national] { #expect(value == "(415) 375-5556") }
 for value in [carrier.timezone, caller.timezone, hlr.timezone] { #expect(value == "America/Los_Angeles") }
 #expect(caller.stateName == "California" && hlr.stateName == "California")
 #expect(carrier.type == "mobile" && caller.type == "unknown")
 #expect(hlr.live == false && hlr.network == nil)
 let old = try decoder.decode(Caller.self, from: Data(#"{"valid":false,"caller":null}"#.utf8))
 #expect(old.national == nil && old.type == nil)
}
