//
//  PaginationGuard.swift
//  ShinyMangaApp
//

import Foundation

/// MangaDex collection window: `limit` at most 100, and `offset + limit` at most 10_000.
enum PaginationGuard {
    static let pageLimit = 20
    static let maxCollectionLimit = 100
    static let maxWindow = 10_000

    /// Whether `GET /manga` may be called with this `offset` and `limit`.
    static func canRequest(offset: Int, limit: Int) -> Bool {
        guard offset >= 0, (1...maxCollectionLimit).contains(limit) else { return false }
        let (sum, overflow) = offset.addingReportingOverflow(limit)
        return overflow == false && sum <= maxWindow
    }

    /// Whether another page exists after this one. An empty page is the end of the list.
    static func hasMore(offset: Int, pageCount: Int, total: Int) -> Bool {
        pageCount > 0 && offset + pageCount < total
    }

    /// Whether the next page can be requested. False when this page already reaches `total`,
    /// or when the next offset falls outside the MangaDex collection window.
    static func canLoadNext(offset: Int, pageCount: Int, total: Int, limit: Int = pageLimit) -> Bool {
        guard hasMore(offset: offset, pageCount: pageCount, total: total) else { return false }
        let (nextOffset, overflow) = offset.addingReportingOverflow(pageCount)
        guard overflow == false else { return false }
        return canRequest(offset: nextOffset, limit: limit)
    }
}
