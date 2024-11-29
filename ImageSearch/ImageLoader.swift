//
//  ImageLoader.swift
//  ImageSearch
//
//  Created by a.drobot on 26.11.2024.
//

import UIKit
import Kingfisher

class ImageLoader: NSObject {
    
    private var onFinish: (() -> Void)?
    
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
    
    func saveImageToGallery(
        from url: URL,
        onStart: @escaping () -> Void,
        onFinish: @escaping () -> Void
    ) {
        
        self.onFinish = onFinish
        onStart()
        
        loadImage(from: url) { [weak self] image in
            guard let self = self, let image = image else {
                print("Failed to download from URL")
                self?.onFinish?()
                return
            }
            
            DispatchQueue.main.async {
                UIImageWriteToSavedPhotosAlbum(
                    image,
                    self,
                    #selector(
                        self.image(_:didFinishSavingWithError:contextInfo:)
                    ),
                    nil
                )
            }
        }
    }
    
    @objc func image(
        _ image: UIImage,
        didFinishSavingWithError error: Error?,
        contextInfo: UnsafeRawPointer
    ) {
        if let error = error {
            print("Failed to save image: \(error.localizedDescription)")
        }
        
        self.onFinish?()
    }
}
