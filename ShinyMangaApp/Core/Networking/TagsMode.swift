//
//  TagsMode.swift
//  ShinyMangaApp
//

import Foundation

/// MangaDex included/excluded tags mode.
enum TagsMode: String, Codable, Sendable {
    case and = "AND"
    case or = "OR"
}
