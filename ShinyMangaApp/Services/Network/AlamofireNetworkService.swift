//
//  AlamofireNetworkService.swift
//  ShinyMangaApp
//
//  Created by Thang Le on 5/10/25.
//

import Alamofire
import Foundation

/// Alamofire-backed `NetworkServiceProtocol` implementation.
final class AlamofireNetworkService: NetworkServiceProtocol, Sendable {
    func request<T, E>(_ endpoint: E) async throws -> T where T: Decodable & Sendable, E: APIEndpoint {
        do {
            let urlRequest = try endpoint.asURLRequest()
            return try await AF.request(urlRequest)
                .validate()
                .serializingDecodable(T.self)
                .value
        } catch {
            throw try MangaDexErrorMapping.map(error)
        }
    }
}

/// Turns Alamofire and transport failures into `MangaDexError`.
///
/// Cancellation is rethrown as `CancellationError` so a superseded search is not shown as a failure.
enum MangaDexErrorMapping {
    static func map(_ error: Error) throws -> MangaDexError {
        try throwIfCancelled(error)

        if let mangaDexError = error as? MangaDexError {
            return mangaDexError
        }

        if let afError = error as? AFError {
            switch afError {
            case .responseValidationFailed:
                if afError.responseCode == 429 {
                    return .rateLimited
                }
                if let statusCode = afError.responseCode {
                    return .requestFailed(statusCode: statusCode)
                }
                return .unknown(debugDetail: String(describing: afError))
            case .responseSerializationFailed(let reason):
                guard case .decodingFailed(let underlying) = reason else {
                    return .unknown(debugDetail: String(describing: afError))
                }
                return .decodingFailed(debugDetail: String(describing: underlying))
            case .sessionTaskFailed(let underlying):
                return try mapTransport(underlying)
            default:
                return .unknown(debugDetail: String(describing: afError))
            }
        }

        if error is DecodingError {
            return .decodingFailed(debugDetail: String(describing: error))
        }

        return try mapTransport(error)
    }

    private static func throwIfCancelled(_ error: Error) throws {
        if error is CancellationError {
            throw error
        }
        if let afError = error as? AFError, case .explicitlyCancelled = afError {
            throw CancellationError()
        }
        if let urlError = error as? URLError, urlError.code == .cancelled {
            throw CancellationError()
        }
    }

    private static func mapTransport(_ error: Error) throws -> MangaDexError {
        try throwIfCancelled(error)
        guard let urlError = error as? URLError else {
            return .unknown(debugDetail: String(describing: error))
        }
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed,
             .cannotConnectToHost, .cannotFindHost:
            return .notConnected
        case .timedOut:
            return .timedOut
        default:
            return .unknown(debugDetail: String(describing: urlError))
        }
    }
}
