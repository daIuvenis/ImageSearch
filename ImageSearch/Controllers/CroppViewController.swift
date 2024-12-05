//
//  CroppViewController.swift
//  ImageSearch
//
//  Created by a.drobot on 05.12.2024.
//

import TOCropViewController

class CroppViewController: UIViewController {
    
    private let imageView = UIImageView()
    private let cropButton = UIButton()
    private let selectImageButton = UIButton()
    private let saveButton = UIButton()
    private let selectImageBigButton = UIButton()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        
        setupImageView()
        setupSelectImageButton()
        setupCropButton()
        setupSaveButton()
        setupNavigationStackView()
    }
    
    @objc func saveButtonTapped() {
        UIImageWriteToSavedPhotosAlbum(imageView.image!, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
    }
    
    private func setupImageView() {
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            imageView.heightAnchor.constraint(equalToConstant: view.frame.height * 0.83)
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
    
    private func setupCropButton() {
        cropButton.addTarget(self, action: #selector(cropImage), for: .touchUpInside)
        cropButton.translatesAutoresizingMaskIntoConstraints = false
        
        var cropButtonConfiguration = UIButton.Configuration.filled()
        
        cropButtonConfiguration.image = UIImage(systemName: "square.resize")
        cropButtonConfiguration.imagePadding = CGFloat(13)
        cropButtonConfiguration.baseForegroundColor = .black
        cropButtonConfiguration.baseBackgroundColor = .systemGray5
        
        cropButton.configuration = cropButtonConfiguration
                
        NSLayoutConstraint.activate([
            cropButton.heightAnchor.constraint(equalToConstant: 40),

        ])
    }
    
    private func setupSelectImageButton() {
        
        selectImageButton.addTarget(self, action: #selector(selectImageTapped), for: .touchUpInside)
        
        selectImageButton.translatesAutoresizingMaskIntoConstraints = false
        
        var selectImageConfiguration = UIButton.Configuration.filled()
        
        selectImageConfiguration.image = UIImage(systemName: "photo.artframe")
        selectImageConfiguration.baseForegroundColor = .black
        selectImageConfiguration.baseBackgroundColor = .systemGray5
        
        
        selectImageButton.configuration = selectImageConfiguration
        
        NSLayoutConstraint.activate([
            selectImageButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    private func setupSaveButton() {
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        
        var saveButtonConfiguration = UIButton.Configuration.filled()
        
        saveButtonConfiguration.image = UIImage(systemName: "checkmark.circle")
        saveButtonConfiguration.baseForegroundColor = .black
        saveButtonConfiguration.baseBackgroundColor = .systemGray5
        
        saveButton.configuration = saveButtonConfiguration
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
    
    @objc private func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            let saveAllerControl = UIAlertController(title: "Save error", message: error.localizedDescription, preferredStyle: .alert)
            saveAllerControl.addAction(UIAlertAction(title: "OK", style: .default))
            present(saveAllerControl, animated: true)
        } else {
            let saveAllerControl = UIAlertController(title: "Saved!", message: "Cropped Image was saved to Photos", preferredStyle: .alert)
            saveAllerControl.addAction(UIAlertAction(title: "OK", style: .default))
            present(saveAllerControl, animated: true)
        }
    }
}

extension CroppViewController: UIImagePickerControllerDelegate & UINavigationControllerDelegate {
    
    @objc private func selectImageTapped() {
        let imagePicker = UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.sourceType = .photoLibrary
        present(imagePicker, animated: true, completion: nil)
        
        if !selectImageBigButton.isHidden {
            selectImageBigButton.isHidden = true
        }
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let image = info[.originalImage] as? UIImage {
            imageView.image = image
        }
        dismiss(animated: true, completion: nil)
    }
}

extension CroppViewController: TOCropViewControllerDelegate {
    
    @objc private func cropImage() {
        guard let image = imageView.image else {
            print("No image available to crop")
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

@available(iOS 17.0, *)
#Preview {
    CroppViewController()
}
