//
//  ImageLoader.swift
//  ImageSearch
//
//  Created by a.drobot on 26.11.2024.
//

import UIKit
import Kingfisher

enum PixabayRequestQueryKeys: String {
    case page
    case perPage = "per_page"
    case imageType = "image_type"
    case orientation
    case query
}

class ImageLoader: NSObject {
    
    private var currentPage = 1
    private let perPage = 20
    private var isFetching = false
    
    private var onFinish: ((Result<Void, Error>) -> Void)?
    
    func loadImage(from url: URL, completion: @escaping (UIImage?) -> Void) {
        let resource = KF.ImageResource(downloadURL: url)
        KingfisherManager.shared.retrieveImage(with: resource) { result in
            switch result {
            case .success(let value):
                completion(value.image)
            case .failure(let error):
                print("Failed downloading image from URL: \(error.localizedDescription)")
                completion(nil)
            }
        }
    }
    
    func fetchImages(
            query: String,
            imageType: String,
            onCompletion: @escaping (Result<[PixabayHit], Error>) -> Void
    ) {
        guard !isFetching else { return }
        isFetching = true
        let queryParams: [PixabayRequestQueryKeys: String] = [
            .query: query,
            .imageType: imageType,
            .page: String(currentPage),
            .perPage: String(perPage)
        ]
        
        let baseURL = "https://pixabay.com/api/"
        var urlComponents = URLComponents(string: baseURL)!
        urlComponents.queryItems = queryParams.map { key, value in
            URLQueryItem(name: key.rawValue, value: value)
        }
        
        guard let url = urlComponents.url else {
            onCompletion(
                .failure(
                    NSError(
                        domain: "",
                        code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Failed to create URL."]
                    )
                )
            )
            return
        }
        
        URLSession.shared.dataTask(with: url) {
            [weak self] data,
            response,
            error in
            guard let self = self else { return }
            
            defer {
                self.isFetching = false
            }
            
            if let error = error {
                onCompletion(.failure(error))
                return
            }
            
            guard let data = data else {
                onCompletion(
                    .failure(
                        NSError(
                            domain: "",
                            code: -1,
                            userInfo: [NSLocalizedDescriptionKey: "No data received."]
                        )
                    )
                )
                return
            }
            
            do {
                let pixabayResponse = try JSONDecoder().decode(PixabayObject.self, from: data)
                self.currentPage += 1
                onCompletion(.success(pixabayResponse.hits))
            } catch {
                onCompletion(.failure(error))
            }
        }.resume()
    }
    
    func saveImageToGallery(
        from url: URL,
        onStart: @escaping () -> Void,
        onFinish: @escaping (Result<Void, Error>) -> Void
    ) {
        onStart()
        
        loadImage(from: url) { [weak self] image in
            guard let self = self else {
                onFinish(
                    .failure(
                        NSError(
                            domain: "",
                            code: -1,
                            userInfo: [NSLocalizedDescriptionKey: "Self is deallocated."]
                        )
                    )
                )
                return
            }
            
            guard let image = image else {
                onFinish(
                    .failure(
                        NSError(
                            domain: "",
                            code: -1,
                            userInfo: [NSLocalizedDescriptionKey: "Failed to download image from URL."]
                        )
                    )
                )
                return
            }
            
            DispatchQueue.main.async {
                UIImageWriteToSavedPhotosAlbum(
                    image,
                    self,
                    #selector(
                        self.image(
                            _:didFinishSavingWithError:contextInfo:
                        )
                    ),
                    nil
                )
            }
            
            self.onFinish = onFinish
        }
    }

    @objc private func image(
        _ image: UIImage,
        didFinishSavingWithError error: Error?,
        contextInfo: UnsafeRawPointer?
    ) {
        if let error = error {
            self.onFinish?(.failure(error))
        } else {
            self.onFinish?(.success(()))
        }
    }
}
