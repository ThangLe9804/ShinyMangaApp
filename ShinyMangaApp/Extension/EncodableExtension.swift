//
//  EncodableExtension.swift
//  ShinyMangaApp
//
//  Created by Thang Le on 9/10/25.
//

import Foundation

extension Encodable {
    /// Flattens an `Encodable` value into MangaDex-style query items.
    /// Arrays become repeated `key[]` items; nested objects use `key[nested]=value`.
    func asQueryItems() throws -> [URLQueryItem] {
        let data = try JSONEncoder().encode(self)
        let json = try JSONSerialization.jsonObject(with: data, options: [])
        guard let dictionary = json as? [String: Any] else { return [] }

        return dictionary
            .sorted { $0.key < $1.key }
            .flatMap { key, value in
                Self.queryItems(name: key, value: value)
            }
    }

    private static func queryItems(name: String, value: Any) -> [URLQueryItem] {
        switch value {
        case is NSNull:
            return []
        case let dictionary as [String: Any]:
            return dictionary
                .sorted { $0.key < $1.key }
                .flatMap { nestedKey, nestedValue in
                    queryItems(name: "\(name)[\(nestedKey)]", value: nestedValue)
                }
        case let array as [Any]:
            let arrayName = name.hasSuffix("[]") ? name : "\(name)[]"
            return array.flatMap { element in
                queryItems(name: arrayName, value: element)
            }
        case let string as String:
            return [URLQueryItem(name: name, value: string)]
        case let number as NSNumber:
            // JSONSerialization bridges Bool and numbers to NSNumber.
            // Never cast NSNumber to Bool — `0 as? Bool` is `false`.
            if CFGetTypeID(number) == CFBooleanGetTypeID() {
                return [URLQueryItem(name: name, value: number.boolValue ? "true" : "false")]
            }
            return [URLQueryItem(name: name, value: number.stringValue)]
        case let value as CustomStringConvertible:
            return [URLQueryItem(name: name, value: value.description)]
        default:
            return []
        }
    }
}
