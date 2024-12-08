//
//  CroppViewController.swift
//  ImageSearch
//
//  Created by a.drobot on 05.12.2024.
//

import TOCropViewController
import Photos

class CroppViewController: UIViewController {
    
    private let imageView = UIImageView()
    private let cropButton = UIButton()
    private let selectImageButton = UIButton()
    private let saveButton = UIButton()
    private let selectImageBigButton = UIButton()
    private let backButton = UIButton()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        
        setupBackButton()
        setupImageView()
        setupButton(for: selectImageButton, with: .selectImage)
        setupButton(for: cropButton, with: .crop)
        setupButton(for: saveButton, with: .save)
        setupNavigationStackView()
    }
    
    static func presentIfAuthorized(from parentViewController: UIViewController) {
        PHPhotoLibrary.requestAuthorization { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized, .limited:
                    let cropVC = CroppViewController()
                    cropVC.modalPresentationStyle = .fullScreen
                    
                    parentViewController.present(cropVC, animated: true, completion: nil)
                case .denied, .restricted:
                    let alert = UIAlertController(title: "Access Denied", message: "Please allow access to the Photo Library to use this feature.", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    parentViewController.present(alert, animated: true, completion: nil)
                case .notDetermined:
                    break
                @unknown default:
                    fatalError("Unexpected case for PHPhotoLibrary authorization status.")
                }
            }
        }
    }
    
    @objc func saveButtonTapped() {
        var title: String
        var message: String
        if let image = imageView.image {
            UIImageWriteToSavedPhotosAlbum(image, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
            title = "Image saved"
            message = "Image saved to your photo library."
        } else {
            title = "No image selected"
            message = "Please select an image to save."
        }
        presentAlert(title: title, message: message)
    }
    
    @objc func backButtonTapped() {
        dismiss(animated: true, completion: nil)
    }
    
    private func setupBackButton() {
        backButton.setImage(UIImage(systemName: "arrow.left"), for: .normal)
        backButton.tintColor = .systemBlue
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        backButton.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(backButton)
        
        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
        ])
    }
    
    private func setupImageView() {
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            imageView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 16),
            imageView.heightAnchor.constraint(equalToConstant: view.frame.height * 0.78)
        ])
        
        if imageView.image == nil {
            selectImageBigButton.addTarget(self, action: #selector(selectImageTapped), for: .touchUpInside)
            selectImageBigButton.translatesAutoresizingMaskIntoConstraints = false
            
            var selectImageButtonConfiguration = UIButton.Configuration.filled()
            
            selectImageButtonConfiguration.image = UIImage(systemName: "camera")
            selectImageButtonConfiguration.imagePadding = CGFloat(13)
            selectImageButtonConfiguration.imagePlacement = .top
            selectImageButtonConfiguration.baseForegroundColor = .black
            selectImageButtonConfiguration.baseBackgroundColor = .systemGray5
            
            let font = UIFont(name: "OpenSansRoman-Regular", size: 26)
            selectImageButtonConfiguration.attributedTitle = AttributedString("Select an image", attributes: AttributeContainer([.font: font as Any]))
            
            selectImageBigButton.configuration = selectImageButtonConfiguration
            
            view.addSubview(selectImageBigButton)
            
            NSLayoutConstraint.activate([
                selectImageBigButton.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
                selectImageBigButton.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),
                
                selectImageBigButton.heightAnchor.constraint(equalToConstant: 200),
                selectImageBigButton.widthAnchor.constraint(equalToConstant: 200)
            ])
            
        }
    }
    
    private func setupButton(for button: UIButton, with type: NavigationButton) {
        
        button.addTarget(self, action: type.selector, for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        
        var buttonConfiguration = UIButton.Configuration.filled()
        buttonConfiguration.image = UIImage(systemName: type.systemImageName)
        buttonConfiguration.imagePadding = CGFloat(13)
        buttonConfiguration.baseForegroundColor = .black
        buttonConfiguration.baseBackgroundColor = .systemGray5
        
        button.configuration = buttonConfiguration
        NSLayoutConstraint.activate([
            button.heightAnchor.constraint(equalToConstant: 40)
        ])
        
    }
    
    private func setupNavigationStackView() {
        let stackView = UIStackView(arrangedSubviews: [selectImageButton, cropButton, saveButton])
        stackView.axis = .horizontal
        stackView.spacing = 10
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            stackView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -20)
        ])
    }
    
    private func presentAlert(title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "OK", style: .default))
        present(alertController, animated: true)
    }
    
    @objc private func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        let alertTitle = (error == nil) ? "Saved!" : "Save error"
        let message = (error == nil) ? "Cropped Image was saved to Photos" : error!.localizedDescription
        
        presentAlert(title: alertTitle, message: message)
    }
}


extension CroppViewController: UIImagePickerControllerDelegate & UINavigationControllerDelegate {
    
    @objc func selectImageTapped() {
        let imagePicker = UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.sourceType = .photoLibrary
        present(imagePicker, animated: true, completion: nil)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let image = info[.originalImage] as? UIImage {
            imageView.image = image
            cropButton.isEnabled = true
            selectImageBigButton.isHidden = true
        }
        dismiss(animated: true, completion: nil)
    }
}

extension CroppViewController: TOCropViewControllerDelegate {
    
    @objc func cropImageButtonTapped() {
        guard let image = imageView.image else {
            let alertTitle = "No Image Selected"
            let message = "Please select or grant access to your photos before cropping."
            
            presentAlert(title: alertTitle, message: message)
            
            cropButton.isEnabled = false
            return
        }
        
        let cropViewController = TOCropViewController(image: image)
        cropViewController.delegate = self
        
        present(cropViewController, animated: true, completion: nil)
    }
    
    func cropViewController(_ cropViewController: TOCropViewController, didCropTo image: UIImage, with cropRect: CGRect, angle: Int) {
        imageView.image = image
        dismiss(animated: true, completion: nil)
    }
    
    func cropViewController(_ cropViewController: TOCropViewController, didFinishCancelled cancelled: Bool) {
        dismiss(animated: true, completion: nil)
    }
}

private enum NavigationButton {
    case crop
    case selectImage
    case save
    
    var systemImageName: String {
        switch self {
        case .crop:
            return "square.resize"
        case .selectImage:
            return "photo.artframe"
        case .save:
            return "checkmark.circle"
        }
    }
    
    var selector: Selector {
        switch self {
        case .crop:
            return #selector(CroppViewController.cropImageButtonTapped)
        case .selectImage:
            return #selector(CroppViewController.selectImageTapped)
        case .save:
            return #selector(CroppViewController.saveButtonTapped)
        }
    }
}

@available(iOS 17.0, *)
#Preview {
    CroppViewController()
}
