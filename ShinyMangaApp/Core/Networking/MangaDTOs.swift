//
//  MangaDTOs.swift
//  ShinyMangaApp
//
//  Wire types for GET /manga and GET /manga/{id}. Field names follow the live
//  MangaDex collection/entity envelopes (`data`, `limit`, `offset`, `total`).
//  Attribute subsets match api.yaml MangaAttributes / Relationship / Tag / AuthorAttributes.
//

import Foundation

/// Localized map (`en`, `ja-ro`, …) from OpenAPI `LocalizedString`.
typealias LocalizedStringDTO = [String: String]

/// MangaDex collection envelope (`GET /manga` list JSON). Same type for any list query.
struct MangaListDTO: Decodable, Sendable {
    let result: String?
    let response: String?
    let data: [MangaEntityDTO]
    let limit: Int
    let offset: Int
    let total: Int
}

/// MangaDex entity envelope (`GET /manga/{id}` JSON).
struct MangaResponseDTO: Decodable, Sendable {
    let result: String?
    let response: String?
    let data: MangaEntityDTO
}

/// Shared OpenAPI `Manga` resource (id, type, attributes, relationships). Used by both envelopes.
struct MangaEntityDTO: Decodable, Sendable {
    let id: UUID
    let type: String
    let attributes: MangaAttributesDTO
    let relationships: [RelationshipDTO]

    enum CodingKeys: String, CodingKey {
        case id, type, attributes, relationships
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        type = try container.decode(String.self, forKey: .type)
        attributes = try container.decode(MangaAttributesDTO.self, forKey: .attributes)
        relationships = try container.decodeIfPresent([RelationshipDTO].self, forKey: .relationships) ?? []
    }
}

/// Subset of OpenAPI `MangaAttributes` used to build domain `Manga`. Extra API fields are ignored.
struct MangaAttributesDTO: Decodable, Sendable {
    let title: LocalizedStringDTO
    let altTitles: [LocalizedStringDTO]
    let description: LocalizedStringDTO?
    let status: String?
    let tags: [TagDTO]

    enum CodingKeys: String, CodingKey {
        case title, altTitles, description, status, tags
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decodeIfPresent(LocalizedStringDTO.self, forKey: .title) ?? [:]
        altTitles = try container.decodeIfPresent([LocalizedStringDTO].self, forKey: .altTitles) ?? []
        description = try container.decodeIfPresent(LocalizedStringDTO.self, forKey: .description)
        status = try container.decodeIfPresent(String.self, forKey: .status)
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
    let type: String
    let attributes: RelationshipAttributesDTO?
}

/// Flattened expansion fields: `fileName` (cover_art) and `name` (author/artist).
struct RelationshipAttributesDTO: Decodable, Sendable {
    let fileName: String?
    let name: String?
}
