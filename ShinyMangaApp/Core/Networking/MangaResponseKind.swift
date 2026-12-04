//
//  MangaResponseKind.swift
//  ShinyMangaApp
//

import Foundation

/// OpenAPI response envelope `response` (`collection` vs `entity`).
enum MangaResponseKind: String, Codable, Sendable {
    case collection
    case entity
}
