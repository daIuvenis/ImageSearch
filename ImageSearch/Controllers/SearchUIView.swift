//
//  SearchUIView.swift
//  ImageSearch
//
//  Created by a.drobot on 24.11.2024.
//

import UIKit

protocol SearchUIViewDelegate: AnyObject {
    func goToMainPageButtonTapped()
    func filterButtonTapped()
    func searchQueryDidChange(_ query: String)
}

class SearchUIView: UIView {
    weak var delegate: SearchUIViewDelegate?
    
    let searchTextField = UITextField()
    
    private let goToMainPageButton = UIButton()
    private let headerView = UIView()
    private let searchView = UIView()
    private let filterButton = UIButton()
    
    override init(frame: CGRect) {
        
        super.init(frame: frame)
        setupHeaderView()
        setupGoToMainPageButton()
        setupFilterButton()
        setupSearchTextField()
        setupGesture()
        
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupHeaderView()
        setupGoToMainPageButton()
        setupFilterButton()
        setupSearchTextField()
        
        searchTextField.delegate = self
    }
    
    @objc func goToMainPageButtonTapped() {
        delegate?.goToMainPageButtonTapped()
    }
    
    @objc func filterButtonTapped() {
        delegate?.filterButtonTapped()
        print("filterButtonTapped")
    }
    
    private func setupHeaderView() {
        headerView.backgroundColor = .white
        headerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(headerView)
        
        NSLayoutConstraint.activate([
            headerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            headerView.topAnchor.constraint(equalTo: topAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 132)
        ])
        
        let underlineView = UIView()
        underlineView.backgroundColor = UIColor(red: 210/255, green: 210/255, blue: 210/255, alpha: 1.0)
        underlineView.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(underlineView)
        
        NSLayoutConstraint.activate([
            underlineView.leadingAnchor.constraint(equalTo: leadingAnchor),
            underlineView.trailingAnchor.constraint(equalTo: trailingAnchor),
            underlineView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            underlineView.heightAnchor.constraint(equalToConstant: 1)
        ])
    }
    
    private func setupGoToMainPageButton() {
        goToMainPageButton.addTarget(self, action: #selector(goToMainPageButtonTapped), for: .touchUpInside)
        goToMainPageButton.translatesAutoresizingMaskIntoConstraints = false
        
        var goToMainPageButtonConfiguration = UIButton.Configuration.filled()
        
        let font = UIFont(name: "Pattaya-Regular", size: 32)
        goToMainPageButtonConfiguration.attributedTitle = AttributedString("P", attributes: AttributeContainer([.font: font as Any]))
        goToMainPageButtonConfiguration.baseBackgroundColor = UIColor(red: 67/255, green: 11/255, blue: 224/255, alpha: 1.0)
        goToMainPageButton.configuration = goToMainPageButtonConfiguration
        
        headerView.addSubview(goToMainPageButton)
        
        NSLayoutConstraint.activate([
            goToMainPageButton.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            goToMainPageButton.topAnchor.constraint(equalTo: headerView.safeAreaLayoutGuide.topAnchor),
            goToMainPageButton.widthAnchor.constraint(equalToConstant: 52),
            goToMainPageButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }
    
    private func setupSearchTextField() {
        searchTextField.delegate = self

        searchView.backgroundColor = UIColor(red: 246/255, green: 246/255, blue: 246/255, alpha: 1.0)
        searchView.layer.cornerRadius = 4
        searchView.layer.borderWidth = 0.5
        searchView.layer.borderColor = UIColor.lightGray.cgColor
        searchView.setContentHuggingPriority(.defaultLow, for: .horizontal)
        searchView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        
        
        searchView.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(searchView)
        
        NSLayoutConstraint.activate([
            searchView.leadingAnchor.constraint(equalTo: goToMainPageButton.trailingAnchor, constant: 16),
            searchView.trailingAnchor.constraint(equalTo: filterButton.leadingAnchor, constant: -8),
            searchView.topAnchor.constraint(equalTo: headerView.safeAreaLayoutGuide.topAnchor),
            searchView.heightAnchor.constraint(equalToConstant: 52),
            //            searchView.widthAnchor.constraint(greaterThanOrEqualToConstant: 450)
        ])
        
        let searchImageIcon = UIImageView()
        searchImageIcon.translatesAutoresizingMaskIntoConstraints = false
        searchImageIcon.image = UIImage(systemName: "magnifyingglass")
        searchImageIcon.tintColor = .gray
        
        searchView.addSubview(searchImageIcon)
        
        NSLayoutConstraint.activate([
            searchImageIcon.leadingAnchor.constraint(equalTo: searchView.leadingAnchor, constant: 8),
            searchImageIcon.centerYAnchor.constraint(equalTo: searchView.centerYAnchor),
            searchImageIcon.widthAnchor.constraint(equalToConstant: 24),
            searchImageIcon.heightAnchor.constraint(equalToConstant: 24)
        ])
        
        searchTextField.placeholder = "Search  images, vectors ..."
        searchTextField.backgroundColor = UIColor(red: 246/255, green: 246/255, blue: 246/255, alpha: 1.0)
        searchTextField.font = UIFont(name: "OpenSansRoman-SemiBold", size: 14)
        searchTextField.translatesAutoresizingMaskIntoConstraints = false
        
        searchTextField.setContentHuggingPriority(.defaultLow, for: .horizontal)
        searchTextField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        
        searchView.addSubview(searchTextField)
        
        NSLayoutConstraint.activate([
            searchTextField.leadingAnchor.constraint(equalTo: searchImageIcon.trailingAnchor, constant: 8),
            searchTextField.trailingAnchor.constraint(equalTo: searchView.trailingAnchor, constant: -8),
            searchTextField.centerYAnchor.constraint(equalTo: searchView.centerYAnchor)
        ])
    }
    
    private func setupFilterButton() {
        filterButton.translatesAutoresizingMaskIntoConstraints = false
        filterButton.addTarget(self, action: #selector(filterButtonTapped), for: .touchUpInside)
        headerView.addSubview(filterButton)
        
        var filterButtonConfiguration = UIButton.Configuration.filled()
        filterButtonConfiguration.image = UIImage(systemName: "line.3.horizontal")
        filterButtonConfiguration.baseForegroundColor = .gray
        filterButtonConfiguration.baseBackgroundColor = .white
        
        filterButton.configuration = filterButtonConfiguration
        filterButton.layer.cornerRadius = 5
        filterButton.layer.borderWidth = 0.5
        filterButton.layer.borderColor = UIColor.gray.cgColor
        
        NSLayoutConstraint.activate([
            filterButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            filterButton.topAnchor.constraint(equalTo: headerView.safeAreaLayoutGuide.topAnchor),
            
            filterButton.heightAnchor.constraint(equalToConstant: 52),
            filterButton.widthAnchor.constraint(equalToConstant: 52),
            
        ])
    }
    
    private func setupGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        endEditing(true)
    }
}

extension SearchUIView: UITextFieldDelegate{
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        delegate?.searchQueryDidChange(textField.text ?? "")
        return true
    }
}

@available(iOS 17, *)
#Preview {
    SearchUIView()
}
