//
//  ViewController.swift
//  ImageSearch
//
//  Created by a.drobot on 24.11.2024.
//

import UIKit

final class MainViewController: UIViewController {
    
    private let searchView = UIView()
    private let searchTextField = UITextField()
    private let searchDropdownButton = UIButton()
    private let searchButton = UIButton()
    
    private var selectedImageType: ImageType = .all
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupMainBackgroundImage()
        setupHeaderLabel()
        setupSearchTextField()
        setupGesture()
        setupSearchButton()
        setpupPolicy()
        setupDelegates()
        setupGoToCroppButton()

    }
    
    @objc func searchButtonTapped() {
        let searchVC = SearchViewController()
        searchVC.modalPresentationStyle = .fullScreen
        searchVC.searchQuery = searchTextField.text
        
        if let attributedTitle = searchDropdownButton.configuration?.attributedTitle {
            let titleString = String(attributedTitle.characters)
            if let imageType = ImageType(rawValue: titleString.lowercased()) {
                searchVC.searchType = imageType
            } else {
                searchVC.searchType = .all
            }
        } else {
            searchVC.searchType = .all
        }
        searchVC.onCloseAll = { [weak self] in
            self?.dismiss(animated: true)
        }
        
        present(searchVC, animated: true, completion: nil)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc func goToCroppButtonTapped() {
        CroppViewController.presentIfAuthorized(from: self)
    }
    
    
    private func setupSearchTextField() {
        searchView.backgroundColor = .white
        searchView.layer.cornerRadius = 4
        searchView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(searchView)
        
        let searchImageIcon = UIImageView()
        searchImageIcon.translatesAutoresizingMaskIntoConstraints = false
        searchImageIcon.image = UIImage(systemName: "magnifyingglass")
        searchImageIcon.tintColor = .gray
        
        searchView.addSubview(searchImageIcon)
        
        searchTextField.placeholder = "Search images, vectors and more"
        searchTextField.font = UIFont.systemFont(ofSize: 14)
        searchTextField.autocorrectionType = .no
        
        searchTextField.translatesAutoresizingMaskIntoConstraints = false
        
        searchView.addSubview(searchTextField)
        
        let divider = UIView()
        divider.backgroundColor = .lightGray
        divider.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            divider.widthAnchor.constraint(equalToConstant: 1),
            divider.heightAnchor.constraint(equalToConstant: 20)
        ])
        
        searchView.addSubview(divider)
        
        searchDropdownButton.setTitleColor(.black, for: .normal)
        
        searchDropdownButton.translatesAutoresizingMaskIntoConstraints = false
        
        let dropdownMenu = UIMenu(
            children: ImageType.allCases.map { imageType in
                UIAction(title: imageType.title, handler: { _ in
                    self.updateButtonTitle(with: imageType.title)
                    self.selectedImageType = imageType
                })
            })
        
        searchDropdownButton.menu = dropdownMenu
        searchDropdownButton.showsMenuAsPrimaryAction = true
        
        var buttonConfiguration = UIButton.Configuration.plain()
        buttonConfiguration.image = UIImage(systemName: "chevron.down")
        buttonConfiguration.imagePlacement = .trailing
        buttonConfiguration.baseBackgroundColor = .clear
        buttonConfiguration.baseForegroundColor = .gray
        
        let font = UIFont.systemFont(ofSize: 14)
        
        buttonConfiguration.attributedTitle = AttributedString("All", attributes: AttributeContainer([.font: font]))
        
        
        searchDropdownButton.configuration = buttonConfiguration
        
        searchDropdownButton.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        
        searchView.addSubview(searchDropdownButton)
        
        NSLayoutConstraint.activate([
            searchView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            searchView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchView.heightAnchor.constraint(equalToConstant: 52),
            
            searchImageIcon.leadingAnchor.constraint(equalTo: searchView.leadingAnchor, constant: 8),
            searchImageIcon.centerYAnchor.constraint(equalTo: searchView.centerYAnchor),
            searchImageIcon.heightAnchor.constraint(equalToConstant: 24),
            searchImageIcon.widthAnchor.constraint(equalToConstant: 24),
            
            searchTextField.leadingAnchor.constraint(equalTo: searchImageIcon.trailingAnchor, constant: 8),
            searchTextField.centerYAnchor.constraint(equalTo: searchView.centerYAnchor),
            searchTextField.trailingAnchor.constraint(equalTo: searchView.trailingAnchor, constant: -110),
            
            divider.leadingAnchor.constraint(equalTo: searchTextField.trailingAnchor, constant: 11),
            divider.centerYAnchor.constraint(equalTo: searchView.centerYAnchor),
            
            searchDropdownButton.leadingAnchor.constraint(equalTo: divider.trailingAnchor),
            searchDropdownButton.trailingAnchor.constraint(equalTo: searchView.trailingAnchor),
            searchDropdownButton.centerYAnchor.constraint(equalTo: searchView.centerYAnchor)
            
        ])
    }
    
    private func setupGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func updateButtonTitle(with title: String) {
        guard var configuration = searchDropdownButton.configuration else { return }
        
        let font = UIFont.systemFont(ofSize: 14)
        let attributedTitle = AttributedString(title, attributes: AttributeContainer([.font: font]))
        configuration.attributedTitle = attributedTitle
        configuration.titleLineBreakMode = .byTruncatingTail
        
        searchDropdownButton.configuration = configuration
    }
    
    private func setupHeaderLabel() {
        let headerLabel = UILabel()
        headerLabel.text = "Zabierz swoich\n odbiorców na wizualną\n przygodę"
        headerLabel.numberOfLines = 0
        headerLabel.font = UIFont(name: "OpenSansRoman-CondensedExtraBold", size: 26)
        headerLabel.textColor = .white
        headerLabel.textAlignment = .center
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(headerLabel)
        
        NSLayoutConstraint.activate([
            headerLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            headerLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            headerLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 193)
        ])
    }
    
    private func setupSearchButton() {
        searchButton.translatesAutoresizingMaskIntoConstraints = false
        searchButton.addTarget(self, action: #selector (searchButtonTapped), for: .touchUpInside)
        
        var searchButtonConfiguration = UIButton.Configuration.filled()
        
        let font = UIFont(name: "OpenSansRoman-CondensedSemiBold", size: 26)
        searchButtonConfiguration.attributedTitle = AttributedString("Search", attributes: AttributeContainer([.font: font as Any]))
        searchButtonConfiguration.baseBackgroundColor = UIColor(red: 67/255, green: 11/255, blue: 224/255, alpha: 1.0)
        searchButtonConfiguration.image = UIImage(systemName: "magnifyingglass")
        searchButtonConfiguration.imagePadding = CGFloat(13)
    
        searchButton.configuration = searchButtonConfiguration
        
        view.addSubview(searchButton)
        
        NSLayoutConstraint.activate([
            searchButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchButton.topAnchor.constraint(equalTo: searchView.bottomAnchor, constant: 29),
            searchButton.heightAnchor.constraint(equalToConstant: 52),
            
        ])
    }
    
    private func setupMainBackgroundImage() {
        let imageView = UIImageView(image: UIImage(named: "mainBackground"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        
        view.addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
    
    private func setpupPolicy() {
        let policyLabel = UILabel()
        policyLabel.text = "Photo by Free-Photos"
        policyLabel.font = UIFont(name: "OpenSans-Regular", size: 12)
        policyLabel.textColor = .white
        policyLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(policyLabel)
        
        NSLayoutConstraint.activate([
            policyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            policyLabel.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -34)
        ])
    }
    
    private func setupDelegates() {
        [searchTextField].forEach { $0.delegate = self }
    }
    
    private func setupGoToCroppButton() {
        let goToCroppButton = UIButton()
        goToCroppButton.addTarget(self, action: #selector(goToCroppButtonTapped), for: .touchUpInside)
        goToCroppButton.translatesAutoresizingMaskIntoConstraints = false
        
        var goToCroppButtonConfiguration = UIButton.Configuration.filled()
        let font = UIFont(name: "OpenSansRoman-CondensedSemiBold", size: 26)
        goToCroppButtonConfiguration.attributedTitle = AttributedString("Go to cropper", attributes: AttributeContainer([.font: font as Any]))
        goToCroppButtonConfiguration.image = UIImage(systemName: "pencil.tip.crop.circle.fill")
        goToCroppButtonConfiguration.imagePadding = CGFloat(13)

        goToCroppButtonConfiguration.baseBackgroundColor = UIColor(red: 67/255, green: 11/255, blue: 224/255, alpha: 1.0)
        
        goToCroppButton.configuration = goToCroppButtonConfiguration
        
        view.addSubview(goToCroppButton)
        
        NSLayoutConstraint.activate([
            goToCroppButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant:  16),
            goToCroppButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            goToCroppButton.topAnchor.constraint(equalTo: searchButton.bottomAnchor, constant: 16),
            goToCroppButton.heightAnchor.constraint(equalToConstant: 52)
        ])
        
    }
    
    func closeAllModals() { self.dismiss(animated: true) }

}

extension MainViewController: UITextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        searchButtonTapped()
        return true
    }
}

enum ImageType: String, CaseIterable {
    case all = "all"
    case photo = "photo"
    case illustration = "illustration"
    case vector = "vector"
    
    var apiValue: String {
        return self.rawValue
    }
    
    var title: String {
        switch self {
        case .all:
            return NSLocalizedString("All", comment: "All types of images")
        case .photo:
            return NSLocalizedString("Photo", comment: "Photo images")
        case .illustration:
            return NSLocalizedString("Illustration", comment: "Illustration images")
        case .vector:
            return NSLocalizedString("Vector", comment: "Vector images")
        }
    }
}

@available(iOS 17, *)
#Preview {
    MainViewController()
}
