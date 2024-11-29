//
//  SearchViewController.swift
//  ImageSearch
//
//  Created by a.drobot on 24.11.2024.
//

import UIKit
import Kingfisher

class SearchViewController: UIViewController {
    
    var searchQuery: String?
    var searchType: String?
    var pixabayResponse: PixabayObject?
    
    private var relatedTags: [String]?
    
    private let searchView = SearchUIView()
    private let photoCounterLabel = UILabel()
    private var layout: UICollectionViewFlowLayout!
    private var collectionView: UICollectionView!
    
    private let pixabayConnector = PixabayConnector()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        Task {
            await getPixabayResponse(for: searchQuery?.lowercased() ?? "")
        }
        
        setupLayout()
        setupHeaderView()
        setupCollectionView()
        
    }
    
    func shareButtonTapped(for image: String) {
        let activityViewController = UIActivityViewController(activityItems: [ image ], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view
        
        activityViewController.excludedActivityTypes = [
            UIActivity.ActivityType.message,
            UIActivity.ActivityType.mail
        ]
        
        self.present(activityViewController, animated: true, completion: nil)
    }
    
    private func setupLayout() {
        layout = UICollectionViewFlowLayout()
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        
        collectionView.register(CustomHeaderView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: CustomHeaderView.reuseIdentifier)
    }
    
    private func setupCollectionView() {
        layout.itemSize = CGSize(width: view.frame.width, height: 208)
        layout.minimumLineSpacing = 16
        
        layout.headerReferenceSize = CGSize(width: view.frame.width, height: 100)
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = UIColor(ciColor: CIColor(red: 246/255, green: 246/255, blue: 246/255, alpha: 1))
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(ImageCell.self, forCellWithReuseIdentifier: "ImageCell")
        view.addSubview(collectionView)
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: searchView.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
    }
    
    private func setupHeaderView() {
        searchView.delegate = self
        view.addSubview(searchView)
        searchView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            searchView.topAnchor.constraint(equalTo: view.topAnchor),
            searchView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            searchView.heightAnchor.constraint(equalToConstant: 133)
        ])

    }
    
    private func getPixabayResponse(for query: String) async {
        do {
            pixabayResponse = try await pixabayConnector.getPixabayImages(for: query)
            DispatchQueue.main.async {
                self.relatedTags = Array(self.getAllRelatedTags())
                self.view.subviews.compactMap { $0 as? UICollectionView }.forEach { $0.reloadData() }
            }
        } catch {
            print(error.localizedDescription)
        }
    }
    
    private func getAllRelatedTags() -> Set<String> {
        guard let hits = pixabayResponse?.hits else { return [] }
        let allTags = hits.flatMap { $0.tags.components(separatedBy: ", ") }
        return Set(allTags)
    }
    
}

extension SearchViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return pixabayResponse?.hits.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        guard let pixabayImage = pixabayResponse?.hits[indexPath.item].largeImageURL else {
            return UICollectionViewCell()
        }
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ImageCell", for: indexPath) as! ImageCell
        
        cell.imageView.image = nil
        
        if let url = URL(string: pixabayImage) {
            cell.imageView.kf.setImage(with: url, placeholder: UIImage(named: "placeholder"), options: [
                .transition(.fade(0.2)),
                .cacheOriginalImage
            ])
        }
        
        cell.shareButtonAction = { [weak self] in
            guard let self = self else { return }
            self.shareButtonTapped(for: String(pixabayImage))
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        let selectedImage = pixabayResponse?.hits[indexPath.row]
        
        let imageVC = ImageViewController()
        imageVC.selectedImage = selectedImage
        imageVC.modalPresentationStyle = .fullScreen
        
        present(imageVC, animated: true)
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader else {
            fatalError("Unexpected element kind")
        }
        
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: CustomHeaderView.reuseIdentifier, for: indexPath) as! CustomHeaderView
        header.delegate = self
        header.configureButtons(tags: Array(relatedTags ?? [""]))
        header.configureCount(count: pixabayResponse?.total ?? 0)
        return header
    }
    
}

extension SearchViewController: SearchUIViewDelegate {
    func goToMainPageButtonTapped() {
        let mainVC = MainViewController()
        mainVC.modalPresentationStyle = .fullScreen
        
        present(mainVC, animated: true, completion: nil)
    }
    
    func filterButtonTapped() {
        print("filter")
    }
    
    func searchQueryDidChange(_ query: String) {
        Task {
            await getPixabayResponse(for: query.lowercased())
        }
    }
}

extension SearchViewController: CustomHeaderViewDelegate {
    
    func didSelectTag(_ tag: String) {
        Task {
            await getPixabayResponse(for: tag)
        }
    }
}

#Preview {
    SearchViewController()
}
