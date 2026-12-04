//
//  MangaDexErrorMappingTests.swift
//  ShinyMangaAppTests
//

import Alamofire
import Foundation
import Testing
@testable import ShinyMangaApp

struct MangaDexErrorMappingTests {
    @Test func mapsHTTP429ToRateLimited() throws {
        let error = AFError.responseValidationFailed(reason: .unacceptableStatusCode(code: 429))
        #expect(try MangaDexErrorMapping.map(error) == .rateLimited)
    }

    @Test func mapsOtherStatusCodesToRequestFailed() throws {
        let error = AFError.responseValidationFailed(reason: .unacceptableStatusCode(code: 500))
        #expect(try MangaDexErrorMapping.map(error) == .requestFailed(statusCode: 500))
    }

    @Test func mapsDecodingFailure() throws {
        let decoding = DecodingError.dataCorrupted(
            DecodingError.Context(codingPath: [], debugDescription: "bad")
        )
        let error = AFError.responseSerializationFailed(reason: .decodingFailed(error: decoding))
        #expect(try MangaDexErrorMapping.map(error) == .decodingFailed(debugDetail: String(describing: decoding)))
    }

    @Test func mapsDisconnectAndTimeout() throws {
        let offline = AFError.sessionTaskFailed(error: URLError(.notConnectedToInternet))
        let lost = AFError.sessionTaskFailed(error: URLError(.networkConnectionLost))
        let cellularOff = AFError.sessionTaskFailed(error: URLError(.dataNotAllowed))
        let timedOut = AFError.sessionTaskFailed(error: URLError(.timedOut))

        let cannotConnect = AFError.sessionTaskFailed(error: URLError(.cannotConnectToHost))
        let cannotFindHost = AFError.sessionTaskFailed(error: URLError(.cannotFindHost))

        #expect(try MangaDexErrorMapping.map(offline) == .notConnected)
        #expect(try MangaDexErrorMapping.map(lost) == .notConnected)
        #expect(try MangaDexErrorMapping.map(cellularOff) == .notConnected)
        #expect(try MangaDexErrorMapping.map(cannotConnect) == .notConnected)
        #expect(try MangaDexErrorMapping.map(cannotFindHost) == .notConnected)
        #expect(try MangaDexErrorMapping.map(timedOut) == .timedOut)
    }

    @Test func rethrowsCancellationInsteadOfUnknown() {
        let sources: [Error] = [
            CancellationError(),
            AFError.explicitlyCancelled,
            URLError(.cancelled),
            AFError.sessionTaskFailed(error: URLError(.cancelled))
        ]

        for source in sources {
            #expect(throws: CancellationError.self) {
                try MangaDexErrorMapping.map(source)
            }
        }
    }

    @Test func passesThroughAnExistingMangaDexError() throws {
        let error = MangaDexError.paginationLimitExceeded
        #expect(try MangaDexErrorMapping.map(error) == error)
    }
}
