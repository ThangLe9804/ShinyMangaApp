//
//  LocalizedStringMapping.swift
//  ShinyMangaApp
//

import Foundation

enum LocalizedStringMapping {
    /// Prefers the value for `language`, then the first non-empty value in the map.
    ///
    /// - Parameter language: MangaDex / BCP 47 locale key (e.g. `en`, `ja-ro`, `pt-br`). Default `en`.
    /// Dictionary iteration order is not stable; fallback tests should use a single remaining key.
    static func preferredLocalizedString(
        _ map: LocalizedStringDTO?,
        preferring language: String = "en",
        emptyFallback: String? = nil
    ) -> String? {
        guard let map else { return emptyFallback }

        if let preferred = nonEmptyValue(map[language]) {
            return preferred
        }

        for value in map.values {
            if let candidate = nonEmptyValue(value) {
                return candidate
            }
        }

        return emptyFallback
    }

    private static func nonEmptyValue(_ value: String?) -> String? {
        guard let value, value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            return nil
        }
        return value
    }
}
