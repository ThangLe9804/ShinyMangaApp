//
//  QueryEncodingTests.swift
//  ShinyMangaAppTests
//

import Foundation
import Testing
@testable import ShinyMangaApp

struct QueryEncodingTests {

    @Test func encodesArrayAndNestedOrderKeysForMangaDex() throws {
        let query = MangaListQuery(
            limit: 20,
            offset: 0,
            title: "One Piece",
            includes: [.coverArt],
            contentRating: [.safe, .suggestive],
            order: .init(relevance: .desc)
        )

        let pairs = queryPairs(try query.asQueryItems())

        #expect(pairs["limit"] == ["20"])
        #expect(pairs["offset"] == ["0"])
        #expect(pairs["title"] == ["One Piece"])
        #expect(pairs["includes[]"] == ["cover_art"])
        #expect(pairs["contentRating[]"] == ["safe", "suggestive"])
        #expect(pairs["order[relevance]"] == ["desc"])
    }

    @Test func listURLRequestWiresPathAndQueryItems() throws {
        let request = try MangaEndpoints.list(
            MangaListQuery(
                limit: 20,
                title: "Naruto",
                includes: [.coverArt],
                contentRating: [.safe, .suggestive],
                order: .init(relevance: .desc)
            )
        ).asURLRequest()

        let url = try #require(request.url)
        let items = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)

        #expect(url.path.hasSuffix("/manga"))
        #expect(items.isEmpty == false)
    }

    @Test func detailURLRequestIncludesCoverAuthorArtist() throws {
        let id = try #require(UUID(uuidString: "f9c608a0-6a8a-4a1f-8f9a-0c1b2d3e4f50"))
        let request = try MangaEndpoints.detail(id: id).asURLRequest()
        let url = try #require(request.url)
        let items = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
        let includes = items.filter { $0.name == "includes[]" }.compactMap(\.value).sorted()

        #expect(includes == ["artist", "author", "cover_art"])
        #expect(items.contains { $0.name == "limit" } == false)
        #expect(url.path.hasSuffix("/manga/\(id.uuidString.lowercased())"))
    }

    @Test func apiRequestsSendAppUserAgent() throws {
        let request = try MangaEndpoints.list(MangaListQuery(limit: 1)).asURLRequest()
        let userAgent = try #require(request.value(forHTTPHeaderField: "User-Agent"))

        #expect(userAgent.hasPrefix("ShinyMangaApp/"))
        #expect(userAgent.contains("(iOS)"))
        #expect(userAgent.localizedCaseInsensitiveContains("Mozilla") == false)
    }

    private func queryPairs(_ items: [URLQueryItem]) -> [String: [String]] {
        Dictionary(grouping: items, by: \.name).mapValues { group in
            group.compactMap(\.value)
        }
    }
}
