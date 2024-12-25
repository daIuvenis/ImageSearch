//
//  ImageViewController.swift
//  ImageSearch
//
//  Created by a.drobot on 26.11.2024.
//

import UIKit
import Kingfisher
import TOCropViewController

class ImageViewController: UIViewController {
    
    var selectedImage: PixabayHit?
    var onCloseAll: (() -> Void)?
    
    private let searchView = SearchUIView()
    private let imageView = UIImageView()
    private let imageDescriptionView = UIView()
    private let mainStackView = UIStackView()
    private let downloadButton = UIButton()
    private let zoomButton = UIButton()
    private let croppButton = UIButton()
    private let scrollView = UIScrollView()
    private var relatedCollectionView: UICollectionView!
        
    private let pixabayConnector = PixabayConnector()
    private let imageLoader = ImageLoader()
    
    private var relatedHits: [PixabayHit] = []
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupHeader()
        setupImageView()
        setupZoomButton()
        setupCroppButton()
        setupImageDecription()
        setupRelatedCollectionView()
        setupRelatedImages()
    }
    
    @objc func shareButtonTapped() {
        let activityViewController = UIActivityViewController(activityItems: [ self.selectedImage?.largeImageURL ?? "" ], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view
        
        activityViewController.excludedActivityTypes = [
            UIActivity.ActivityType.message,
            UIActivity.ActivityType.mail
        ]
        
        self.present(activityViewController, animated: true, completion: nil)
    }
    
    @objc func downloadButtonTapped() {
        if let url = URL(string: self.selectedImage?.largeImageURL ?? "") {
            self.imageLoader.saveImageToGalleryFromURL(
                from: url,
                onStart: { [weak self] in
                    guard let self = self else { return }
                    self.downloadButton.configuration?.showsActivityIndicator = true
                },
                onFinish: { [weak self] _ in
                    guard let self = self else { return }
                    self.downloadButton.configuration?.showsActivityIndicator = false
                    
                    let downloadNotification = UIAlertController(title: "Success!", message: "Photo was saved to the Galerey", preferredStyle: .alert)
                    downloadNotification.addAction(UIAlertAction(title: "Ok", style: .default, handler: nil))
                    self.present(downloadNotification, animated: true, completion: nil)
                }
            )
        }
    }
    
    @objc func zoomButtonTapped() {
        let newZoomScale = scrollView.zoomScale != 10.0 ? scrollView.zoomScale + 1.0 : scrollView.minimumZoomScale
        scrollView.setZoomScale(newZoomScale, animated: true)
    }
    
    @objc func croppButtonTapped() {
        let childVC = TOCropViewController(view: searchView, image: imageView.image!)!
        addChild(childVC)
        
        self.view.addSubview(childVC.view)
        childVC.view.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            childVC.view.topAnchor.constraint(equalTo: self.view.topAnchor),
            childVC.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            childVC.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            childVC.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
        ])
        
        childVC.didMove(toParent: self)
    }
    
    private func setupHeader() {
        searchView.delegate = self
        searchView.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground
        
        view.addSubview(searchView)
        
        NSLayoutConstraint.activate([
            searchView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            searchView.topAnchor.constraint(equalTo: view.topAnchor),
            searchView.heightAnchor.constraint(equalToConstant: 132)
        ])
    }
    
    private func setupImageView() {
        scrollView.delegate = self
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.delegate = self
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 10.0
        scrollView.backgroundColor = .systemGray5
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: searchView.bottomAnchor, constant: 12),
            scrollView.heightAnchor.constraint(equalToConstant: 220)
            
        ])
        
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        scrollView.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            imageView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            imageView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            imageView.heightAnchor.constraint(equalTo: scrollView.heightAnchor)
        ])
        
        if let urlString = selectedImage?.largeImageURL, let url = URL(string: urlString) {
            imageView.kf.setImage(with: url, placeholder: UIImage(named: "placeholder"), options: [
                .transition(.fade(0.2)),
                .cacheOriginalImage
            ])
        }
    }
    
    private func setupZoomButton() {
        zoomButton.translatesAutoresizingMaskIntoConstraints = false
        var zoomButtonConfiguration = UIButton.Configuration.filled()
        zoomButtonConfiguration.image = UIImage(systemName: "plus.magnifyingglass")
        zoomButtonConfiguration.baseBackgroundColor = UIColor(red: 226/255, green: 226/255, blue: 226/255, alpha: 1.0)
        zoomButtonConfiguration.baseForegroundColor = UIColor(red: 67/255, green: 11/255, blue: 224/255, alpha: 1.0)
        
        
        zoomButton.configuration = zoomButtonConfiguration
        
        zoomButton.layer.cornerRadius = 3
        zoomButton.addTarget(self, action: #selector(zoomButtonTapped), for: .touchUpInside)
        
        view.addSubview(zoomButton)
        
        NSLayoutConstraint.activate([
            zoomButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            zoomButton.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -16),
            zoomButton.heightAnchor.constraint(equalToConstant: 32),
            zoomButton.widthAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    private func setupCroppButton() {
        croppButton.layer.cornerRadius = 3
        croppButton.addTarget(self, action: #selector(croppButtonTapped), for: .touchUpInside)
        croppButton.translatesAutoresizingMaskIntoConstraints = false
        
        var cropButtonConfiguration = UIButton.Configuration.filled()
        cropButtonConfiguration.image = UIImage(systemName: "pencil.tip.crop.circle.fill")
        cropButtonConfiguration.baseBackgroundColor = UIColor(red: 226/255, green: 226/255, blue: 226/255, alpha: 1.0)
        cropButtonConfiguration.baseForegroundColor = UIColor(red: 67/255, green: 11/255, blue: 224/255, alpha: 1.0)
        
        croppButton.configuration = cropButtonConfiguration
        
        view.addSubview(croppButton)
        
        NSLayoutConstraint.activate([
            croppButton.trailingAnchor.constraint(equalTo: zoomButton.trailingAnchor),
            croppButton.bottomAnchor.constraint(equalTo: zoomButton.topAnchor, constant: -16),
            
            croppButton.heightAnchor.constraint(equalToConstant: 32),
            croppButton.widthAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    private func setupImageDecription() {
        imageDescriptionView.backgroundColor = .white
        imageDescriptionView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(imageDescriptionView)
        
        NSLayoutConstraint.activate([
            imageDescriptionView.topAnchor.constraint(equalTo: scrollView.bottomAnchor),
            imageDescriptionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageDescriptionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageDescriptionView.heightAnchor.constraint(equalToConstant: 187)
        ])
        
        mainStackView.axis = .horizontal
        mainStackView.distribution = .equalSpacing
        mainStackView.spacing = 53
        mainStackView.translatesAutoresizingMaskIntoConstraints = false
        
        imageDescriptionView.addSubview(mainStackView)
        
        NSLayoutConstraint.activate([
            mainStackView.leadingAnchor.constraint(equalTo: imageDescriptionView.leadingAnchor, constant: 16),
            mainStackView.trailingAnchor.constraint(equalTo: imageDescriptionView.trailingAnchor, constant: -16),
            mainStackView.topAnchor.constraint(equalTo: imageDescriptionView.topAnchor, constant: 16)
        ])
        
        setupRuleStackView()
        setupShareDescripttionStackView()
        setupDownloadButton()
    }
    
    private func setupRuleStackView() {
        let rulesStackView = UIStackView()
        rulesStackView.axis = .vertical
        rulesStackView.alignment = .leading
        rulesStackView.distribution = .fill
        rulesStackView.spacing = 6
        rulesStackView.translatesAutoresizingMaskIntoConstraints = false
        
        mainStackView.addArrangedSubview(rulesStackView)
        
        
        let appLicenseLabel = UILabel()
        appLicenseLabel.text = "App License"
        appLicenseLabel.textColor = UIColor(red: 67/255, green: 11/255, blue: 224/255, alpha: 1.0)
        appLicenseLabel.font = UIFont(name: "OpenSansRoman-Light", size: 14)
        appLicenseLabel.textAlignment = .left
        appLicenseLabel.translatesAutoresizingMaskIntoConstraints = false
        
        rulesStackView.addArrangedSubview(appLicenseLabel)
        
        let ruleLabel = UILabel()
        ruleLabel.numberOfLines = 0
        ruleLabel.text = "Free for commercial use\nNo attribution required"
        ruleLabel.textColor = UIColor(red: 116/255, green: 116/255, blue: 116/255, alpha: 1.0)
        ruleLabel.font = UIFont(name: "OpenSansRoman-Light", size: 14)
        ruleLabel.textAlignment = .left
        ruleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        rulesStackView.addArrangedSubview(ruleLabel)
    }
    
    private func setupShareDescripttionStackView() {
        let shareDescriptionStackView = UIStackView()
        shareDescriptionStackView.axis = .vertical
        shareDescriptionStackView.spacing = 15
        shareDescriptionStackView.alignment = .leading
        shareDescriptionStackView.translatesAutoresizingMaskIntoConstraints = false
        
        mainStackView.addArrangedSubview(shareDescriptionStackView)
        
        let shareDescriptionLabel = UILabel()
        shareDescriptionLabel.text = "Photo in .JPG format"
        shareDescriptionLabel.textColor = UIColor(red: 45/255, green: 45/255, blue: 45/255, alpha: 1.0)
        shareDescriptionLabel.font = UIFont(name: "OpenSans-Regular", size: 14)
        shareDescriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        shareDescriptionStackView.addArrangedSubview(shareDescriptionLabel)
        
        let shareButton = UIButton()
        shareButton.layer.cornerRadius = 3
        shareButton.layer.borderWidth = 1
        shareButton.layer.borderColor = UIColor(red: 67/255, green: 11/255, blue: 224/255, alpha: 1.0).cgColor
        shareButton.addTarget(self, action: #selector(shareButtonTapped), for: .touchUpInside)
        shareButton.translatesAutoresizingMaskIntoConstraints = false
        
        var shareConfiguration = UIButton.Configuration.filled()
        let font = UIFont(name: "OpenSans-Regular", size: 14)
        shareConfiguration.attributedTitle = AttributedString("Share", attributes: AttributeContainer([.font: font as Any]))
        shareConfiguration.image = UIImage(systemName: "square.and.arrow.up")
        shareConfiguration.imagePadding = CGFloat(8)
        shareConfiguration.baseBackgroundColor = .white
        shareConfiguration.baseForegroundColor = UIColor(red: 46/255, green: 46/255, blue: 46/255, alpha: 1.0)
        shareConfiguration.preferredSymbolConfigurationForImage = .init(pointSize: 12)
        
        shareButton.configuration = shareConfiguration
        
        shareDescriptionStackView.addArrangedSubview(shareButton)
        
        NSLayoutConstraint.activate([
            shareButton.widthAnchor.constraint(equalToConstant: 124),
            shareButton.heightAnchor.constraint(equalToConstant: 32),
        ])
    }
    
    private func setupDownloadButton() {
        downloadButton.layer.cornerRadius = 5
        downloadButton.addTarget(self, action: #selector(downloadButtonTapped), for: .touchUpInside)
        downloadButton.translatesAutoresizingMaskIntoConstraints = false
        
        var downloadConfiguration = UIButton.Configuration.filled()
        let font = UIFont(name: "OpenSansRoman-CondensedBold", size: 18)
        downloadConfiguration.attributedTitle = AttributedString("Download", attributes: AttributeContainer([.font: font as Any]))
        downloadConfiguration.image = UIImage(systemName: "platter.filled.bottom.and.arrow.down.iphone")
        downloadConfiguration.imagePadding = CGFloat(8)
        downloadConfiguration.baseBackgroundColor = UIColor(red: 67/255, green: 11/255, blue: 224/255, alpha: 1.0)
        downloadConfiguration.baseForegroundColor = .white
        
        
        downloadButton.configuration = downloadConfiguration
        
        imageDescriptionView.addSubview(downloadButton)
        
        NSLayoutConstraint.activate([
            downloadButton.leadingAnchor.constraint(equalTo: imageDescriptionView.leadingAnchor, constant: 16),
            downloadButton.trailingAnchor.constraint(equalTo: imageDescriptionView.trailingAnchor, constant: -16),
            downloadButton.topAnchor.constraint(equalTo: mainStackView.bottomAnchor, constant: 24),
            downloadButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }
    
    private func setupRelatedCollectionView() {
        let layout = UICollectionViewFlowLayout()
        relatedCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        
        let width = (view.bounds.width - 10) / 2
        let height: CGFloat = 112
        layout.itemSize = CGSize(width: width, height: height)
        
        relatedCollectionView.translatesAutoresizingMaskIntoConstraints = false
        relatedCollectionView.backgroundColor = UIColor(ciColor: CIColor(red: 246/255, green: 246/255, blue: 246/255, alpha: 1))
        relatedCollectionView.dataSource = self
        relatedCollectionView.delegate = self
        relatedCollectionView.register(RelatedImageCell.self, forCellWithReuseIdentifier: "RelatedImageCell")
        
        view.addSubview(relatedCollectionView)
        
        NSLayoutConstraint.activate([
            relatedCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            relatedCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            relatedCollectionView.topAnchor.constraint(equalTo: imageDescriptionView.bottomAnchor),
            relatedCollectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func fetchRelatedImagesIfNeeded(reset: Bool = false) async {
        if imageLoader.isFetching { return }
        imageLoader.isFetching = true
        
        defer {
            imageLoader.isFetching = false
        }
        
        if reset {
            imageLoader.currentPage = 1
            relatedHits.removeAll()
            relatedCollectionView.reloadData()
        }
        guard let query = selectedImage?.tags else {
            return
        }
        
        do {
            let newResults = try await pixabayConnector.getPixabayImages(
                for: query,
                page: imageLoader.currentPage,
                perPage: imageLoader.perPage
            )
            
            imageLoader.currentPage += 1
            
            DispatchQueue.main.async {
                self.relatedHits.append(contentsOf: newResults.hits)
                self.relatedCollectionView.reloadData()
            }
        } catch {
            print(error.localizedDescription)
        }
    }
    
    private func setupRelatedImages() {
        Task {
            await fetchRelatedImagesIfNeeded()
        }
    }
    
}

extension ImageViewController: SearchUIViewDelegate {
    func goToMainPageButtonTapped() {
        let mainVC = MainViewController()
        mainVC.modalPresentationStyle = .fullScreen
        onCloseAll?()
        
        present(mainVC, animated: true, completion: nil)
    }
    
    func filterButtonTapped() {
        print("filter")
    }
    
    func searchQueryDidChange(_ query: String) {
        let searchVC = SearchViewController()
        searchVC.modalPresentationStyle = .fullScreen
        searchVC.searchQuery = query
        
        present(searchVC, animated: true, completion: nil)
    }
}

extension ImageViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return relatedHits.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "RelatedImageCell", for: indexPath) as! RelatedImageCell
        
        let imageUrlString = relatedHits[indexPath.row].largeImageURL
        cell.imageView.image = nil
        
        if let url = URL(string: imageUrlString) {
            cell.imageView.kf.setImage(with: url, placeholder: UIImage(named: "placeholder"), options: [
                .transition(.fade(0.2)),
                .cacheOriginalImage
            ])
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedImage = relatedHits[indexPath.row]
        setupImageView()
        setupZoomButton()
        Task {
            await fetchRelatedImagesIfNeeded(reset: true)
        }
    }
    
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.size.height
        
        if offsetY > contentHeight - height * 2 {
            Task {
                await fetchRelatedImagesIfNeeded()
            }
        }
    }
    
}

@available(iOS 17, *)
#Preview {
    ImageViewController()
}
