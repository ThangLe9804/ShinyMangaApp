//
//  MangaDexError.swift
//  ShinyMangaApp
//

import Foundation

/// Failures from a manga search or detail read.
///
/// Cases stay structured so a caller can choose user-facing copy. `debugDetail` is for logs and Debug UI.
enum MangaDexError: Error, Equatable, Sendable {
    case rateLimited
    case notConnected
    case timedOut
    case requestFailed(statusCode: Int)
    case decodingFailed(debugDetail: String)
    case paginationLimitExceeded
    case unknown(debugDetail: String)
}
