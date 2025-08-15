//
//  MainTabBarController.swift
//  Travel_Planner
//
//  Created by Lomi on 19/02/2025.
//

import UIKit

class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        if let tabBarItems = tabBar.items {
            tabBarItems[1].isEnabled = false
            tabBarItems[2].isEnabled = false
        }
    }
    
    func enableProfileTab() {
        if let tabBarItems = tabBar.items {
            tabBarItems[1].isEnabled = true
        }
    }
    func disableProfileTab() {
        if let tabBarItems = tabBar.items {
            tabBarItems[1].isEnabled = false
        }
    }
    
    func enableHomeTab() {
        if let tabBarItems = tabBar.items {
            tabBarItems[0].isEnabled = true
        }
    }
    func disableHomeTab() {
        if let tabBarItems = tabBar.items {
            tabBarItems[0].isEnabled = false
        }
    }
    
    func enableWeatherTab() {
        if let tabBarItems = tabBar.items {
            tabBarItems[2].isEnabled = true
        }
    }
    func disableWeatherTab() {
        if let tabBarItems = tabBar.items {
            tabBarItems[2].isEnabled = false
        }
    }

    

}
