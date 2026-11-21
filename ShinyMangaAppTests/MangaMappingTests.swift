//
//  MangaMappingTests.swift
//  ShinyMangaAppTests
//

import Foundation
import Testing
@testable import ShinyMangaApp

struct LocalizedStringMappingTests {
    @Test func prefersEnglishWhenPresent() {
        let result = LocalizedStringMapping.preferredLocalizedString(
            ["ja": "ワンピース", "en": "One Piece"],
            emptyFallback: "Untitled"
        )
        #expect(result == "One Piece")
    }

    @Test func fallsBackToSingleNonEnglishKey() {
        let result = LocalizedStringMapping.preferredLocalizedString(
            ["ja-ro": "One Piece"],
            emptyFallback: "Untitled"
        )
        #expect(result == "One Piece")
    }

    @Test func emptyMapUsesUntitledFallbackForTitle() {
        let result = LocalizedStringMapping.preferredLocalizedString(
            [:],
            emptyFallback: "Untitled"
        )
        #expect(result == "Untitled")
    }

    @Test func missingMapUsesNilFallbackForDescription() {
        let result = LocalizedStringMapping.preferredLocalizedString(
            nil,
            emptyFallback: nil
        )
        #expect(result == nil)
    }

    @Test func whitespaceOnlyValuesAreTreatedAsEmpty() {
        let result = LocalizedStringMapping.preferredLocalizedString(
            ["en": "   "],
            emptyFallback: nil
        )
        #expect(result == nil)
    }

    @Test func emptyEnglishFallsBackToOtherLanguage() {
        let result = LocalizedStringMapping.preferredLocalizedString(
            ["en": "", "ja": "ワンピース"],
            emptyFallback: "Untitled"
        )
        #expect(result == "ワンピース")
    }
}

struct CoverURLBuilderTests {
    private let fileName = "26dd0120-b5f1-4a21-8add-2028532318e4.png"

    @Test func buildsOriginalCoverURL() throws {
        let mangaID = try #require(UUID(uuidString: "a1c7c817-4e59-43b7-9365-09675a149a6f"))
        let url = CoverURLBuilder.url(mangaID: mangaID, fileName: fileName, style: .original)
        #expect(
            url?.absoluteString
                == "https://uploads.mangadex.org/covers/\(mangaID.uuidString.lowercased())/\(fileName)"
        )
    }

    @Test func listThumbnailKeepsOriginalExtensionThen256Jpg() throws {
        let mangaID = try #require(UUID(uuidString: "a1c7c817-4e59-43b7-9365-09675a149a6f"))
        let url = CoverURLBuilder.url(mangaID: mangaID, fileName: fileName, style: .listThumbnail)
        #expect(
            url?.absoluteString
                == "https://uploads.mangadex.org/covers/\(mangaID.uuidString.lowercased())/\(fileName).256.jpg"
        )
        #expect(url?.absoluteString.hasSuffix(".png.256.jpg") == true)
        #expect(url?.lastPathComponent.hasSuffix("26dd0120-b5f1-4a21-8add-2028532318e4.256.jpg") == false)
    }

    @Test func nilOrEmptyFileNameReturnsNil() throws {
        let mangaID = try #require(UUID(uuidString: "a1c7c817-4e59-43b7-9365-09675a149a6f"))
        #expect(CoverURLBuilder.url(mangaID: mangaID, fileName: nil, style: .original) == nil)
        #expect(CoverURLBuilder.url(mangaID: mangaID, fileName: "  ", style: .listThumbnail) == nil)
    }
}

struct TagOverflowTests {
    @Test func eightOrFewerTagsHaveNoOverflowText() {
        let tags = (1...8).map { "Tag \($0)" }
        let overflow = TagOverflowFormatting.visibleTags(tags)
        #expect(overflow.visible == tags)
        #expect(overflow.remainderCount == 0)
        #expect(overflow.overflowText == nil)
    }

    @Test func tenTagsShowEightAndTwoMore() {
        let tags = (1...10).map { "Tag \($0)" }
        let overflow = TagOverflowFormatting.visibleTags(tags)
        #expect(overflow.visible == Array(tags.prefix(8)))
        #expect(overflow.remainderCount == 2)
        #expect(overflow.overflowText == "and 2 more")
    }
}

struct MangaMapperTests {
    private let decoder = JSONDecoder()

