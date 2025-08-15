//
//  SettingViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 19/02/2025.
//

import UIKit
import MobileCoreServices
import FirebaseFirestoreCombineSwift
import FirebaseAuth

class SettingViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    @IBOutlet weak var imageView: UIImageView!
    
    @IBOutlet weak var emailLbl: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        emailLbl.text = (Auth.auth().currentUser)!.email
        imageView.layer.cornerRadius = imageView.frame.size.width / 2
        imageView.clipsToBounds = true
    }
    
    @IBAction func onSelectImageClick(_ sender: Any) {
        if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {
            let imagePicker = UIImagePickerController()
            
            imagePicker.delegate = self
            imagePicker.sourceType = .photoLibrary
            imagePicker.mediaTypes = [kUTTypeImage as String]
            imagePicker.allowsEditing = false
            
            present(imagePicker, animated: true, completion: nil)
        }
        else {
            print("Photo library source type not available")
        }
    }
    
    @IBAction func onTakePhotoClick(_ sender: Any) {
        if UIImagePickerController.isSourceTypeAvailable(.camera){
            let imagePicker = UIImagePickerController()
            
            imagePicker.delegate = self
            imagePicker.sourceType = .camera
            imagePicker.mediaTypes = [kUTTypeImage as String]
            imagePicker.allowsEditing = false
            
            present(imagePicker, animated: true, completion: nil)
        }
        else {
            print("Camera source type not available")
        }
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]){
        picker.dismiss(animated: true, completion: nil)
        
        let image = info[UIImagePickerController.InfoKey.originalImage] as! UIImage
        imageView.image = image
        
        if picker.sourceType == .camera {
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func onLogoutClick(_ sender: Any) {
        do {
            try Auth.auth().signOut()
            print("Logout successful")
            
            if let storyboard = self.storyboard {
                // Instantiate the TabBarController
                if let tabBarController = storyboard.instantiateViewController(withIdentifier: "MainTabBarController") as? MainTabBarController {
                    
                    // Set the root view controller to the tab bar controller
                    UIApplication.shared.keyWindow?.rootViewController = tabBarController
                    
                    // Disable tabs as needed
                    tabBarController.disableProfileTab()
                    tabBarController.disableWeatherTab()
                    
                    // Ensure 'ViewController' is part of tabBarController's viewControllers
                    if let viewControllers = tabBarController.viewControllers,
                       let initialViewController = viewControllers.first(where: { $0 is ViewController }) {
                        
                        // Set 'initialViewController' as the selected view controller
                        tabBarController.selectedViewController = initialViewController
                    } else {
                        print("Error: 'ViewController' is not part of the TabBarController's viewControllers.")
                    }
                }
            }
        } catch let err {
            print("ERROR during logout: \(err.localizedDescription)")
        }
    }
    
    
}
