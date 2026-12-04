//
//  MangaInclude.swift
//  ShinyMangaApp
//

import Foundation

/// OpenAPI `ReferenceExpansionManga` (`includes[]` on `GET /manga` and `GET /manga/{id}`).
enum MangaInclude: String, Codable, Sendable {
    case manga
    case coverArt = "cover_art"
    case author
    case artist
    case tag
    case creator
}
