import Foundation

/// An address with its recorded role; role does not imply mailing validity or headquarters.
public struct CompanyProfileAddress: Codable, Sendable {
	public let cityName: String?
	public let type: String
	public let street: String?
	public let city: String?
	public let state: String?
	public let postal: String?
	public let country: String?
}

/// A reported exchange/symbol pair. No listings does not establish private ownership.
public struct CompanyProfileListing: Codable, Sendable {
	public let exchange: String
	public let symbol: String
}

/// Recorded registration jurisdiction, separate from address or operating location.
public struct CompanyProfileJurisdiction: Codable, Sendable {
	public let country: String
	public let state: String?
}

/// Another associated hostname and its recorded URL, when known.
public struct CompanyProfileWebsite: Codable, Sendable {
	public let domain: String
	public let url: String?
}

/// An authority-scoped identifier; values preserve leading zeros.
public struct CompanyProfileIdentifier: Codable, Sendable {
	public let type: String
	public let authority: String
	public let value: String
}

/// A reported classification; type is an open scheme string.
public struct CompanyProfileIndustry: Codable, Sendable {
	public let type: String
	public let code: String
	public let name: String?
}

/// Reported founding value and precision (year, month or day), distinct from incorporation.
public struct CompanyProfileFounding: Codable, Sendable {
	public let value: String
	/// Open string; currently year, month or day. Preserve the source value without padding.
	public let precision: String
}

/// Reported workforce count at its explicit measurement date.
public struct CompanyProfileEmployees: Codable, Sendable {
	public let count: Int
	public let asOf: String
	/// Open string: headcount, full_time or full_time_equivalent. Nil on older responses.
	public let basis: String?
	/// Open string, currently legal_entity or consolidated_group.
	public let scope: String
	/// Open string, currently reported.
	public let method: String
	public let approximate: Bool?

	private enum CodingKeys: String, CodingKey { case count, asOf, basis, scope, method, approximate }
	public init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		count = try values.decode(Int.self, forKey: .count)
		asOf = try values.decode(String.self, forKey: .asOf)
		basis = try values.decodeIfPresent(String.self, forKey: .basis)
		scope = try values.decode(String.self, forKey: .scope)
		// Retain the published getter, with an empty value when metadata is omitted.
		method = values.contains(.method) ? try values.decode(String.self, forKey: .method) : ""
		approximate = try values.decodeIfPresent(Bool.self, forKey: .approximate)
	}
}

/// Legal form recorded by a register; codes remain open strings.
public struct CompanyProfileRegistrationLegalForm: Codable, Sendable {
	public let code: String
	public let name: String
}

/// Recorded principal-address components, not inferred ISO codes or headquarters.
public struct CompanyProfileRegistrationAddress: Codable, Sendable {
	public let kind: String
	public let line1: String?
	public let line2: String?
	public let city: String?
	public let state: String?
	public let postal: String?
	public let countryRaw: String?
}

/// Registry-scoped legal facts, not an operation or tax-exemption verdict.
public struct CompanyProfileRegistration: Codable, Sendable {
	public let authority: String
	public let number: String
	public let jurisdiction: CompanyProfileJurisdiction
	public let role: String
	public let legalForm: CompanyProfileRegistrationLegalForm
	public let status: String
	/// This register's reported entity-form date, not universal incorporation or founding.
	public let formationDate: String?
	public let address: CompanyProfileRegistrationAddress?
}

/// Attribution only for the named selected enrichment fields; observation is not a source update.
public struct CompanyProfileSource: Codable, Sendable {
	public let type: String
	public let url: String
	public let fields: [String]
	/// Artifact observation timestamp.
	public let observedAt: String
	/// Explicit source update timestamp, or null. Measurement dates belong to employees.as_of.
	public let updatedAt: String?
}

/// Selected public business number, not a reachability verdict.
public struct CompanyProfilePhone: Codable, Sendable {
	public let number: String
	public let kind: String?
}

/// Selected public business email, not a delivery verdict.
public struct CompanyProfileEmail: Codable, Sendable {
	public let address: String
	public let kind: String?
}

/// An associated domain and its recorded URL.
public typealias CompanyProfileDomain = CompanyProfileWebsite

public struct CompanySocialProfile: Codable, Sendable {
 public let platform: String?
 public let url: String
 public let handle: String?
}
public struct CompanyPhoneNumber: Codable, Sendable {
 public let number: String
 public let type: String?
 public let country: String?
 public let e164: String?
}
public struct CompanyEmailAddress: Codable, Sendable {
 public let address: String
 public let type: String?
}

