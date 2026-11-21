//
//  CoverURLBuilder.swift
//  ShinyMangaApp
//
//  Cover URLs follow MangaDex “Retrieving Covers”:
//  https://uploads.mangadex.org/covers/{mangaId}/{fileName}
//  List thumbnails suffix the full filename: `{fileName}.256.jpg`.
//

import Foundation

enum CoverURLStyle: Sendable {
    /// Search/list thumbnail: `{fileName}.256.jpg` (keeps the original extension).
    case listThumbnail
    /// Detail: original uploads file with no size suffix.
    case original
}

enum CoverURLBuilder {
    static let uploadsHost = "https://uploads.mangadex.org"

    static func url(mangaID: UUID, fileName: String?, style: CoverURLStyle) -> URL? {
        guard let fileName, fileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            return nil
        }

        let pathFileName: String
        switch style {
        case .listThumbnail:
            pathFileName = "\(fileName).256.jpg"
        case .original:
            pathFileName = fileName
        }

        return URL(string: "\(uploadsHost)/covers/\(mangaID.uuidString.lowercased())/\(pathFileName)")
    }
}
