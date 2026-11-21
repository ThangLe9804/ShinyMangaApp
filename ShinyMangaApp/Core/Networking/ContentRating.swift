//
//  ContentRating.swift
//  ShinyMangaApp
//

import Foundation

/// OpenAPI manga `contentRating`.
enum ContentRating: String, Codable, Sendable {
    case safe
    case suggestive
    case erotica
    case pornographic
}
