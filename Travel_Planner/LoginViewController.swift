//
//  LoginViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 19/02/2025.
//

import UIKit
import FirebaseFirestore
import FirebaseFirestoreCombineSwift
import FirebaseAuth

class LoginViewController: UIViewController {
    
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtPassword: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    func printError(_ msg: String) {
        print(msg)
        dismiss(animated: true)
    }

    @IBAction func onLoginClick(_ sender: Any) {
        guard let email = txtEmail.text, !email.isEmpty,
              let password = txtPassword.text, !password.isEmpty else {
            showAlert("Error", message: "Email or password is empty.")
            return
        }
        
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                self.showAlert("Error", message: "Login failed: \(error.localizedDescription)")
                return
            }
            
            guard let userId = result?.user.uid else {
                self.showAlert("Error", message: "User ID not found.")
                return
            }
            
            let db = Firestore.firestore()
            db.collection("users").document(userId).getDocument { document, error in
                if let error = error {
                    self.showAlert("Error", message: "Failed to fetch user data: \(error.localizedDescription)")
                    return
                }
                
                if let document = document, document.exists {
                    print("User found in Firestore, logging in...")
                    self.navigateToHomePage()
                } else {
                    self.showAlert("Error", message: "You are not a registered user.")
                }
            }
        }
    }
    
    func showAlert(_ title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    func navigateToHomePage() {
        guard let vc = storyboard?.instantiateViewController(identifier: "DestinationViewController") as? DestinationViewController else { return }
        navigationController?.pushViewController(vc, animated: true)
    }

    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        if identifier == "login" {
            // Logic to prevent navigation
            print("Navigation prevented.")
            return false
        }
        return true // Allow other segues to proceed
    }
}
