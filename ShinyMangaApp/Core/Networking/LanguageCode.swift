//
//  LanguageCode.swift
//  ShinyMangaApp
//

import Foundation

/// Subset of MangaDex language codes used in list query filters.
enum LanguageCode: String, CaseIterable, Codable, Sendable {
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
            "Simplified Chinese"
        case .zhHK:
            "Traditional Chinese"
        case .ptBR:
            "Brazilian Portuguese"
        case .es:
            "Castilian Spanish"
        case .esLA:
            "Latin American Spanish"
        case .jaRO:
            "Romanized Japanese"
        case .koRO:
            "Romanized Korean"
        case .zhRO:
            "Romanized Chinese"
        }
    }
}
