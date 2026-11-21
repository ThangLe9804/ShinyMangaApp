//
//  Manga.swift
//  ShinyMangaApp
//

import Foundation

/// App-facing manga whose title, tags, and cover URL are already resolved.
struct Manga: Equatable, Identifiable, Sendable {
    let id: UUID
    let title: String
    let description: String?
    let status: MangaStatus?
    let tags: [String]
    let authors: [String]
    let artists: [String]
    let coverURL: URL?
}
