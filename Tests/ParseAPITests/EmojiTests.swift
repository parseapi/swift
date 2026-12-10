import Foundation
import Testing
@testable import ParseAPI

@Suite struct EmojiCatalogTests {
	@Test func optionalVariantEncodings() throws {
		let choices = try JSONDecoder().decode([EmojiVariant].self, from: Data(#"[{"emoji":"🤝🏻","tones":["light"],"unicode":"1F91D 1F3FB","hex":"1F91D-1F3FB"},{"emoji":"🫱🏻‍🫲🏿","tones":["light","dark"]}]"#.utf8))
		#expect(choices[0].unicode == "1F91D 1F3FB")
		#expect(choices[0].hex == "1F91D-1F3FB")
		#expect(choices[1].unicode == nil && choices[1].hex == nil)
	}

	@Test func actualArtwork() async throws {
		let path = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Fixtures/emoji-artwork.json")
		let fixture = try #require(JSONSerialization.jsonObject(with: Data(contentsOf:path)) as? [String:Any])
		let metadataText = String(decoding: try JSONSerialization.data(withJSONObject:["metadata":try #require(fixture["metadata"]),"total":0,"emojis":[],"forms":[:],"shortcodes":[:],"legacy":[:]]), as:UTF8.self)
		let emojiText = String(decoding: try JSONSerialization.data(withJSONObject:#require(fixture["emoji"])), as:UTF8.self)
		let metadata = try await makeClient(StubTransport(body:metadataText)).emojiCatalog().metadata
		let artwork = try #require(try await makeClient(StubTransport(body:emojiText)).emoji("🔥",deep:true).artwork)
 #expect(metadata.artworkSources.count == 3 && artwork.count == 3)
 #expect(metadata.artworkSources[0].notices.isEmpty == false)
 #expect(artwork["openmoji"]?.svg == "https://cdn.parseapi.com/emoji/openmoji/17.0.0/1f680.svg")
 #expect(artwork["openmoji"]?.png?["72"] == "https://cdn.parseapi.com/emoji/openmoji/17.0.0/72/1f680.png")
	}

	@Test func catalogFiltersAndPrivateTextBody() async throws {
		let stub = StubTransport(body: #"{"q":"","emojis":[],"total":0,"next_offset":null}"#)
		let client = try makeClient(stub)
		_ = try await client.emojiSearch("face", options: .init(category:"Smileys & Emotion", version:"17.0", maxVersion:"18.0", includeSkinTones:false, offset:0))
		_ = try await client.emojiBrowse(.init(includeSkinTones:false, offset:2))
		let first = try #require(stub.requests.first?.url)
		let values = Dictionary(uniqueKeysWithValues: URLComponents(url:first,resolvingAgainstBaseURL:false)!.queryItems!.map {($0.name,$0.value!)})
 #expect(values == ["q":"face","category":"Smileys & Emotion","version":"17.0","max_version":"18.0","include_skin_tones":"false","offset":"0"])
 #expect(stub.requests[1].url?.query == "include_skin_tones=false&offset=2")
		let lookup = StubTransport(body:#"{"emoji":"🐱","name":"cat face","shortcodes":[]}"#)
		let resolved = try await makeClient(lookup).emoji(":cat:", shortcodeSource:"github")
 #expect(lookup.requests[0].url?.query == "shortcode_source=github")
 #expect(resolved.variants == nil && resolved.base == nil)
		let parse = StubTransport(body:#"{"emojis":[{"emoji":"👍🏿","name":"thumbs up","shortcodes":[],"category":null,"positions":[{"start":2,"end":6},{"start":7,"end":11}],"base":"👍","variants":[{"emoji":"👍🏿","tones":["dark"]}],"shortcode_sources":{"cldr":[],"github":[],"slack":[],"discord":[]}}]}"#)
		let result = try await makeClient(parse).emojiParse("x 👍🏿 👍🏿",deep:true,lang:"fr")
 #expect(result.emojis.count == 1 && result.emojis[0].positions[1].end == 11)
 #expect(result.emojis[0].base == "👍" && result.emojis[0].variants?.first?.tones == ["dark"])
 #expect(parse.requests[0].httpMethod == "GET")
 #expect(URLComponents(url:parse.requests[0].url!,resolvingAgainstBaseURL:false)?.queryItems?.first(where:{$0.name=="text"})?.value=="x 👍🏿 👍🏿")
 #expect(parse.requests[0].httpBody == nil)
 #expect(parse.requests[0].value(forHTTPHeaderField:"X-API-Version") == "2.4.0")
		let taxonomy = try await makeClient(StubTransport(body:#"{"categories":[{"category":"People & Body","subcategories":["hand-fingers-closed"]}]}"#)).emojiCategories()
 #expect(taxonomy.categories[0].subcategories == ["hand-fingers-closed"])
	}
	@Test func fullDownloadMetadataAndArtwork() async throws {
		let path = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Fixtures/emoji-catalog.json")
		let text = try String(contentsOf: path, encoding: .utf8)
		let stub = StubTransport(body: text)
		let client = try makeClient(stub)
		let catalog = try await client.emojiCatalog()
 #expect(stub.requests[0].url?.query == nil)
 #expect(catalog.forms["❤"] == "❤️" && catalog.shortcodes["github"]?["heart"] == ["❤️"])
 #expect(catalog.total == 1 && catalog.scope?.completeInventory == true)
 #expect(catalog.localization?.resolvedLocale == "fr" && catalog.search?.native["❤️"]?.keywords == ["love"])
 #expect(catalog.emojis[0].artwork?.isEmpty == true)
 #expect(catalog.emojis[0].artwork?["openmoji"] == nil)
		_ = try await client.emojiCatalog(.init(maxVersion:"17.0",includeSkinTones:false))
 #expect(stub.requests[1].url?.query == "max_version=17.0&include_skin_tones=false")
		let bundle = try #require(JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String:Any])
		let metadataText = String(decoding: try JSONSerialization.data(withJSONObject: #require(bundle["metadata"])), as: UTF8.self)
		let metadataStub = StubTransport(body: text)
		let metadata = try await makeClient(metadataStub).emojiCatalog().metadata
 #expect(metadata.total == 1 && metadata.sources[0].sourceUrl == "https://unicode.org/emoji")
 #expect(metadata.notices[0].notice == "Full source notice")
 #expect(metadataStub.requests[0].url?.path == "/emoji/catalog" && metadataStub.requests[0].url?.query == nil)
	}

 @Test func privateConversion() async throws {
  let conversion=StubTransport(body:#"{"text":"🐈","total":1,"replacements":[{"emoji":"🐈","shortcode":":cat:","start":0,"end":5}],"unresolved":[]}"#)
 #expect(try await makeClient(conversion).emojiConvert(":cat:",direction:"to_emoji",shortcodeSource:"cldr").text == "🐈")
 #expect(try await makeClient(conversion).emojiConvert(":cat:", direction: "to_emoji").text == "🐈")
 #expect(conversion.requests.last?.url?.query?.contains("shortcode_source=cldr") == true)
 #expect(conversion.requests[0].httpMethod == "GET")
 #expect(URLComponents(url:conversion.requests[0].url!,resolvingAgainstBaseURL:false)?.queryItems?.first(where:{$0.name=="text"})?.value == ":cat:")
 }


}


@Test func emojiLongTextKeepsPostAndEmptyTextKeepsGet() async throws {
 for text in [String(repeating:"🚀",count:8000),""] {
  let stub=StubTransport(body:#"{"emojis":[]}"#)
  _ = try await makeClient(stub).emojiParse(text)
  #expect(stub.requests.count==1)
  let request=stub.requests[0]
  if text.isEmpty {#expect(request.httpMethod=="GET");#expect(URLComponents(url:request.url!,resolvingAgainstBaseURL:false)?.queryItems?.contains(where:{$0.name=="text" && $0.value==""})==true)}
  else {#expect(request.httpMethod=="POST");let body=try #require(request.httpBody);#expect(try JSONSerialization.jsonObject(with:body) as? [String:String] == ["text":text])}
 }
}
