//
//  CustomHeaderView.swift
//  ImageSearch
//
//  Created by a.drobot on 25.11.2024.
//
import UIKit

protocol CustomHeaderViewDelegate: AnyObject {
    func didSelectTag(_ tag: String)
}

class CustomHeaderView: UICollectionReusableView {
    weak var delegate: CustomHeaderViewDelegate?
    
    private let photoCountLabel = UILabel()
    private let tagsStackView = UIStackView()

    static let reuseIdentifier = "CustomHeaderView"
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCountView()
        setupRelatedImageView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCountView()
        setupRelatedImageView()
    }
    
    private func setupCountView() {
        photoCountLabel.text = "Free Images"
        photoCountLabel.textColor = .label
        photoCountLabel.font = UIFont(name: "OpenSansRoman-CondensedBold", size: 18)
        
        addSubview(photoCountLabel)
        photoCountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            photoCountLabel.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            photoCountLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16)
        ])
    }
    
    private func setupRelatedImageView() {
        let relatedLabel = UILabel()
        relatedLabel.text = "Related"
        relatedLabel.textColor = .lightGray
        relatedLabel.font = UIFont(name: "OpenSansRoman-CondensedSemiBold", size: 14)
        
        addSubview(relatedLabel)
        relatedLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            relatedLabel.leadingAnchor.constraint(equalTo: photoCountLabel.leadingAnchor),
            relatedLabel.topAnchor.constraint(equalTo: photoCountLabel.bottomAnchor, constant: 11),
            relatedLabel.widthAnchor.constraint(equalToConstant: 40)
        ])
        
        tagsStackView.translatesAutoresizingMaskIntoConstraints = false
        tagsStackView.axis = .horizontal
        tagsStackView.spacing = 8
        tagsStackView.distribution = .fillProportionally
        
        addSubview(tagsStackView)
        
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        addSubview(scrollView)
        
        scrollView.addSubview(tagsStackView)
        
        NSLayoutConstraint.activate([
            scrollView.centerYAnchor.constraint(equalTo: relatedLabel.centerYAnchor),
            scrollView.leadingAnchor.constraint(equalTo: relatedLabel.trailingAnchor, constant: 16),
            scrollView.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -16),
            scrollView.heightAnchor.constraint(equalToConstant: 26),
            
            tagsStackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            tagsStackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            tagsStackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            tagsStackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            tagsStackView.heightAnchor.constraint(equalTo: scrollView.heightAnchor)
        ])
    }
    
    func configureButtons(tags: [String]) {
        tagsStackView.arrangedSubviews.forEach { $0.removeFromSuperview()
        }
        
        for tag in tags {
            let button = UIButton(type: .system)
            
            var configuration = UIButton.Configuration.filled()
            let font = UIFont(name: "OpenSans-Regular", size: 14)
            configuration.attributedTitle = AttributedString(tag.capitalized, attributes: AttributeContainer([.font: font as Any]))
            configuration.baseBackgroundColor = UIColor(red: 226/255, green: 226/255, blue: 226/255, alpha: 1.0)
            configuration.baseForegroundColor = .black
            configuration.cornerStyle = .medium
            configuration.contentInsets = NSDirectionalEdgeInsets(top: 3, leading: 12, bottom: 3, trailing: 12)
            
            button.configuration = configuration
            
            button.addTarget(self, action: #selector(tagButtonTapped(_:)), for: .touchUpInside)
            
            button.layer.borderWidth = 1
            button.layer.borderColor = UIColor(red: 210/255, green: 210/255, blue: 210/255, alpha: 1).cgColor
            button.layer.cornerRadius = 3
            
            tagsStackView.addArrangedSubview(button)
        }
    }
    
    func configureCount(count: Int) {
        photoCountLabel.text = "\(count) Free Images"
    }
    
    @objc func tagButtonTapped(_ sender: UIButton) {
        guard let tagTitle = sender.titleLabel?.text else { return }
        delegate?.didSelectTag(tagTitle)
    }
}

@available(iOS 17, *)
#Preview {
    CustomHeaderView()
}
