//
//  TagOverflow.swift
//  ShinyMangaApp
//

import Foundation

struct TagOverflow: Equatable, Sendable {
    let visible: [String]
    let remainderCount: Int

    var overflowText: String? {
        guard remainderCount > 0 else { return nil }
        return "and \(remainderCount) more"
    }
}

enum TagOverflowFormatting {
    static func visibleTags(_ tags: [String], limit: Int = 8) -> TagOverflow {
        let visible = Array(tags.prefix(limit))
        let remainder = max(0, tags.count - visible.count)
        return TagOverflow(visible: visible, remainderCount: remainder)
    }
}
