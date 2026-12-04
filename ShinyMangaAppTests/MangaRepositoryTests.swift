//
//  MangaRepositoryTests.swift
//  ShinyMangaAppTests
//

import Foundation
import Testing
@testable import ShinyMangaApp

struct MangaRepositoryTests {
    @Test func searchSendsCoverContentRatingAndRelevanceOrder() async throws {
        let fake = FakeNetworkService()
        fake.enqueue(data: try fixtureData("manga-list"))
        let repository = MangaDexMangaRepository(network: fake)

        let page = try await repository.search(title: "One Piece", offset: 0)

        #expect(page.limit == 2)
        #expect(page.offset == 0)
        #expect(page.total == 34)
        #expect(page.items.isEmpty == false)
        #expect(page.items.first?.coverURL?.absoluteString.contains(".256.jpg") == true)

        let items = try queryItems(from: fake)
        #expect(values("includes[]", in: items) == ["cover_art"])
        #expect(values("contentRating[]", in: items) == ["safe", "suggestive"])
        #expect(values("order[relevance]", in: items) == ["desc"])
        #expect(values("limit", in: items) == ["20"])
        #expect(values("offset", in: items) == ["0"])
        #expect(values("title", in: items) == ["One Piece"])
    }

    @Test func detailSendsCoverAuthorAndArtistAndUsesTheOriginalCover() async throws {
        let fake = FakeNetworkService()
        fake.enqueue(data: try fixtureData("manga-detail"))
        let repository = MangaDexMangaRepository(network: fake)

        let onePieceID = try #require(UUID(uuidString: "a1c7c817-4e59-43b7-9365-09675a149a6f"))
        let manga = try await repository.detail(id: onePieceID)

        #expect(manga.id == onePieceID)
        #expect(manga.coverURL?.absoluteString.hasSuffix("2f4aca53-64c7-46ac-ae85-3bc9b3169890.png") == true)
        #expect(manga.coverURL?.absoluteString.contains(".256.jpg") == false)
        #expect(manga.authors.isEmpty == false)
        #expect(manga.artists.isEmpty == false)

        let includes = values("includes[]", in: try queryItems(from: fake)).sorted()
        #expect(includes == ["artist", "author", "cover_art"])
    }

    @Test func searchPastTheWindowThrowsBeforeARequest() async {
        let fake = FakeNetworkService()
        let repository = MangaDexMangaRepository(network: fake)

        await #expect(throws: MangaDexError.paginationLimitExceeded) {
            try await repository.search(title: "One Piece", offset: 9981)
        }
        #expect(fake.recordedRequests.isEmpty)
    }

    @Test func searchSurfacesAQueuedRateLimit() async {
        let fake = FakeNetworkService()
        fake.enqueue(error: .rateLimited)
        let repository = MangaDexMangaRepository(network: fake)

        await #expect(throws: MangaDexError.rateLimited) {
            try await repository.search(title: "One Piece", offset: 0)
        }
        #expect(fake.recordedRequests.count == 1)
    }

    @Test func searchReturnsAnEmptyPage() async throws {
        let fake = FakeNetworkService()
        let body = """
        {"result":"ok","response":"collection","data":[],"limit":20,"offset":40,"total":0}
        """
        fake.enqueue(data: Data(body.utf8))
        let repository = MangaDexMangaRepository(network: fake)

        let page = try await repository.search(title: "zzzz-no-such-title", offset: 40)

        #expect(page.items.isEmpty)
        #expect(page.limit == 20)
        #expect(page.offset == 40)
        #expect(page.total == 0)
        #expect(PaginationGuard.hasMore(offset: page.offset, pageCount: page.items.count, total: page.total) == false)
    }

    private func queryItems(from fake: FakeNetworkService) throws -> [URLQueryItem] {
        let request = try #require(fake.recordedRequests.first)
        let url = try #require(request.url)
        return try #require(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
    }

    private func values(_ name: String, in items: [URLQueryItem]) -> [String] {
        items.filter { $0.name == name }.compactMap(\.value)
    }

    private func fixtureData(_ name: String) throws -> Data {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appending(path: "Fixtures")
            .appending(path: "\(name).json")
        return try Data(contentsOf: url)
    }
}
