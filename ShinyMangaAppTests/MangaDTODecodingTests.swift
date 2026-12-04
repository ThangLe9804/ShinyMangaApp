//
//  MangaDTODecodingTests.swift
//  ShinyMangaAppTests
//

import Foundation
import Testing
@testable import ShinyMangaApp

struct MangaDTODecodingTests {
    private let decoder = JSONDecoder()

    @Test func decodesSearchListFixture() throws {
        let list = try decoder.decode(MangaListDTO.self, from: fixtureData("manga-list"))

        #expect(list.data.isEmpty == false)
        #expect(list.limit == 2)
        #expect(list.offset == 0)
        #expect(list.total > 0)

        let first = try #require(list.data.first)
        #expect(first.type == .manga)
        #expect(list.result == .ok)
        #expect(list.response == .collection)
        #expect(first.attributes.title.isEmpty == false)

        let cover = first.relationships.first { $0.type == .coverArt }
        #expect(cover != nil)
        #expect(cover?.attributes?.fileName?.isEmpty == false)
    }

    @Test func decodesDetailFixtureWithAuthorArtistAndCover() throws {
        let response = try decoder.decode(MangaResponseDTO.self, from: fixtureData("manga-detail"))
        let manga = response.data

        #expect(response.result == .ok)
        #expect(response.response == .entity)
        #expect(manga.id.uuidString.lowercased() == "a1c7c817-4e59-43b7-9365-09675a149a6f")
        #expect(manga.type == .manga)
        #expect(manga.attributes.title["ja-ro"] == "One Piece")
        #expect(manga.attributes.title["en"] == nil)
        #expect(manga.attributes.altTitles.contains { $0["en"] == "One Piece" })
        #expect(manga.attributes.description?["en"]?.isEmpty == false)
        #expect(manga.attributes.status == .ongoing)
        #expect(manga.attributes.tags.isEmpty == false)

        let types = manga.relationships.map(\.type)
        #expect(types.contains(.coverArt))
        #expect(types.contains(.author))
        #expect(types.contains(.artist))

        let author = try #require(manga.relationships.first { $0.type == .author })
        #expect(author.attributes?.name?.isEmpty == false)

        let cover = try #require(manga.relationships.first { $0.type == .coverArt })
        #expect(cover.attributes?.fileName?.hasSuffix(".png") == true)
    }

    @Test func decodesMissingOptionalFieldsWithoutCrashing() throws {
        let response = try decoder.decode(
            MangaResponseDTO.self,
            from: fixtureData("manga-missing-optionals")
        )
        let manga = response.data

        #expect(manga.attributes.description == nil)
        #expect(manga.attributes.status == nil)
        #expect(manga.attributes.tags.isEmpty)
        #expect(manga.relationships.contains { $0.type == .coverArt } == false)
        #expect(manga.relationships.first { $0.type == .author }?.attributes == nil)
        #expect(manga.attributes.altTitles.isEmpty)
    }

    private func fixtureData(_ name: String) throws -> Data {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appending(path: "Fixtures")
            .appending(path: "\(name).json")
        return try Data(contentsOf: url)
    }
}
