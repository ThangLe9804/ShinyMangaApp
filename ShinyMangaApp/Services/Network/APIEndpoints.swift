//
//  APIEndpoints.swift
//  ShinyMangaApp
//
//  Created by Thang Le on 5/10/25.
//

import Alamofire
import Foundation

/// Typed MangaDex HTTP endpoint. Default headers include the app `User-Agent` (ADR-001 §9).
protocol APIEndpoint {
    associatedtype Body: Encodable = EmptyBody
    associatedtype Query: Encodable = EmptyQuery

    var baseURL: String { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: HTTPHeaders? { get }
    var query: Query? { get }
    var body: Body? { get }

    /// Builds a `URLRequest` with path, MangaDex-style query items, and optional JSON body.
    func asURLRequest() throws -> URLRequest
}

extension APIEndpoint {
    var baseURL: String { APIConstants.baseURL }
    var headers: HTTPHeaders? {
        [
            "Accept": "application/json",
            "User-Agent": APIConstants.userAgent
        ]
    }
    var query: Query? { nil }
    var body: Body? { nil }

    func asURLRequest() throws -> URLRequest {
        var url = try (baseURL + "/" + path).asURL()

        if let query, !(query is EmptyQuery) {
            let queryItems = try query.asQueryItems()
            var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
            components?.queryItems = queryItems
            if let newURL = components?.url {
                url = newURL
            }
        }

        var request = try URLRequest(url: url, method: method, headers: headers)

        if let body, !(body is EmptyBody) {
            request.httpBody = try JSONEncoder().encode(body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        return request
    }
}

struct EmptyBody: Encodable, Sendable {}
struct EmptyQuery: Encodable, Sendable {}
