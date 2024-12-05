//
//  ImageCell.swift
//  ImageSearch
//
//  Created by a.drobot on 27.11.2024.
//

import UIKit

class ImageCell: UICollectionViewCell {
    let imageView = UIImageView()
    let shareButton = UIButton()
    
    var shareButtonAction: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupImageView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupImageView()
    }
    
    @objc private func shareButtonTapped() {
        shareButtonAction?()
    }
    
    private func setupImageView() {
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 5
        contentView.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        
        shareButton.layer.cornerRadius = 3
        var shareButtonConfiguration = UIButton.Configuration.filled()
        shareButtonConfiguration.image = UIImage(systemName: "square.and.arrow.up")
        shareButtonConfiguration.baseForegroundColor = UIColor(red: 67/255, green: 11/255, blue: 224/255, alpha: 1.0)
        shareButtonConfiguration.baseBackgroundColor = UIColor(red: 226/255, green: 226/255, blue: 226/255, alpha: 1.0)
        
        shareButton.configuration = shareButtonConfiguration
        shareButton.translatesAutoresizingMaskIntoConstraints = false
        
        shareButton.addTarget(self, action: #selector(shareButtonTapped), for: .touchUpInside)
        
        contentView.addSubview(shareButton)
        
        NSLayoutConstraint.activate([
            shareButton.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -16),
            shareButton.topAnchor.constraint(equalTo: imageView.topAnchor, constant: 16),
            shareButton.heightAnchor.constraint(equalToConstant: 32),
            shareButton.widthAnchor.constraint(equalToConstant: 32)
        ])
    }
}

@available(iOS 17, *)
#Preview {
    ImageCell()
}
