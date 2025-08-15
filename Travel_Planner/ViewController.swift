//
//  ViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 04/02/2025.
//

import UIKit
import FirebaseAuth

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        navigationItem.hidesBackButton = true
        
        /*
        Auth.auth().addStateDidChangeListener { (auth, user) in
            // Check if the user is logged in or not
            if let user = user {
                print("User is logged in: \(user.email ?? "No Email")")
                
                // Navigate to DestinationViewController
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                if let destinationVC = storyboard.instantiateViewController(withIdentifier: "DestinationViewController") as? DestinationViewController {
                    
                    // Set the DestinationViewController as the root view controller
                    let navigationController = UINavigationController(rootViewController: destinationVC)
                    UIApplication.shared.windows.first?.rootViewController = navigationController
                    UIApplication.shared.windows.first?.makeKeyAndVisible()
                }
            } else {
                print("No user is logged in.")
                
                // Navigate to the Login (ViewController) page
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                if let loginVC = storyboard.instantiateViewController(withIdentifier: "ViewController") as? ViewController {
                    
                    // Set the ViewController as the root view controller
                    let navigationController = UINavigationController(rootViewController: loginVC)
                    UIApplication.shared.windows.first?.rootViewController = navigationController
                    UIApplication.shared.windows.first?.makeKeyAndVisible()
                }
            }
        }*/

        
    }

    
    @IBAction func onGuestClick(_ sender: Any) {
        if let tabBarController = tabBarController as? MainTabBarController {
            tabBarController.enableWeatherTab()
            tabBarController.selectedIndex = 2
        }
    }
    
}

