//
//  ConfirmDestinationViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 19/02/2025.
//

import UIKit
import CoreLocation
import CommonCrypto

class ConfirmDestinationViewController: UIViewController, CLLocationManagerDelegate {
    
    @IBOutlet weak var fromTxt: UITextField!
    @IBOutlet weak var desTxt: UITextField!
    @IBOutlet weak var departDate: UIDatePicker!
    @IBOutlet weak var returnDate: UIDatePicker!
    @IBOutlet weak var generateLbl: UILabel!
    
    var locationManager = CLLocationManager()
    var destinationName: String?
    var flightData: String?
    var hotelData: String?
    var totalPrice: String?
    let iataCodeDictionary: [String: String] = [
        "Dubai": "DXB", "New York": "JFK", "Tokyo": "HND", "London": "LHR", "Rome": "FCO",
        "Paris": "CDG", "Los Angeles": "LAX", "Chicago": "ORD", "Singapore": "SIN",
        "Hong Kong": "HKG", "Bangkok": "BKK", "Sydney": "SYD", "Toronto": "YYZ",
        "San Francisco": "SFO", "Amsterdam": "AMS", "Frankfurt": "FRA", "Istanbul": "IST",
        "Seoul": "ICN", "Mumbai": "BOM", "Beijing": "PEK", "Shanghai": "PVG",
        "Mexico City": "MEX", "São Paulo": "GRU", "Johannesburg": "JNB", "Moscow": "SVO",
        "Delhi": "DEL", "Zurich": "ZRH", "Madrid": "MAD", "Vienna": "VIE", "Doha": "DOH",
        "Amman": "AMM",
    ]
    let airlineNames: [String: String] = [
        "SV": "Saudia", "EK": "Emirates", "QR": "Qatar Airways", "BA": "British Airways",
        "AA": "American Airlines", "DL": "Delta Air Lines", "UA": "United Airlines",
        "LH": "Lufthansa", "AF": "Air France", "KLM": "KLM Royal Dutch Airlines",
        "CX": "Cathay Pacific", "SQ": "Singapore Airlines", "NH": "All Nippon Airways",
        "JL": "Japan Airlines", "TK": "Turkish Airlines", "QF": "Qantas",
        "AI": "Air India", "EY": "Etihad Airways", "AZ": "Alitalia",
        "TP": "Transportes Aéreos Portugueses S.A.", "FR": "Ryanair", "IG": "Air Italy",
        "WY": "Oman Air", "VS": "Virgin Atlantic", "EI": "Aer Lingus",
        "B6": "JetBlue Airways", "AC": "Air Canada", "ITA": "ITA Airways", "FZ": "Flydubai",
        "U2": "easyJet", "MM": "Peach Aviation", "GK": "Jetstar Japan", "KE": "Korean Air", 
        "J2": "Azerbaijan Hava Yollari", "CZ": "CHINA SOUTHERN", "A3": "Aegean Airlines",
        "CA": "Air China Limited", "JU": "Air SERBIA", "PC": "Pegasus Hava Tasimaciligi",
        "5F": "FlyOne", "YQ": "TAR Aerolineas", "AMM": "Queen Alia International Airport",
        "ME": "Middle East Airlines", "6X": "Air Odisha", "TG": "Thai Airways International",
        "VN": "Vietnam Airlines", "RKT": "Ras Al Khaimah International Airport",
        "DY": "Norwegian Air Shuttle", "KU": "Kuwait Airways"
    ]
    override func viewDidLoad() {
        super.viewDidLoad()
        setupLocationManager()
        if let name = destinationName {
            desTxt.text = name
        } else {
            desTxt.text = "Unknown Destination"
        }
        
        setupDatePickers()
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()  // Request permission
    }

