//
//  PixabayObject.swift
//  ImageSearch
//
//  Created by a.drobot on 24.11.2024.
//

struct PixabayObject: Codable {
    let total: Int
    let hits: [PixabayHit]
}

struct PixabayHit: Codable {
    let id: Int
    let largeImageURL: String
    let user: String
    let type: String
    let tags: String
}
