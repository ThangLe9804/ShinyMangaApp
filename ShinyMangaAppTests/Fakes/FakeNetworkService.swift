//
//  FakeNetworkService.swift
//  ShinyMangaAppTests
//

import Foundation
import os
@testable import ShinyMangaApp

/// Queues response bodies or `MangaDexError`s and records each request URL.
///
/// The recorded-request log is mutable shared state, so it stays behind a lock for `Sendable`.
final class FakeNetworkService: NetworkServiceProtocol, Sendable {
    private struct State {
        var results: [Result<Data, MangaDexError>] = []
        var requests: [URLRequest] = []
    }

    private let state = OSAllocatedUnfairLock(initialState: State())

    func enqueue(data: Data) {
        state.withLock { $0.results.append(.success(data)) }
    }

    func enqueue(error: MangaDexError) {
        state.withLock { $0.results.append(.failure(error)) }
    }

    var recordedRequests: [URLRequest] {
        state.withLock { $0.requests }
    }

    func request<T: Decodable & Sendable, E: APIEndpoint>(_ endpoint: E) async throws -> T {
        let urlRequest = try endpoint.asURLRequest()
        let data = try state.withLock { state -> Data in
            state.requests.append(urlRequest)
            guard state.results.isEmpty == false else {
                throw MangaDexError.unknown(debugDetail: "FakeNetworkService has no queued response")
            }
            switch state.results.removeFirst() {
            case .success(let data):
                return data
            case .failure(let error):
                throw error
            }
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
