//
//  MangaStatus.swift
//  ShinyMangaApp
//

import Foundation

/// OpenAPI `MangaAttributes.status`.
enum MangaStatus: String, Codable, Sendable {
    case ongoing
    case completed
    case hiatus
    case cancelled

    var displayName: String {
        switch self {
        case .ongoing:
            "Ongoing"
        case .completed:
            "Completed"
        case .hiatus:
            "Hiatus"
        case .cancelled:
            "Cancelled"
        }
    }
}
