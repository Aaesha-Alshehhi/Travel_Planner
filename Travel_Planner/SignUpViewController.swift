//
//  SignUpViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 19/02/2025.
//

import UIKit
import FirebaseFirestore
import FirebaseFirestoreCombineSwift
import FirebaseAuth

class SignUpViewController: UIViewController {

    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtPassword: UITextField!
    @IBOutlet weak var txtConfirmPass: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    func showAlert(_ title:String, message:String)
    {
        let alertCT = UIAlertController(title: title, message: message, preferredStyle: UIAlertController.Style.alert)
        
        let okAc = UIAlertAction(title: "Ok", style: UIAlertAction.Style.default) { (alert:UIAlertAction) -> Void in
            
            alertCT.dismiss(animated: true, completion: nil)
        }
        alertCT.addAction(okAc)
        present(alertCT, animated: true, completion: nil)
    }
    func printError(_ msg: String) {
        print(msg)
        dismiss(animated: true)
    }

    @IBAction func onSignUpClick(_ sender: Any) {
        guard let email = txtEmail.text, !email.isEmpty,
              let password = txtPassword.text, !password.isEmpty,
              let confirmPassword = txtConfirmPass.text, !confirmPassword.isEmpty else {
            showAlert("Error", message: "All fields are required.")
            return
        }
        
        if password != confirmPassword {
            showAlert("Error", message: "Passwords do not match.")
            return
        }
        
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                self.showAlert("Error", message: "Signup failed: \(error.localizedDescription)")
                return
            }
            
            guard let userId = result?.user.uid else {
                self.showAlert("Error", message: "Failed to get user ID.")
                return
            }
            
            // Save user info in Firestore
            let db = Firestore.firestore()
            db.collection("users").document(userId).setData([
                "email": email,
                "createdAt": Timestamp(date: Date())
            ]) { error in
                if let error = error {
                    self.showAlert("Error", message: "Failed to save user data: \(error.localizedDescription)")
                } else {
                    print("User successfully registered in Firestore")
                    self.navigateToHomePage()
                }
            }
        }
        
    }
    
    func navigateToHomePage() {
        guard let vc = storyboard?.instantiateViewController(identifier: "DestinationViewController") as? DestinationViewController else { return }
        navigationController?.pushViewController(vc, animated: true)
    }

    
    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        if identifier == "signUp" {
            // Logic to prevent navigation
            print("Navigation prevented.")
            return false
        }
        return true
    }
}