/// Optional directory detail. Every member may be missing or null; existing releases may omit enrichment fields.
public struct CompanyProfileDeep: Codable, Sendable {
 public let domains: [CompanyProfileDomain]?
 public let socialProfiles: [CompanySocialProfile]?
 public let phoneNumbers: [CompanyPhoneNumber]?
 public let emailAddresses: [CompanyEmailAddress]?
	public let legalName: String?
	public let aliases: [String]?
	public let jurisdiction: CompanyProfileJurisdiction?
	/// Recorded legal status; not an operating or compliance verdict.
	public let status: String?
	public let websites: [CompanyProfileWebsite]?
	public let identifiers: [CompanyProfileIdentifier]?
	public let incorporated: String?
	public let addresses: [CompanyProfileAddress]?
	public let industries: [CompanyProfileIndustry]?
	public let parent: String?
	public let description: String?
	/// Reported asset URL; the client does not fetch or license the asset.
	public let logo: String?
	/// Selected company account URLs; an empty array does not prove no accounts exist.
	public let socials: [String]?
	public let phones: [CompanyProfilePhone]?
	public let emails: [CompanyProfileEmail]?
	public let founded: Int?
	public let employees: CompanyProfileEmployees?
	public let registrations: [CompanyProfileRegistration]?
	/// Attribution for projected enrichment fields only, not the entire legal profile.
	public let sources: [CompanyProfileSource]?
}

/// Search match evidence. Open strings permit future fields and identifier/listing namespaces.
public struct CompanyMatch: Codable, Sendable {
	public let field: String?
	public let value: String?
	public let type: String?
	public let authority: String?
	public let exchange: String?
}

/// A directory profile, distinct from national company-number validation.
public struct CompanyProfile: Codable, Sendable {
	public let company: String?
	public let name: String
	public let country: String?
	public let website: String?
	public let listings: [CompanyProfileListing]
	public let address: CompanyProfileAddress?
	public let domains: [CompanyProfileDomain]?
 public let socialProfiles: [CompanySocialProfile]?
 public let phoneNumbers: [CompanyPhoneNumber]?
 public let emailAddresses: [CompanyEmailAddress]?
	public let legalName: String?
	public let aliases: [String]?
	public let jurisdiction: CompanyProfileJurisdiction?
	/// Recorded legal status; not an operating or compliance verdict.
	public let status: String?
	public let websites: [CompanyProfileWebsite]?
	public let identifiers: [CompanyProfileIdentifier]?
	public let incorporated: String?
	public let addresses: [CompanyProfileAddress]?
	public let industries: [CompanyProfileIndustry]?
	public let parent: CompanyReference?
	public let description: String?
	/// Reported asset URL; the client does not fetch or license the asset.
	public let logo: String?
	/// Selected company account URLs; an empty array does not prove no accounts exist.
	public let socials: [String]?
	public let phones: [CompanyProfilePhone]?
	public let emails: [CompanyProfileEmail]?
	public let founded: Int?
	public let employees: CompanyProfileEmployees?
	public let registrations: [CompanyProfileRegistration]?
	/// Attribution for projected enrichment fields only, not the entire legal profile.
	public let sources: [CompanyProfileSource]?

    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        company = try values.contains(.company)
            ? values.decodeIfPresent(String.self, forKey: .company)
            : decoder.legacyRelation(String.self, .id)
        name = try values.decode(String.self, forKey: .name)
        country = try values.decodeIfPresent(String.self, forKey: .country)
        website = try values.decodeIfPresent(String.self, forKey: .website)
        listings = try values.decode([CompanyProfileListing].self, forKey: .listings)
        address = try values.decodeIfPresent(CompanyProfileAddress.self, forKey: .address)
        domains = try values.decodeIfPresent([CompanyProfileDomain].self, forKey: .domains)
        socialProfiles = try values.decodeIfPresent([CompanySocialProfile].self, forKey: .socialProfiles)
        phoneNumbers = try values.decodeIfPresent([CompanyPhoneNumber].self, forKey: .phoneNumbers)
        emailAddresses = try values.decodeIfPresent([CompanyEmailAddress].self, forKey: .emailAddresses)
        legalName = try values.decodeIfPresent(String.self, forKey: .legalName)
        aliases = try values.decodeIfPresent([String].self, forKey: .aliases)
        jurisdiction = try values.decodeIfPresent(CompanyProfileJurisdiction.self, forKey: .jurisdiction)
        status = try values.decodeIfPresent(String.self, forKey: .status)
        websites = try values.decodeIfPresent([CompanyProfileWebsite].self, forKey: .websites)
        identifiers = try values.decodeIfPresent([CompanyProfileIdentifier].self, forKey: .identifiers)
        incorporated = try values.decodeIfPresent(String.self, forKey: .incorporated)
        addresses = try values.decodeIfPresent([CompanyProfileAddress].self, forKey: .addresses)
        industries = try values.decodeIfPresent([CompanyProfileIndustry].self, forKey: .industries)
        parent = try values.decodeIfPresent(CompanyReference.self, forKey: .parent)
        description = try values.decodeIfPresent(String.self, forKey: .description)
        logo = try values.decodeIfPresent(String.self, forKey: .logo)
        socials = try values.decodeIfPresent([String].self, forKey: .socials)
        phones = try values.decodeIfPresent([CompanyProfilePhone].self, forKey: .phones)
        emails = try values.decodeIfPresent([CompanyProfileEmail].self, forKey: .emails)
        founded = try values.decodeIfPresent(Int.self, forKey: .founded)
        employees = try values.decodeIfPresent(CompanyProfileEmployees.self, forKey: .employees)
        registrations = try values.decodeIfPresent([CompanyProfileRegistration].self, forKey: .registrations)
        sources = try values.decodeIfPresent([CompanyProfileSource].self, forKey: .sources)
    }
}

