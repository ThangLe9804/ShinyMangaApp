//
//  MangaDexMangaRepository.swift
//  ShinyMangaApp
//

import Foundation

/// `MangaRepository` backed by `NetworkServiceProtocol`. Does not import Alamofire.
final class MangaDexMangaRepository: MangaRepository, Sendable {
    private let network: any NetworkServiceProtocol

    init(network: any NetworkServiceProtocol) {
        self.network = network
    }

    func search(title: String, offset: Int) async throws -> MangaListPage {
        let limit = PaginationGuard.pageLimit
        guard PaginationGuard.canRequest(offset: offset, limit: limit) else {
            throw MangaDexError.paginationLimitExceeded
        }

        let query = MangaListQuery(
            limit: limit,
            offset: offset,
            title: title,
            includes: [.coverArt],
            contentRating: [.safe, .suggestive],
            order: .init(relevance: .desc)
        )
        let list: MangaListDTO = try await network.request(MangaEndpoints.list(query))
        return MangaMapper.map(list: list)
    }

    func detail(id: UUID) async throws -> Manga {
        let response: MangaResponseDTO = try await network.request(MangaEndpoints.detail(id: id))
        return MangaMapper.map(entity: response.data, coverStyle: .original)
    }
}
