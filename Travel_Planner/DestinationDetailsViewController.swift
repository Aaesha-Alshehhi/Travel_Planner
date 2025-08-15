//
//  DestinationDetailsViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 19/02/2025.
//

import UIKit
import CoreLocation

class DestinationDetailsViewController: UIViewController {
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var nameLbl: UILabel!
    @IBOutlet weak var distanceLbl: UILabel!
    
    var destination: Destination?
    var userLocation: (latitude: Double, longitude: Double)?
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showConfirmDestination",
           let confirmVC = segue.destination as? ConfirmDestinationViewController {
            confirmVC.destinationName = nameLbl.text // Pass the displayed name
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let destination = destination {
            nameLbl.text = destination.name
            
            if let url = URL(string: destination.imageUrl) {
                DispatchQueue.global().async {
                    if let data = try? Data(contentsOf: url) {
                        DispatchQueue.main.async {
                            self.imageView.image = UIImage(data: data)
                        }
                    }
                }
            }
            
            if let userLocation = userLocation {
                let distance = calculateDistance(from: userLocation, to: (destination.latitude, destination.longitude))
                distanceLbl.text = "Distance: \(distance) km"
            } else {
                distanceLbl.text = "Location unavailable"
            }
        }
        
    }
    
    func loadImage(from url: URL) {
        DispatchQueue.global().async {
            if let data = try? Data(contentsOf: url) {
                DispatchQueue.main.async {
                    self.imageView.image = UIImage(data: data)
                }
            }
        }
    }
    
    func calculateDistance(from userLocation: (latitude: Double, longitude: Double), to destination: (latitude: Double, longitude: Double)) -> Double {
        let userLoc = CLLocation(latitude: userLocation.latitude, longitude: userLocation.longitude)
        let destLoc = CLLocation(latitude: destination.latitude, longitude: destination.longitude)
        let distanceInMeters = userLoc.distance(from: destLoc)
        return (distanceInMeters / 1000).rounded(toPlaces: 2) // Convert to km
    }
}

extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}
