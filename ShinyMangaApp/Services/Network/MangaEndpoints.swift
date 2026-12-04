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
            return MangaListQuery(limit: nil, includes: [.coverArt, .author, .artist])
        }
    }
}

/// MangaDex manga query parameters. Array fields encode as repeated `name[]`; `order` as `order[key]`.
struct MangaListQuery: Encodable, Sendable {
    var limit: Int? = 20
    var offset: Int?
    var title: String?
    var includes: [MangaInclude]?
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