    @Test func mapsOnePieceDetailFixtureIncludingAltTitleAndFullCover() throws {
        let response = try decoder.decode(MangaResponseDTO.self, from: fixtureData("manga-detail"))
        let manga = MangaMapper.map(entity: response.data, coverStyle: .original)

        #expect(manga.id.uuidString.lowercased() == "a1c7c817-4e59-43b7-9365-09675a149a6f")
        #expect(manga.title == "One Piece")
        #expect(manga.description?.isEmpty == false)
        #expect(manga.status == .ongoing)
        #expect(manga.tags.isEmpty == false)
        #expect(manga.authors == ["Oda Eiichirou (尾田栄一郎)"])
        #expect(manga.artists == ["Oda Eiichirou (尾田栄一郎)"])
        #expect(
            manga.coverURL?.absoluteString
                == "https://uploads.mangadex.org/covers/a1c7c817-4e59-43b7-9365-09675a149a6f/2f4aca53-64c7-46ac-ae85-3bc9b3169890.png"
        )
    }

    @Test func mapsListPageWithThumbnailCovers() throws {
        let list = try decoder.decode(MangaListDTO.self, from: fixtureData("manga-list"))
        let page = MangaMapper.map(list: list)

        #expect(page.limit == list.limit)
        #expect(page.offset == list.offset)
        #expect(page.total == list.total)
        #expect(page.items.count == list.data.count)

        let first = try #require(page.items.first)
        #expect(first.title == "One Piece")
        #expect(first.coverURL?.absoluteString.hasSuffix(".png.256.jpg") == true)
    }

    @Test func missingOptionalsDoNotCrashAndLeaveCoverNil() throws {
        let response = try decoder.decode(
            MangaResponseDTO.self,
            from: fixtureData("manga-missing-optionals")
        )
        let manga = MangaMapper.map(entity: response.data, coverStyle: .original)

        #expect(manga.title == "Untitled Fixture")
        #expect(manga.description == nil)
        #expect(manga.status == nil)
        #expect(manga.tags.isEmpty)
        #expect(manga.authors.isEmpty)
        #expect(manga.artists.isEmpty)
        #expect(manga.coverURL == nil)
    }

    @Test func mapsKnownAndUnknownStatusValues() throws {
        let ongoing = try mapDecodedStatus("ongoing")
        let unknown = try mapDecodedStatus("not_a_mangadex_status")
        let missing = try mapDecodedStatus(nil)

        #expect(ongoing == .ongoing)
        #expect(unknown == nil)
        #expect(missing == nil)
    }

    @Test func skipsEmptyTagNames() throws {
        let entity = MangaEntityDTO(
            id: try #require(UUID(uuidString: "00000000-0000-4000-8000-000000000010")),
            type: .manga,
            attributes: MangaAttributesDTO(
                title: ["en": "Tagged"],
                tags: [
                    TagDTO(
                        id: try #require(UUID(uuidString: "00000000-0000-4000-8000-000000000011")),
                        attributes: TagAttributesDTO(name: ["en": "Action"])
                    ),
                    TagDTO(
                        id: try #require(UUID(uuidString: "00000000-0000-4000-8000-000000000012")),
                        attributes: TagAttributesDTO(name: ["en": ""])
                    ),
                ]
            )
        )
        let manga = MangaMapper.map(entity: entity, coverStyle: .listThumbnail)
        #expect(manga.tags == ["Action"])
    }

    @Test func prefersEnglishAltTitleWhenPrimaryTitleHasNoEnglish() throws {
        let entity = MangaEntityDTO(
            id: try #require(UUID(uuidString: "00000000-0000-4000-8000-000000000030")),
            type: .manga,
            attributes: MangaAttributesDTO(
                title: ["ja": "ワンピース"],
                altTitles: [["en": "One Piece"]]
            )
        )
        let manga = MangaMapper.map(entity: entity, coverStyle: .original)
        #expect(manga.title == "One Piece")
    }

    private func mapDecodedStatus(_ rawStatus: String?) throws -> MangaStatus? {
        let statusField: String
        if let rawStatus {
            statusField = ",\"status\":\"\(rawStatus)\""
        } else {
            statusField = ""
        }
        let json = Data(
            """
            {
              "id": "00000000-0000-4000-8000-000000000020",
              "type": "manga",
              "attributes": {
                "title": { "en": "Status Fixture" }
                \(statusField)
              }
            }
            """.utf8
        )
        let entity = try decoder.decode(MangaEntityDTO.self, from: json)
        return MangaMapper.map(entity: entity, coverStyle: .original).status
    }

    private func fixtureData(_ name: String) throws -> Data {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appending(path: "Fixtures")
            .appending(path: "\(name).json")
        return try Data(contentsOf: url)
    }
}
