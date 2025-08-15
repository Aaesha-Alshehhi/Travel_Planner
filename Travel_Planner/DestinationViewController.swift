//
//  DestinationViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 19/02/2025.
//

import UIKit
import CoreLocation



class DestinationViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, CLLocationManagerDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return destinations.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DestinationCell", for: indexPath) as! DestinationCell
        let destination = destinations[indexPath.row]
        cell.configure(with: destination)
        return cell
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == segueIdentifier,
           let detailsVC = segue.destination as? DestinationDetailsViewController,
           let selectedDestination = tableView.indexPathForSelectedRow {
            
            tableView.deselectRow(at: selectedDestination, animated: true)
            detailsVC.destination = destinations[selectedDestination.row]
            
            detailsVC.userLocation = getUserLocation()
        }
    }

    
    
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var resultLbl: UILabel!
    @IBOutlet weak var tableView: UITableView!
    
    var destinations: [Destination] = []
    let apiNinjaKey = "3gQ6JS+bBF2IobeuZ9QH2Q==tVNMxn4Oejag2L83"
    let unsplashApiKey = "fTHX6wCHJ9LlSlfHs7Kn6ULmRND-wiQ9o_evZiPFfpE"
    var segueIdentifier = "showDestinationDetails"
    
    let locationManager = CLLocationManager()
    var userLatitude: Double?
    var userLongitude: Double?
        
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = 400
        loadDefaultDestinations()
        setupLocationManager()
        
        if let tabBarController = tabBarController as? MainTabBarController {
            tabBarController.enableProfileTab()
            tabBarController.enableWeatherTab()
        }
        
        
    }
    
    @IBAction func searchTapped(_ sender: Any) {
        guard let query = searchTextField.text, !query.isEmpty else { return }
        fetchCityNames(for: query)
        resultLbl.text = "Search Results for: \(query)"
        searchTextField.resignFirstResponder()
    }
    
    //load top 5 distenations
    func loadDefaultDestinations() {
        let defaultCities = ["Dubai", "New York", "Tokyo", "London", "Rome"]
        fetchCityNames(for: defaultCities.randomElement() ?? "Dubai")
    }
    
    // get city
    func fetchCityNames(for query: String) {
        let urlString = "https://api.api-ninjas.com/v1/city?name=\(query)"
        guard let url = URL(string: urlString) else { return }
        
        var request = URLRequest(url: url)
        request.setValue(apiNinjaKey, forHTTPHeaderField: "X-Api-Key")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data, error == nil else {
                print("Error fetching city names:", error?.localizedDescription ?? "Unknown error")
                return
            }
            
            do {
                let cityResponse = try JSONDecoder().decode([City].self, from: data)
                self.destinations = cityResponse.map {
                    Destination(name: $0.name, imageUrl: "", latitude: $0.latitude, longitude: $0.longitude)
                }
                
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
                
                self.fetchImagesForCities()
            } catch {
                print("JSON decoding error:", error.localizedDescription)
            }
        }.resume()
    }
    
    func fetchImagesForCities() {
        for (index, destination) in destinations.enumerated() {
            let imageUrl = "https://api.unsplash.com/search/photos?query=\(destination.name)&client_id=\(unsplashApiKey)"
            guard let url = URL(string: imageUrl) else { continue }
            
            URLSession.shared.dataTask(with: url) { data, response, error in
                guard let data = data, error == nil else { return }
                
                do {
                    let unsplashResponse = try JSONDecoder().decode(UnsplashResponse.self, from: data)
                    if let firstImageUrl = unsplashResponse.results.first?.imageUrl {
                        self.destinations[index].imageUrl = firstImageUrl
                        
                        DispatchQueue.main.async {
                            self.tableView.reloadRows(at: [IndexPath(row: index, section: 0)], with: .fade)
                        }
                    }
                } catch {
                    print("Error decoding image response:", error.localizedDescription)
                }
            }.resume()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let currentLocation = locations.last {
            userLatitude = currentLocation.coordinate.latitude
            userLongitude = currentLocation.coordinate.longitude
            print("Updated Location: \(userLatitude!), \(userLongitude!)") // Debugging
            locationManager.stopUpdatingLocation() // Save battery
        }
    }

    func getUserLocation() -> (latitude: Double, longitude: Double)? {
        if let lat = userLatitude, let lon = userLongitude {
            return (latitude: lat, longitude: lon)
        }
        print("User location not available yet") // Debugging
        return nil
    }
    
    func setupLocationManager() {
            locationManager.delegate = self
            locationManager.desiredAccuracy = kCLLocationAccuracyBest
            locationManager.requestWhenInUseAuthorization()
            locationManager.startUpdatingLocation()
        }

}







