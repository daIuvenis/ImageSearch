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
    
    var currentPage = 1
    let perPage = 20
    var isFetching = false
    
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
    
    func saveImageToGalleryFromURL(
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
