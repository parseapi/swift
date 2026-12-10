import Foundation
import Testing
@testable import ParseAPI
@Test func currencyRestorationPreservesUnknownZeroAndServerPrecision() throws {
 let url=URL(fileURLWithPath:#filePath).deletingLastPathComponent().appendingPathComponent("Fixtures/CurrencyCompatibility.json")
 let rows=try JSONSerialization.jsonObject(with:Data(contentsOf:url)) as! [String:Any]
 let codec=JSONDecoder();codec.keyDecodingStrategy = .convertFromSnakeCase
 func get<T:Decodable>(_ name:String,_ type:T.Type)throws->T{try codec.decode(type,from:JSONSerialization.data(withJSONObject:rows[name]!))}
 let p=try get("profile",Currency.self)
 #expect(p.digits==0)
 #expect(p.symbol==nil)
 #expect(p.countries==["JP"])
 for name in ["locked","nulls"]{let p=try get(name,Currency.self)
 #expect(p.isoNumeric==nil)
 #expect(p.namePlural==nil)
 #expect(p.countries==nil)}
 let r=try get("rate",CurrencyRate.self)
 #expect(r.rate==158.33550065)
 #expect(r.amount==1.005)
 #expect(r.converted==1)
 let z=try get("zero",CurrencyRate.self)
 #expect(z.rate==0)
 #expect(z.amount==0)
 #expect(z.converted==0)
}

@Test func labeledCurrencyRatePreservesDirectionAndExistingFunctionReference() async throws {
    let stub = StubTransport(body: #"{"base":"USD","quote":"EUR","date":"2026-01-05","rate":0.85}"#)
    let client = try makeClient(stub)
    let original = client.currencyRate
    _ = try await original("USD", "EUR", "2026-01-05", 2)
    _ = try await client.currencyRate(from: "USD", to: "EUR", date: "2026-01-05", amount: 2)
    let urls = stub.requests.compactMap { $0.url }
    #expect(urls.count == 2)
    #expect(urls.first?.path == "/currency/USD/EUR")
    #expect(urls.first == urls.last)
}
