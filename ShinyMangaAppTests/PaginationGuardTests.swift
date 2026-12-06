//
//  PaginationGuardTests.swift
//  ShinyMangaAppTests
//

import Testing
@testable import ShinyMangaApp

struct PaginationGuardTests {
    @Test func allowsTheFirstPageAndTheLastLegalWindow() {
        #expect(PaginationGuard.canRequest(offset: 0, limit: 20))
        #expect(PaginationGuard.canRequest(offset: 9980, limit: 20))
    }

    @Test func rejectsAWindowPastTheCap() {
        #expect(PaginationGuard.canRequest(offset: 9981, limit: 20) == false)
    }

    @Test func rejectsANonPositiveLimitAndALimitAboveTheCollectionCap() {
        #expect(PaginationGuard.canRequest(offset: 0, limit: 0) == false)
        #expect(PaginationGuard.canRequest(offset: 0, limit: 101) == false)
    }

    @Test func rejectsANegativeOffset() {
        #expect(PaginationGuard.canRequest(offset: -1, limit: 20) == false)
    }

    @Test func hasMoreWhenAFullPageSitsUnderTheTotal() {
        #expect(PaginationGuard.hasMore(offset: 0, pageCount: 20, total: 100))
    }

    @Test func hasNoMoreForAShortPageOrAnEmptyPage() {
        #expect(PaginationGuard.hasMore(offset: 40, pageCount: 5, total: 45) == false)
        #expect(PaginationGuard.hasMore(offset: 0, pageCount: 0, total: 10) == false)
    }

    @Test func canLoadNextWhenTheFollowingWindowIsLegal() {
        #expect(PaginationGuard.canLoadNext(offset: 0, pageCount: 20, total: 100))
        #expect(PaginationGuard.canLoadNext(offset: 9960, pageCount: 20, total: 50_000))
    }

    @Test func cannotLoadNextWhenThePageIsExhaustedOrTheNextWindowIsIllegal() {
        #expect(PaginationGuard.canLoadNext(offset: 40, pageCount: 5, total: 45) == false)
        #expect(PaginationGuard.canLoadNext(offset: 0, pageCount: 0, total: 10) == false)
        #expect(PaginationGuard.hasMore(offset: 9980, pageCount: 20, total: 50_000))
        #expect(PaginationGuard.canLoadNext(offset: 9980, pageCount: 20, total: 50_000) == false)
    }
}
