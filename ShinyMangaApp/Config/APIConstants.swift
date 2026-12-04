//
//  APIConstants.swift
//  ShinyMangaApp
//
//  Created by Thang Le on 21/9/25.
//

import Foundation

enum APIConstants {
    static let seasonalApi = "https://antsylich.github.io/mangadex-seasonal/seasonal-list.min.json"
    /// Production MangaDex API host. Do not default to `api.mangadex.dev` (ADR-001 §9).
    static let baseURL = "https://api.mangadex.org"
    static let staffPicksId = "805ba886-dd99-4aa4-b460-4bd7c7b71352"
    static let nekoDevPicksId = "4dd69b87-046e-4a85-9dca-ec88d7d314c7"

    /// App-identifying User-Agent (never omit or spoof a browser).
    static var userAgent: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
        return "ShinyMangaApp/\(version) (iOS)"
    }
}
