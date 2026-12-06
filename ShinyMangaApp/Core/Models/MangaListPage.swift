//
//  MangaListPage.swift
//  ShinyMangaApp
//

import Foundation

/// One page of search results plus MangaDex collection metadata for load-more.
struct MangaListPage: Equatable, Sendable {
    let items: [Manga]
    let limit: Int
    let offset: Int
    let total: Int
}
