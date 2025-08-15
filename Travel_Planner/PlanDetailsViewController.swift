//
//  PlanDetailsViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 19/02/2025.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth

class PlanDetailsViewController: UIViewController {
    
    @IBOutlet weak var flightLbl: UILabel!
    @IBOutlet weak var hotelLbl: UILabel!
    @IBOutlet weak var totalPriceLbl: UILabel!
    @IBOutlet weak var saveLbl: UILabel!
    var flightData: String?
    var hotelData: String?
    var totalPrice: String?
    var destinationName: String?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        print("PlanDetailsViewController Loaded")

            // Set default "Loading..." message
            flightLbl.text = "Loading flight data..."
            hotelLbl.text = "Loading hotel data..."
            totalPriceLbl.text = "Calculating total price..."

            // Fetch updated data after a short delay (simulating network requests)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.updateLabels()
        }
        
    }
    
    @IBAction func onSaveClick(_ sender: Any) {
        saveTravelPlan()
    }
    
    func updateLabels() {
        print("Flight Data: \(flightData ?? "No flight data")")
        print("Hotel Data: \(hotelData ?? "No hotel data")")
        print("Calculating total price...")

        flightLbl.text = flightData ?? "No flight data available"
        hotelLbl.text = hotelData ?? "No hotel data available"
        totalPriceLbl.text = calculateTotalPrice()
    }
    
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

    
    func extractTotalPrice() -> Double {
        guard let text = totalPriceLbl.text else { return 0.0 }

        let regex = try? NSRegularExpression(pattern: "\\d+(\\.\\d+)?")
        let matches = regex?.matches(in: text, range: NSRange(text.startIndex..., in: text))

        if let match = matches?.first {
            let priceString = (text as NSString).substring(with: match.range)
            return Double(priceString) ?? 0.0
        }

        return 0.0
    }

    func saveTravelPlan() {
        guard let user = Auth.auth().currentUser else {
            print("No user logged in")
            return
        }

        let db = Firestore.firestore()
        let userId = user.uid
        let userPlansRef = db.collection("users").document(userId).collection("travelPlans")

        // Fetch Existing Plans to Avoid Duplicates
        userPlansRef.getDocuments { snapshot, error in
            if let error = error {
                print("Error checking existing plans: \(error.localizedDescription)")
                return
            }

            let existingPlanNames = snapshot?.documents.map { $0.documentID } ?? []

            // Find the next available plan number (Plan 1, Plan 2, ... )
            var planNumber = 1
            while existingPlanNames.contains("Plan \(planNumber) (\(self.destinationName ?? "Unknown"))") {
                planNumber += 1
            }

            var finalPlanName = "Plan \(planNumber) (\(self.destinationName ?? "Unknown"))"

            // Check if plan with this name exists, add _1, _2 if necessary
            var counter = 1
            while existingPlanNames.contains(finalPlanName) {
                finalPlanName = "Plan \(planNumber)_\(counter) (\(self.destinationName ?? "Unknown"))"
                counter += 1
            }

            // Create Firestore Document with Unique Plan Name
            let travelPlanRef = userPlansRef.document(finalPlanName)
            let travelPlanData: [String: Any] = [
                "destination": self.destinationName ?? "Unknown",
                "flightTo": self.flightData ?? "No flight data available",
                "returnFlight": self.flightData ?? "No return flight available",
                "hotel": self.hotelData ?? "No hotel data available",
                "totalPrice": Double(String(format: "%.2f", self.extractTotalPrice())) ?? 0.00,
                "checkInDate": UserDefaults.standard.object(forKey: "checkInDate") as? Date ?? Date(),
                "checkOutDate": UserDefaults.standard.object(forKey: "checkOutDate") as? Date ?? Date().addingTimeInterval(86400),
                "createdAt": Timestamp(date: Date()) // Store when the plan was created
            ]
            // Save the travel plan in Firestore
            travelPlanRef.setData(travelPlanData) { error in
                if let error = error {
                    print("Error saving travel plan: \(error.localizedDescription)")
                } else {
                    print("Travel plan saved successfully as: \(finalPlanName)")
                    self.saveLbl.text = "Saving Complete!"
                }
            }
        }
    }
}
