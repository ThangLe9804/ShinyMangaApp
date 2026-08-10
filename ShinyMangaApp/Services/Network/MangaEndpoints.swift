//
//  MangaEndpoints.swift
//  ShinyMangaApp
//
//  Created by Thang Le on 9/10/25.
//

import Alamofire
import Foundation

/// Typed MangaDex manga API routes used by the app (anonymous MVP).
enum MangaEndpoints: APIEndpoint {
    /// `GET /manga` — title search / list.
    case list(MangaListQuery)
    /// `GET /manga/{id}` — expands `cover_art`, `author`, and `artist`.
    case detail(id: UUID)

    typealias Query = MangaListQuery

    var path: String {
        switch self {
        case .list:
            return "manga"
        case .detail(let id):
            return "manga/\(id.uuidString.lowercased())"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .list, .detail:
            return .get
        }
    }

    var query: Query? {
        switch self {
        case .list(let query):
            return query
        case .detail:
            return MangaListQuery(includes: ["cover_art", "author", "artist"])
        }
    }
}

/// MangaDex manga query parameters. Array fields encode as repeated `name[]`; `order` as `order[key]`.
struct MangaListQuery: Encodable, Sendable {
    var limit: Int? = 20
    var offset: Int?
    var title: String?
    var includes: [String]?
    var contentRating: [ContentRating]?
    var order: Order?
    var authorOrArtist: UUID?
    var authors: [String]?
    var artists: [String]?
    var year: Int?
    var includedTags: [String]?
    var includedTagsMode: TagsMode?
    var excludedTags: [String]?
    var excludedTagsMode: TagsMode?
    var originalLanguage: [LanguageCode]?
    var excludedOriginalLanguage: [LanguageCode]?
    var publicationDemographic: [PublicationDemographic]?
    var ids: [UUID]?
    var createdAtSince: Date?
    var updatedAtSince: Date?

    struct Order: Encodable, Sendable {
        var relevance: SortDirection?
    }
}

enum SortDirection: String, Encodable, Sendable {
    case asc
    case desc
}

enum TagsMode: String, Encodable, Sendable {
    case and = "AND"
    case or = "OR"
}

enum MangaStatus: String, Encodable, Sendable {
    case ongoing
    case completed
    case hiatus
    case cancelled
}

enum PublicationDemographic: String, Encodable, Sendable {
    case shounen
    case shoujo
    case josei
    case seinen
}

enum LanguageCode: String, CaseIterable, Encodable, Sendable {
    case zh
    case zhHK = "zh-hk"
    case ptBR = "pt-br"
    case es
    case esLA = "es-la"
    case jaRO = "ja-ro"
    case koRO = "ko-ro"
    case zhRO = "zh-ro"

    var displayName: String {
        switch self {
        case .zh:
            return "Simplified Chinese"
        case .zhHK:
            return "Traditional Chinese"
        case .ptBR:
            return "Brazilian Portuguese"
        case .es:
            return "Castilian Spanish"
        case .esLA:
            return "Latin American Spanish"
        case .jaRO:
            return "Romanized Japanese"
        case .koRO:
            return "Romanized Korean"
        case .zhRO:
            return "Romanized Chinese"
        }
    }
}

enum ContentRating: String, Encodable, Sendable {
    case safe
    case suggestive
    case erotica
    case pornographic
}