/// A directory search profile with match evidence; a match is not proof of legal identity.
public struct CompanyCandidate: Codable, Sendable {
	public let company: String?
	public let name: String
	public let country: String?
	public let website: String?
	public let listings: [CompanyProfileListing]
	public let address: CompanyProfileAddress?
	public let domains: [CompanyProfileDomain]?
 public let socialProfiles: [CompanySocialProfile]?
 public let phoneNumbers: [CompanyPhoneNumber]?
 public let emailAddresses: [CompanyEmailAddress]?
	public let legalName: String?
	public let aliases: [String]?
	public let jurisdiction: CompanyProfileJurisdiction?
	/// Recorded legal status; not an operating or compliance verdict.
	public let status: String?
	public let websites: [CompanyProfileWebsite]?
	public let identifiers: [CompanyProfileIdentifier]?
	public let incorporated: String?
	public let addresses: [CompanyProfileAddress]?
	public let industries: [CompanyProfileIndustry]?
	public let parent: CompanyReference?
	public let description: String?
	/// Reported asset URL; the client does not fetch or license the asset.
	public let logo: String?
	/// Selected company account URLs; an empty array does not prove no accounts exist.
	public let socials: [String]?
	public let phones: [CompanyProfilePhone]?
	public let emails: [CompanyProfileEmail]?
	public let founded: Int?
	public let employees: CompanyProfileEmployees?
	public let registrations: [CompanyProfileRegistration]?
	/// Attribution for projected enrichment fields only, not the entire legal profile.
	public let sources: [CompanyProfileSource]?
	public let match: CompanyMatch

    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        company = try values.contains(.company)
            ? values.decodeIfPresent(String.self, forKey: .company)
            : decoder.legacyRelation(String.self, .id)
        name = try values.decode(String.self, forKey: .name)
        country = try values.decodeIfPresent(String.self, forKey: .country)
        website = try values.decodeIfPresent(String.self, forKey: .website)
        listings = try values.decode([CompanyProfileListing].self, forKey: .listings)
        address = try values.decodeIfPresent(CompanyProfileAddress.self, forKey: .address)
        domains = try values.decodeIfPresent([CompanyProfileDomain].self, forKey: .domains)
        socialProfiles = try values.decodeIfPresent([CompanySocialProfile].self, forKey: .socialProfiles)
        phoneNumbers = try values.decodeIfPresent([CompanyPhoneNumber].self, forKey: .phoneNumbers)
        emailAddresses = try values.decodeIfPresent([CompanyEmailAddress].self, forKey: .emailAddresses)
        legalName = try values.decodeIfPresent(String.self, forKey: .legalName)
        aliases = try values.decodeIfPresent([String].self, forKey: .aliases)
        jurisdiction = try values.decodeIfPresent(CompanyProfileJurisdiction.self, forKey: .jurisdiction)
        status = try values.decodeIfPresent(String.self, forKey: .status)
        websites = try values.decodeIfPresent([CompanyProfileWebsite].self, forKey: .websites)
        identifiers = try values.decodeIfPresent([CompanyProfileIdentifier].self, forKey: .identifiers)
        incorporated = try values.decodeIfPresent(String.self, forKey: .incorporated)
        addresses = try values.decodeIfPresent([CompanyProfileAddress].self, forKey: .addresses)
        industries = try values.decodeIfPresent([CompanyProfileIndustry].self, forKey: .industries)
        parent = try values.decodeIfPresent(CompanyReference.self, forKey: .parent)
        description = try values.decodeIfPresent(String.self, forKey: .description)
        logo = try values.decodeIfPresent(String.self, forKey: .logo)
        socials = try values.decodeIfPresent([String].self, forKey: .socials)
        phones = try values.decodeIfPresent([CompanyProfilePhone].self, forKey: .phones)
        emails = try values.decodeIfPresent([CompanyProfileEmail].self, forKey: .emails)
        founded = try values.decodeIfPresent(Int.self, forKey: .founded)
        employees = try values.decodeIfPresent(CompanyProfileEmployees.self, forKey: .employees)
        registrations = try values.decodeIfPresent([CompanyProfileRegistration].self, forKey: .registrations)
        sources = try values.decodeIfPresent([CompanyProfileSource].self, forKey: .sources)
        match = try values.decode(CompanyMatch.self, forKey: .match)
    }
}

/// One page of company candidates. Reuse next with the same selector, filters and limit.
public struct CompanySearch: Codable, Sendable {
	public let companies: [CompanyCandidate]
	public let next: String?
}