    // Handle permission changes
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            print("Location access granted!")
            locationManager.startUpdatingLocation()  // Start only if permission is granted
        case .denied, .restricted:
            print("Location access denied.")
            fromTxt.text = "Enable Location Services"
        case .notDetermined:
            print("Waiting for user to grant permission...")
        @unknown default:
            print("Unknown location authorization status.")
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let currentLocation = locations.last else { return }
        print("Current location: \(currentLocation.coordinate.latitude), \(currentLocation.coordinate.longitude)")
        
        getCityName(from: currentLocation)
        locationManager.stopUpdatingLocation()
    }
    
    func getCityName(from location: CLLocation) {
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            if let error = error {
                print("Reverse geocoding error: \(error.localizedDescription)")
                self.fromTxt.text = "Location not found"
                return
            }
            
            if let placemark = placemarks?.first {
                let city = placemark.locality ?? "Unknown City"
                let country = placemark.country ?? "Unknown Country"
                let locationName = "\(city)"
                
                print("Location found: \(locationName)")
                DispatchQueue.main.async {
                    self.fromTxt.text = locationName
                }
            } else {
                self.fromTxt.text = "Unknown Location"
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
        DispatchQueue.main.async {
            self.fromTxt.text = "Unable to get location"
        }
    }
    
    @IBAction func searchFlightsAndHotels(_ sender: Any) {
        guard let destination = destinationName,
              let destinationCode = iataCodeDictionary[destination] else {
            print("Destination IATA code not found")
            return
        }
        
        generateLbl.text = "Generating Plan..."
        print("Searching flights and hotels for: \(destination) (\(destinationCode))")
        
        // Create Dispatch Group to wait for both API call
        let dispatchGroup = DispatchGroup()
        
        UserDefaults.standard.set(departDate.date, forKey: "checkInDate")
        UserDefaults.standard.set(returnDate.date, forKey: "checkOutDate")
        // Fetch flights
        dispatchGroup.enter()
        fetchFlightData(destinationCode: destinationCode) {
            print("Flight Data Fetched")
            dispatchGroup.leave()
        }
        
        // Fetch hotel list, then fetch offers
        dispatchGroup.enter()
        fetchHotelsInCity(cityCode: destinationCode) { hotelIds in
            print("Received Hotel IDs: \(hotelIds)")
            self.fetchHotelOffers(hotelIds: hotelIds) {
                print("Hotel Data Fetched")
                dispatchGroup.leave()
            }
        }
        
        // Navigate to next screen once both calls finish
        dispatchGroup.notify(queue: .main) {
            print("Both APIs finished, navigating to PlanDetailsViewController")
            self.navigateToPlanDetails()
        }
    }
    
    @IBAction func departureDateChanged(_ sender: UIDatePicker) {
        let selectedDeparture = sender.date
        
        // Ensure return date is at least the same day as departure
        if returnDate.date < selectedDeparture {
            returnDate.date = selectedDeparture
        }
        
        returnDate.minimumDate = selectedDeparture
    }
    
    
    func fetchHotelOffers(hotelIds: [String], completion: @escaping () -> Void) {
        print("Fetching offers for hotels: \(hotelIds)")
        guard !hotelIds.isEmpty else {
            print("No hotel IDs available to search offers")
            completion()
            return
        }
        
        DispatchQueue.main.async {
            let hotelIdString = hotelIds.joined(separator: ",")
            let checkInDate = self.formatDate(date: self.departDate.date)
            let checkOutDate = self.formatDate(date: self.returnDate.date)
            
            let urlString = "https://test.api.amadeus.com/v3/shopping/hotel-offers?hotelIds=\(hotelIdString)&adults=1&checkInDate=\(checkInDate)&checkOutDate=\(checkOutDate)&roomQuantity=1&currency=AED&paymentPolicy=NONE&bestRateOnly=true"
            
            print("Hotel Offers API URL: \(urlString)")
            
            guard let url = URL(string: urlString) else {
                print("Invalid Hotel Offers API URL")
                completion()
                return
            }
            
            self.getAmadeusAccessToken { token in
                guard let token = token else {
                    print("Failed to get Amadeus token")
                    completion()
                    return
                }
                
                var request = URLRequest(url: url)
                request.httpMethod = "GET"
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
                
                URLSession.shared.dataTask(with: request) { data, response, error in
                    if let error = error {
                        print("Hotel Offers API error: \(error.localizedDescription)")
                        completion()
                        return
                    }
                    
                    guard let data = data else {
                        print("No data received from Hotel Offers API")
                        completion()
                        return
                    }
                    
                    do {
                        if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                           let hotels = json["data"] as? [[String: Any]] {
                            
                            let cheapestHotel = hotels.min { (hotel1, hotel2) in
                                let price1 = Double(((hotel1["offers"] as? [[String: Any]])?.first?["price"] as? [String: Any])?["total"] as? String ?? "99999") ?? 99999
                                let price2 = Double(((hotel2["offers"] as? [[String: Any]])?.first?["price"] as? [String: Any])?["total"] as? String ?? "99999") ?? 99999
                                return price1 < price2
                            }
                            
                            guard let bestHotel = cheapestHotel,
                                  let hotelDetails = bestHotel["hotel"] as? [String: Any],
                                  let name = hotelDetails["name"] as? String,
                                  let cityCode = hotelDetails["cityCode"] as? String,
                                  let offers = bestHotel["offers"] as? [[String: Any]],
                                  let bestOffer = offers.first else {
                                print("No hotels found")
                                completion()
                                return
                            }
                            
                            let price = (bestOffer["price"] as? [String: Any])?["total"] as? String ?? "N/A"
                            let currency = (bestOffer["price"] as? [String: Any])?["currency"] as? String ?? "N/A"
                            
                            let hotelResult = """
                            \(name) (\(cityCode))
                            Price: \(price) \(currency)
                            """
                            
                            DispatchQueue.main.async {
                                self.hotelData = hotelResult
                                completion() // Notify that hotel data is done
                            }
                        } else {
                            print("No hotel offers found in API response")
                            completion()
                        }
                    } catch {
                        print("JSON Parsing Error: \(error.localizedDescription)")
                        completion()
                    }
                }.resume()
            }
        }
    }

    
    func fetchHotelsInCity(cityCode: String, completion: @escaping ([String]) -> Void) {
        print("Fetching hotel list for city (IATA Code): \(cityCode)")

        let urlString = "https://test.api.amadeus.com/v1/reference-data/locations/hotels/by-city?cityCode=\(cityCode)&radius=5&radiusUnit=KM&hotelSource=ALL"

        guard let url = URL(string: urlString) else {
            print("Invalid Hotel List API URL")
            completion([])
            return
        }

        getAmadeusAccessToken { token in
            guard let token = token else {
                print("Failed to get Amadeus token")
                completion([])
                return
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

            URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    print("Hotel List API error: \(error.localizedDescription)")
                    completion([])
                    return
                }

                guard let data = data else {
                    print("No data received from Hotel List API")
                    completion([])
                    return
                }

                /*
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("Hotel List API Response: \(jsonString)")
                }
                 */
                do {
                    if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                       let hotels = json["data"] as? [[String: Any]] {

                        let hotelIds = hotels.prefix(5).compactMap { $0["hotelId"] as? String } // Get first 5 hotels

                        print("Found hotels: \(hotelIds)")
                        completion(hotelIds)
                    } else {
                        print("No hotels found in API response")
                        completion([])
                    }
                } catch {
                    print("JSON Parsing Error: \(error.localizedDescription)")
                    completion([])
                }
            }.resume()
        }
    }

    
    func getAmadeusAccessToken(completion: @escaping (String?) -> Void) {
        let url = URL(string: "https://test.api.amadeus.com/v1/security/oauth2/token")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "grant_type=client_credentials&client_id=um7PGAV3ANG7uudOZnYFwBHkfQOGNnzi&client_secret=7pVFR9XJuNiCI4EC"
        request.httpBody = body.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data, error == nil else {
                completion(nil)
                return
            }
            if let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
               let accessToken = json["access_token"] as? String {
                completion(accessToken)
            } else {
                completion(nil)
            }
        }.resume()
    }
    
    func getIATACode(for city: String) -> String? {
        return iataCodeDictionary[city]
    }
    
    func searchFlights(from origin: String, to destination: String, departureDate: String, returnDate: String?, token: String, completion: @escaping (String?) -> Void) {
        var urlString = "https://test.api.amadeus.com/v2/shopping/flight-offers?originLocationCode=\(origin)&destinationLocationCode=\(destination)&departureDate=\(departureDate)&adults=1&max=5&currencyCode=AED"
        
        if let returnDate = returnDate {
            urlString += "&returnDate=\(returnDate)"
        }
        
        print("Flight API URL: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            print("Invalid Flight API URL")
            completion(nil)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Flight API error: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let data = data else {
                print("No data received from Flight API")
                completion(nil)
                return
            }
            
            if let jsonString = String(data: data, encoding: .utf8) {
                print("Flight API Response: \(jsonString)")
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let flightData = json["data"] as? [[String: Any]] {
                    
                    let cheapestFlight = flightData.min { (flight1, flight2) in
                        let price1 = Double((flight1["price"] as? [String: Any])?["grandTotal"] as? String ?? "99999") ?? 99999
                        let price2 = Double((flight2["price"] as? [String: Any])?["grandTotal"] as? String ?? "99999") ?? 99999
                        return price1 < price2
                    }
                    
                    guard let bestFlight = cheapestFlight else {
                        print("No flights found")
                        completion(nil)
                        return
                    }
                    
                    let airlineCodes = bestFlight["validatingAirlineCodes"] as? [String] ?? []
                    let airlineNamesList = airlineCodes.map { self.airlineNames[$0] ?? $0 }
                    let price = (bestFlight["price"] as? [String: Any])?["grandTotal"] as? String ?? "N/A"
                    let currency = (bestFlight["price"] as? [String: Any])?["currency"] as? String ?? "N/A"
                    let rawDuration = ((bestFlight["itineraries"] as? [[String: Any]])?.first?["duration"] as? String) ?? "Unknown"
                    let formattedDuration = self.formatDuration(rawDuration)
                    
                    let result = """
                    Airline: \(airlineNamesList.joined(separator: ", "))
                    Duration: \(formattedDuration)
                    Price: \(price) \(currency)
                    """
                    
                    completion(result)
                } else {
                    print("No flight data found")
                    completion(nil)
                }
            } catch {
                print("JSON Parsing Error: \(error.localizedDescription)")
                completion(nil)
            }
        }.resume()
    }
    
    func fetchFlightData(destinationCode: String, completion: @escaping () -> Void) {
        print("Fetching flight data for destination: \(destinationCode)")
        
        let destinationIATACode = destinationCode
        
        guard let originCity = fromTxt.text?.components(separatedBy: ",").first?.trimmingCharacters(in: .whitespaces),
              let originCode = iataCodeDictionary[originCity] else {
            print("Origin city '\(fromTxt.text ?? "nil")' not found in dictionary")
            completion()
            return
        }
        
        let formattedDepartureDate = formatDate(date: departDate.date)
        let formattedReturnDate = formatDate(date: returnDate.date)
        
        print("Origin IATA Code: \(originCode), Destination IATA Code: \(destinationIATACode)")
        print("Departure Date: \(formattedDepartureDate), Return Date: \(formattedReturnDate)")
        
        getAmadeusAccessToken { token in
            guard let token = token else {
                print("Failed to get Amadeus token")
                completion()
                return
            }
            print("Amadeus Token: \(token)")
            
            let dispatchGroup = DispatchGroup()
            
            // Fetch outbound flight (Origin -> Destination)
            dispatchGroup.enter()
            self.searchFlights(from: originCode, to: destinationIATACode, departureDate: formattedDepartureDate, returnDate: nil, token: token) { flightInfo in
                DispatchQueue.main.async {
                    
                    if let flightInfo = flightInfo {
                        self.flightData = "**Flight to \(destinationIATACode):**\n\(flightInfo)\n"
                    } else {
                        self.flightData = "No outbound flight available.\n"
                    }
                    print("Outbound flight fetched")
                    dispatchGroup.leave()
                }
            }
            
            // Fetch return flight (Destination -> Origin)
            dispatchGroup.enter()
            self.searchFlights(from: destinationIATACode, to: originCode, departureDate: formattedReturnDate, returnDate: nil, token: token) { flightInfo in
                DispatchQueue.main.async {
                    if self.flightData == nil { self.flightData = "" }
                    if let flightInfo = flightInfo {
                        self.flightData! += "\n**Return Flight:**\n\(flightInfo)"
                    } else {
                        self.flightData! += "\nNo return flight available."
                    }
                    print("Updated Flight Data: \(self.flightData ?? "No Data")")
                    dispatchGroup.leave()
                }
            }
            
            // Call completion when both flights are fetched
            dispatchGroup.notify(queue: .main) {
                print("Final Flight Data: \(self.flightData ?? "No Data")")
                completion()
            }
        }
    }

    
    func navigateToPlanDetails() {
        guard let vc = storyboard?.instantiateViewController(identifier: "ItineraryViewController") as? ItineraryViewController else { return }
        
        
        vc.flightData = self.flightData ?? "No flight data available"
        vc.hotelData = self.hotelData ?? "No hotel data available"
        vc.destinationName = self.destinationName
        vc.totalPrice = vc.calculateTotalPrice()
        
        vc.fromLocation = fromTxt.text ?? ""
        vc.toLocation = destinationName ?? ""
        vc.departureDate = departDate.date
        vc.returnDate = returnDate.date
        navigationController?.pushViewController(vc, animated: true)
        /*
         vc.flightData = self.flightData
         vc.hotelData = self.hotelData
         vc.destinationName = self.destinationName
         vc.updateLabels()
         */
    }
    
    func formatDate(date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
    
    func formatDuration(_ duration: String) -> String {
        var formattedDuration = duration.replacingOccurrences(of: "PT", with: "") // Remove "PT"
        
        formattedDuration = formattedDuration.replacingOccurrences(of: "H", with: "h ") // Replace "H" with "h "
        formattedDuration = formattedDuration.replacingOccurrences(of: "M", with: "m")  // Replace "M" with "m"

        return formattedDuration.trimmingCharacters(in: .whitespaces) // Remove extra spaces if any
    }
    
    func generateAPISignature(apiKey: String, apiSecret: String) -> String? {
        let unixTime = String(Int(Date().timeIntervalSince1970))  // Current UNIX timestamp
        let signatureBase = apiKey + apiSecret + unixTime

        // Perform first SHA256 hash
        guard let firstHash = sha256(signatureBase) else { return nil }

        // Perform second SHA256 hash
        return sha256(firstHash)
    }

    func sha256(_ input: String) -> String? {
        guard let data = input.data(using: .utf8) else { return nil }
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        data.withUnsafeBytes {
            _ = CC_SHA256($0.baseAddress, CC_LONG(data.count), &hash)
        }
        return hash.map { String(format: "%02x", $0) }.joined()
    }
    
    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        if identifier == "plan" {
            // Logic to prevent navigation
            print("Navigation prevented.")
            return false
        }
        return true // Allow other segues to proceed
    }
    
    func setupDatePickers() {
        let today = Date()
        let calendar = Calendar.current

        // Set minimum date for departure (1 day from today)
        let minDepartureDate = calendar.date(byAdding: .day, value: 3, to: today)
        departDate.minimumDate = minDepartureDate
        
        // Default return date is 3 days after today
        let defaultReturnDate = calendar.date(byAdding: .day, value: 8, to: today)
        returnDate.date = defaultReturnDate ?? today // Set default to 3 days later
        
        // Allow return date to be before default but not before today
        returnDate.minimumDate = today
    }

}
