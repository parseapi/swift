import Foundation
import Testing
@testable import ParseAPI

private let responseFixtureRoot = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Fixtures/ResponseFixtures").path
private func responseBody(_ profile: String, _ name: String) throws -> Data { try Data(contentsOf: URL(fileURLWithPath: "\(responseFixtureRoot)/\(profile)-\(name).json")) }
private actor ResponseRecorder {
 var requests: [URLRequest] = []
 func add(_ request: URLRequest) { requests.append(request) }
 func all() -> [URLRequest] { requests }
}
@Test func responseDecodingKeepsPublishedConsumers() async throws {
  let decoder = JSONDecoder(); decoder.keyDecodingStrategy = .convertFromSnakeCase
  let profiles = ["standard", "clean"]
  for profile in profiles {
   let zones = try decoder.decode(TimeZones.self, from: responseBody(profile, "timezones"))
   let time = try decoder.decode(Timezone.self, from: responseBody(profile, "time"))
   let metadata = try decoder.decode(EmojiMetadata.self, from: responseBody(profile, "emoji-metadata"))
   let catalog = try decoder.decode(EmojiCatalog.self, from: responseBody(profile, "emoji-catalog"))
   let company = try decoder.decode(CompanyProfile.self, from: responseBody(profile, "company-profile"))
   precondition(zones.timezones?.isEmpty == false && time.unix == 1791907200)
   precondition(time.location?.candidates.first?.country == "US")
   precondition(!metadata.notices.isEmpty && !catalog.emojis.isEmpty)
   precondition(company.employees?.count == 12)
   precondition(company.employees?.approximate == false)
   precondition(company.employees?.method == (profile == "standard" ? "reported" : ""))
   if profile == "standard" {
    precondition(!zones.timezoneDatabaseVersion.isEmpty)
    precondition(!metadata.sourceVersion.isEmpty)
   } else {
    precondition(zones.timezoneDatabaseVersion.isEmpty)
    precondition(metadata.sourceVersion.isEmpty)
    precondition(time.location?.candidates.first?.city == nil && time.location?.candidates.first?.timezone == nil)
    precondition(time.location?.source == "")
   }
   print("\(profile): 8 actual-handler payloads decoded; facts, nulls, false and old getters preserved")
  }
  var malformed = try JSONSerialization.jsonObject(with: responseBody("standard", "timezones")) as! [String: Any]
  malformed["timezone_database_version"] = NSNull()
  do { _ = try decoder.decode(TimeZones.self, from: JSONSerialization.data(withJSONObject: malformed)); preconditionFailure("Explicit null metadata must fail") } catch DecodingError.valueNotFound { }
  let calls = ResponseRecorder(), standard = try responseBody("standard", "timezones")
  let transport: ParseAPITransport = { request in
   await calls.add(request)
   return (standard, HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: [:])!)
  }
  let oldCall = try ParseAPI("fixture", retries: 0, transport: transport)
  _ = try await oldCall.timeZones()
  let explicitTimeout = try ParseAPI("fixture", timeout: 10, retries: 0, transport: transport)
  _ = try await explicitTimeout.timeZones()
  for request in await calls.all() {
   precondition(request.value(forHTTPHeaderField: "Parse-Response") == nil)
   precondition(request.value(forHTTPHeaderField: "X-API-Version") == "2.5.0")
  }
  print("Existing initializer/call signatures compile; default requests omit response preference")
  let cleanCalls = ResponseRecorder(), clean = try responseBody("clean", "timezones")
  let cleanTransport: ParseAPITransport = { request in
   await cleanCalls.add(request)
   return (clean, HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: [:])!)
  }
  _ = try await ParseAPI("fixture", retries: 0, transport: cleanTransport).timeZones()
  let sent = await cleanCalls.all()
  precondition(sent.count == 1 && sent[0].value(forHTTPHeaderField: "Parse-Response") == nil)
  print("Ordinary published initializer decodes the cleaned response without configuration")
 }

@Test func timeDecodesBothWireTimestampNames() throws {
 let decoder = JSONDecoder()
 decoder.keyDecodingStrategy = .convertFromSnakeCase
 for key in ["at", "datetime"] {
  let clockBody = """
  {"\(key)":"clock","to":[{"timezone":"UTC","offset":"+00:00","dst":false,"\(key)":"target"}],
   "next_dst":{"\(key)":"next","dst":true,"offset":"+01:00","abbreviation":"DST"},
   "season":{"start":{"\(key)":"change","before":{"\(key)":"before"},"after":{"\(key)":"after"}}},
   "resolution":{"alternatives":[{"\(key)":"alternative"}]}}
  """
  let clock = try decoder.decode(Timezone.self, from: Data(clockBody.utf8))
  #expect(clock.at == "clock")
  #expect(clock.to?.first?.at == "target")
  #expect(clock.nextDst?.at == "next")
  #expect(clock.season?.start?.at == "change")
  #expect(clock.season?.start?.before?.at == "before")
  #expect(clock.season?.start?.after?.at == "after")
  #expect(clock.resolution?.alternatives?.first?.at == "alternative")
  let catalog = try decoder.decode(TimeZones.self, from: Data("{\"\(key)\":\"instant\",\"zones\":[]}".utf8))
  #expect(catalog.at == "instant")
  #expect(catalog.zones?.isEmpty == true)
 }
}
