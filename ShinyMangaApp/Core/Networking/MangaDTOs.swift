//
//  MangaDTOs.swift
//  ShinyMangaApp
//
//  Wire types for GET /manga and GET /manga/{id}. Field names follow the live
//  MangaDex collection/entity envelopes (`data`, `limit`, `offset`, `total`).
//  Attribute subsets match api.yaml MangaAttributes / Relationship / Tag / AuthorAttributes.
//  Envelope `result` / `response`, resource `type`, and `status` use OpenAPI-aligned enums.
//

import Foundation

/// Localized map (`en`, `ja-ro`, …) from OpenAPI `LocalizedString`.
typealias LocalizedStringDTO = [String: String]

/// MangaDex collection envelope (`GET /manga` list JSON). Same type for any list query.
struct MangaListDTO: Decodable, Sendable {
    let result: MangaAPIResult?
    let response: MangaResponseKind?
    let data: [MangaEntityDTO]
    let limit: Int
    let offset: Int
    let total: Int
}

/// MangaDex entity envelope (`GET /manga/{id}` JSON).
struct MangaResponseDTO: Decodable, Sendable {
    let result: MangaAPIResult?
    let response: MangaResponseKind?
    let data: MangaEntityDTO
}

/// Shared OpenAPI `Manga` resource (id, type, attributes, relationships). Used by both envelopes.
struct MangaEntityDTO: Decodable, Sendable {
    let id: UUID
    let type: MangaDexResourceType
    let attributes: MangaAttributesDTO
    let relationships: [RelationshipDTO]

    enum CodingKeys: String, CodingKey {
        case id, type, attributes, relationships
    }

    init(
        id: UUID,
        type: MangaDexResourceType,
        attributes: MangaAttributesDTO,
        relationships: [RelationshipDTO] = []
    ) {
        self.id = id
        self.type = type
        self.attributes = attributes
        self.relationships = relationships
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        type = try container.decode(MangaDexResourceType.self, forKey: .type)
        attributes = try container.decode(MangaAttributesDTO.self, forKey: .attributes)
        relationships = try container.decodeIfPresent([RelationshipDTO].self, forKey: .relationships) ?? []
    }
}

/// Subset of OpenAPI `MangaAttributes` used to build domain `Manga`. Extra API fields are ignored.
struct MangaAttributesDTO: Decodable, Sendable {
    let title: LocalizedStringDTO
    let altTitles: [LocalizedStringDTO]
    let description: LocalizedStringDTO?
    let status: MangaStatus?
    let tags: [TagDTO]

    enum CodingKeys: String, CodingKey {
        case title, altTitles, description, status, tags
    }

    init(
        title: LocalizedStringDTO = [:],
        altTitles: [LocalizedStringDTO] = [],
        description: LocalizedStringDTO? = nil,
        status: MangaStatus? = nil,
        tags: [TagDTO] = []
    ) {
        self.title = title
        self.altTitles = altTitles
        self.description = description
        self.status = status
        self.tags = tags
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decodeIfPresent(LocalizedStringDTO.self, forKey: .title) ?? [:]
        altTitles = try container.decodeIfPresent([LocalizedStringDTO].self, forKey: .altTitles) ?? []
        description = try container.decodeIfPresent(LocalizedStringDTO.self, forKey: .description)
        if let raw = try container.decodeIfPresent(String.self, forKey: .status) {
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            status = trimmed.isEmpty ? nil : MangaStatus(rawValue: trimmed.lowercased())
        } else {
            status = nil
        }
        tags = try container.decodeIfPresent([TagDTO].self, forKey: .tags) ?? []
    }
}

struct TagDTO: Decodable, Sendable {
    let id: UUID
    let attributes: TagAttributesDTO?
}

struct TagAttributesDTO: Decodable, Sendable {
    let name: LocalizedStringDTO
}

/// OpenAPI `Relationship`; `attributes` is an untyped object when expanded.
struct RelationshipDTO: Decodable, Sendable {
    let id: UUID
    let type: MangaDexResourceType
    let attributes: RelationshipAttributesDTO?
}

/// Flattened expansion fields: `fileName` (cover_art) and `name` (author/artist).
struct RelationshipAttributesDTO: Decodable, Sendable {
    let fileName: String?
    let name: String?
}
