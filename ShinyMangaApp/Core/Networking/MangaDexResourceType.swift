//
//  MangaDexResourceType.swift
//  ShinyMangaApp
//

import Foundation

/// MangaDex resource / relationship `type` values.
///
/// See https://api.mangadex.org/docs/3-enumerations/
enum MangaDexResourceType: String, Codable, Sendable {
    case manga
    case chapter
    case coverArt = "cover_art"
    case author
    case artist
    case scanlationGroup = "scanlation_group"
    case tag
    case user
    case customList = "custom_list"
}
