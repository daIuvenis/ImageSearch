//
//  PixabayConnector.swift
//  ImageSearch
//
//  Created by a.drobot on 24.11.2024.
//

import Foundation

class PixabayConnector {
    
    func getPixabayImages(
        for searchParameter: String = "",
        imageType: String = "photo",
        page: Int = 1,
        perPage: Int = 20
    ) async throws  -> PixabayObject {
        let apiKey = "42469198-585e33644964939d617fa5c88"
        
        guard let url = URL(string: "https://pixabay.com/api/?key=\(apiKey)&image_type=\(imageType)&page=\(page)&per_page=\(perPage)&q=\(searchParameter)&orientation=horizontal") else {
            throw PixabayErrors.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard response is HTTPURLResponse else {
            throw PixabayErrors.invalidResponse
        }
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
             
        do {
            let pixabayData = try decoder.decode(PixabayObject.self, from: data)
            return pixabayData
        } catch {
            print("Decoding error: \(error)")
            throw error
        }
            
    }
}

enum PixabayErrors: Error {
    case invalidResponse
    case invalidURL
}
