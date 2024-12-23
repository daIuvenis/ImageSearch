//
//  CroppImageViewController.swift
//  ImageSearch
//
//  Created by a.drobot on 09.12.2024.
//
import UIKit
import TOCropViewController

class CroppImageViewController: UIViewController {
    var image: UIImage?
    
    private let cropView: TOCropView

        init(image: UIImage) {
            self.cropView = TOCropView(image: image)
            super.init(nibName: nil, bundle: nil)
                        
            cropView.performInitialSetup()
            cropView.resetLayoutToDefault(animated: false)
            
            cropView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(cropView)
            
            NSLayoutConstraint.activate([
                cropView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
                cropView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
                
                cropView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                cropView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
                
                cropView.heightAnchor.constraint(equalToConstant: 198),
                
            ])
            
        }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        view.backgroundColor = .white
        let aspectRatio = CGSize(width: 338, height: 198)
        cropView.setAspectRatio(aspectRatio, animated: false)
        
    }
}
@available(iOS 17, *)
#Preview {
    let vc = CroppImageViewController(image: UIImage(named: "mainBackground")!)
//    vc.image = UIImage(named: "mainBackground")
    vc
}
