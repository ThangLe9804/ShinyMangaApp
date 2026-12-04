//
//  MangaRepository.swift
//  ShinyMangaApp
//

import Foundation

/// MangaDex title search and detail. Throws `MangaDexError`.
protocol MangaRepository: Sendable {
    /// One page of title search. `offset` is the MangaDex collection offset; page size is fixed.
    func search(title: String, offset: Int) async throws -> MangaListPage

    /// Title metadata for `id`, including the original cover and expanded author and artist.
    func detail(id: UUID) async throws -> Manga
}
