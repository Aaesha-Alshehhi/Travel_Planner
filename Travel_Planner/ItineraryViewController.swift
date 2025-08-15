//
//  ItineraryViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 07/08/2025.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth

class ItineraryViewController: UIViewController {

    var flightData: String?
    var hotelData: String?
    var totalPrice: String?
    var destinationName: String?
    
    var fromLocation: String = ""
    var toLocation: String = ""
    var departureDate: Date = Date()
    var returnDate: Date = Date()
    
    
    @IBOutlet weak var itineraryTextView: UITextView!
    
    @IBOutlet weak var saveLbl: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        itineraryTextView.text = "Generating your itinerary..."
            generateItinerary()
    }
    
    @IBAction func saveItinerary(_ sender: Any) {
        saveItineraries()
        self.saveLbl.text = "Saving Complete!"
    }
    func generateItinerary() {
        // Format the dates
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        let departureDateFormatted = dateFormatter.string(from: departureDate)
        let returnDateFormatted = dateFormatter.string(from: returnDate)

        // Build the prompt
        var prompt = """
        You are a professional travel planner AI.

        Plan a detailed trip from \(fromLocation) to \(toLocation).

        Travel dates:
        - Departure: \(departureDateFormatted)
        - Return: \(returnDateFormatted)

        Consider the following:
        - Include weather forecasts for each day at the destination and explain how it may affect activities.
        - Suggest cost-effective activities, transportation, and dining options.
        - Use the cheapest available flights and hotels from provided data.
        - Provide sightseeing suggestions (landmarks, cultural spots, hidden gems).
        - Include tips for safety, local customs, and money-saving.
        - Suggest the best time of day for each activity based on weather and local schedules.
        - Ensure the trip feels balanced between relaxation and exploration.

        Required output:
        - Day-by-day itinerary
        - Morning, afternoon, and evening activities
        - Estimated daily expenses
        - Final total price in AED at the end

        """

        if let destination = destinationName {
            prompt += "\nDestination details: \(destination)."
        }
        if let flight = flightData {
            prompt += "\nFlight details (cheapest option): \(flight)."
        }
        if let hotel = hotelData {
            prompt += "\nHotel info (cheapest suitable option): \(hotel)."
        }
        if let price = totalPrice {
            prompt += "\nTotal price of the flight and hotel: \(price) AED."
        }

        print(prompt)
        
        // Prepare API request
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=AIzaSyCvq5aqsgfy97jgB9m5f28PwvsL2MCFMqQ") else {
            print("Invalid URL")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt]
                    ]
                ]
            ]
        ]

        guard let httpBody = try? JSONSerialization.data(withJSONObject: requestBody) else {
            print("Failed to serialize request body")
            return
        }

        request.httpBody = httpBody

        // Send the request
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Request error: \(error)")
                return
            }

            guard let data = data else {
                print("No data received")
                return
            }

            // DEBUG: Print full raw response
            if let raw = String(data: data, encoding: .utf8) {
                print("Raw response:\n\(raw)")
            }

            // Try parsing the JSON
            do {
                let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
                if let candidates = json?["candidates"] as? [[String: Any]],
                   let content = candidates.first?["content"] as? [String: Any],
                   let parts = content["parts"] as? [[String: Any]],
                   let itineraryText = parts.first?["text"] as? String {
                    
                    DispatchQueue.main.async {
                        //if let attributedText = try? AttributedString(markdown: itineraryText) {
                            //self.itineraryTextView.attributedText = NSAttributedString(attributedText)
                        //} else {
                        self.itineraryTextView.text = self.removeMarkdownSymbols(markdown: itineraryText)
                        //}
                    }
                } else {
                    print("Response structure unexpected. JSON:\n\(String(describing: json))")
                }
            } catch {
                print("JSON parse error: \(error)")
            }
            
        }
        task.resume()
    }

    func saveItineraries() {
        guard let user = Auth.auth().currentUser else {
            print("No user logged in")
            return
        }

        guard let markdownText = itineraryTextView.text, !markdownText.isEmpty else {
            print("No text to save")
            return
        }

        let db = Firestore.firestore()
        let userId = user.uid
        let notesRef = db.collection("users").document(userId).collection("notes")

        let timestamp = Timestamp(date: Date())
        let docID = "Note_\(timestamp.seconds)" // unique document ID based on timestamp

        let noteData: [String: Any] = [
            "content": markdownText,
            "createdAt": timestamp
        ]

        notesRef.document(docID).setData(noteData) { error in
            if let error = error {
                print("Error saving note: \(error.localizedDescription)")
            } else {
                print("Note saved successfully with ID: \(docID)")
            }
        }
    }

    
    //************************
    func calculateTotalPrice() -> String {
        // Extract flight prices correctly
        let outboundPrice = extractPrice(from: flightData)
        let returnPrice = extractPrice(from: flightData, isReturn: true)
        let hotelPrice = extractPrice(from: hotelData)

        // Calculate number of hotel nights
        let nights = calculateHotelNights()

        // Ensure calculations are done correctly
        let totalCost = outboundPrice + returnPrice + (hotelPrice * Double(nights))

        print("Outbound: \(outboundPrice) AED, Return: \(returnPrice) AED, Hotel: \(hotelPrice) AED x \(nights) nights = \(totalCost) AED")

        let formattedPrice = String(format: "%.2f", totalCost)
        return "\(formattedPrice) AED"
    }


    // Extract Prices from Flight & Hotel Data
    func extractPrice(from text: String?, isReturn: Bool = false) -> Double {
        guard let text = text, !text.isEmpty else { return 0.0 }

        // Improved regex to match "Price: XXXX.XX AED/USD/..."
        let regex = try? NSRegularExpression(pattern: "Price:\\s*(\\d+(\\.\\d+)?)\\s*(AED|USD|EUR|GBP|JPY|JOD|CNY|INR|CAD|AUD)?", options: [])
        let matches = regex?.matches(in: text, range: NSRange(text.startIndex..., in: text))

        var extractedPrices: [(price: Double, currency: String?)] = []

        for match in matches ?? [] {
            let priceString = (text as NSString).substring(with: match.range(at: 1)) // Extract price
            let currencyString = match.range(at: 3).location != NSNotFound ? (text as NSString).substring(with: match.range(at: 3)) : nil // Extract currency

            if let price = Double(priceString) {
                extractedPrices.append((price, currencyString))
            }
        }

        // Ensuring correct price selection
        if isReturn {
            return extractedPrices.count > 1 ? convertToAED(price: extractedPrices.last?.price ?? 0.0, currency: extractedPrices.last?.currency) : 0.0
        } else {
            return extractedPrices.first != nil ? convertToAED(price: extractedPrices.first!.price, currency: extractedPrices.first!.currency) : 0.0
        }
    }


    func convertToAED(price: Double, currency: String?) -> Double {
        guard let currency = currency else { return price } // Assume AED if no currency found

        let exchangeRates: [String: Double] = [
            "AED": 1.0,   // UAE Dirham
            "USD": 3.67,  // US Dollar
            "EUR": 4.00,  // Euro
            "GBP": 4.67,  // British Pound
            "JPY": 0.025, // Japanese Yen
            "JOD": 5.18,  // Jordanian Dinar
            "CNY": 0.51,  // Chinese Yuan
            "INR": 0.044, // Indian Rupee
            "CAD": 2.71,  // Canadian Dollar
            "AUD": 2.42   // Australian Dollar
        ]

        if let rate = exchangeRates[currency] {
            let convertedPrice = price * rate
            print("Converted \(price) \(currency) → \(convertedPrice) AED")
            return convertedPrice
        } else {
            print("Unknown currency: \(currency). Assuming AED.")
            return price // If unknown, assume it's already AED
        }
    }


    // Calculate the Number of Nights Based on Check-in & Check-out Dates
    func calculateHotelNights() -> Int {
        let calendar = Calendar.current

        guard let checkIn = UserDefaults.standard.object(forKey: "checkInDate") as? Date,
              let checkOut = UserDefaults.standard.object(forKey: "checkOutDate") as? Date else {
            return 1 // Default to 1 night if dates are missing
        }

        let components = calendar.dateComponents([.day], from: checkIn, to: checkOut)
        return max(components.day ?? 1, 1) // Ensure at least 1 night
    }
    //************************

    func removeMarkdownSymbols(markdown: String) -> String {
        var text = markdown.replacingOccurrences(of: "\\*\\*", with: "", options: .regularExpression)
        text = text.replacingOccurrences(of: "\\*", with: "", options: .regularExpression)
        return text
    }

}
