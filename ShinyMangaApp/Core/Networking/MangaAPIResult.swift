//
//  MangaAPIResult.swift
//  ShinyMangaApp
//

import Foundation

/// OpenAPI response envelope `result`.
enum MangaAPIResult: String, Codable, Sendable {
    case ok
    case error
}
