//
//  MangaMapper.swift
//  ShinyMangaApp
//

import Foundation

enum MangaMapper {
    static func map(entity: MangaEntityDTO, coverStyle: CoverURLStyle) -> Manga {
        Manga(
            id: entity.id,
            title: resolvedTitle(from: entity.attributes),
            description: LocalizedStringMapping.preferredLocalizedString(
                entity.attributes.description,
                emptyFallback: nil
            ),
            status: entity.attributes.status,
            tags: resolvedTags(entity.attributes.tags),
            authors: names(in: entity.relationships, type: .author),
            artists: names(in: entity.relationships, type: .artist),
            coverURL: CoverURLBuilder.url(
                mangaID: entity.id,
                fileName: coverFileName(in: entity.relationships),
                style: coverStyle
            )
        )
    }

    static func map(list: MangaListDTO, coverStyle: CoverURLStyle = .listThumbnail) -> MangaListPage {
        MangaListPage(
            items: list.data.map { map(entity: $0, coverStyle: coverStyle) },
            limit: list.limit,
            offset: list.offset,
            total: list.total
        )
    }

    private static func resolvedTitle(from attributes: MangaAttributesDTO) -> String {
        if let titleEN = LocalizedStringMapping.preferredLocalizedString(
            ["en": attributes.title["en"] ?? ""],
            emptyFallback: nil
        ) {
            return titleEN
        }

        for alt in attributes.altTitles {
            if let altEN = LocalizedStringMapping.preferredLocalizedString(
                ["en": alt["en"] ?? ""],
                emptyFallback: nil
            ) {
                return altEN
            }
        }

        return LocalizedStringMapping.preferredLocalizedString(
            attributes.title,
            emptyFallback: "Untitled"
        ) ?? "Untitled"
    }

    private static func resolvedTags(_ tags: [TagDTO]) -> [String] {
        tags.compactMap { tag in
            LocalizedStringMapping.preferredLocalizedString(tag.attributes?.name, emptyFallback: nil)
        }
    }

    private static func names(in relationships: [RelationshipDTO], type: MangaDexResourceType) -> [String] {
        relationships.compactMap { relationship in
            guard relationship.type == type else { return nil }
            guard let name = relationship.attributes?.name,
                  name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
            else {
                return nil
            }
            return name
        }
    }

    private static func coverFileName(in relationships: [RelationshipDTO]) -> String? {
        relationships.first { $0.type == .coverArt }?.attributes?.fileName
    }
}
