//
//  PublicationDemographic.swift
//  ShinyMangaApp
//

import Foundation

/// OpenAPI manga `publicationDemographic`.
enum PublicationDemographic: String, Codable, Sendable {
    case shounen
    case shoujo
    case josei
    case seinen
}
