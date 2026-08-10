//
//  AlamofireNetworkService.swift
//  ShinyMangaApp
//
//  Created by Thang Le on 5/10/25.
//

import Alamofire

/// Alamofire-backed `NetworkServiceProtocol` implementation.
final class AlamofireNetworkService: NetworkServiceProtocol {
    func request<T, E>(_ endpoint: E) async throws -> T where T: Decodable, E: APIEndpoint {
        return try await withCheckedThrowingContinuation { continuation in
            do {
                let urlRequest = try endpoint.asURLRequest()
                AF.request(urlRequest)
                    .validate()
                    .responseDecodable(of: T.self) { response in
                        switch response.result {
                        case .success(let value):
                            continuation.resume(returning: value)
                        case .failure(let error):
                            continuation.resume(throwing: error)
                        }
                    }
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
