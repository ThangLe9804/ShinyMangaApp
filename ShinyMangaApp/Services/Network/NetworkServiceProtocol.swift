//
//  NetworkService.swift
//  ShinyMangaApp
//
//  Created by Thang Le on 5/10/25.
//

import Alamofire

/// Performs typed HTTP requests against `APIEndpoint` values. Inject fakes in tests.
protocol NetworkServiceProtocol: Sendable {
    /// Decodes the response body as `T` for the given endpoint.
    func request<T: Decodable & Sendable, E: APIEndpoint>(_ endpoint: E) async throws -> T
}
