//
//  WeatherViewController.swift
//  Travel_Planner
//
//  Created by Lomi on 19/02/2025.
//

import UIKit

struct Condition: Decodable {
    let text: String
    let icon: String
}

struct Day: Decodable {
    let avgtemp_c: Double
    let condition: Condition
}

struct ForecastDay: Decodable {
    let date: String
    let day: Day
}

struct Forecast: Decodable {
    let forecastday: [ForecastDay]
}

struct WeatherResponse: Decodable {
    let forecast: Forecast
}

class WeatherCell: UITableViewCell {
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var conditionLabel: UILabel!
    @IBOutlet weak var tempLabel: UILabel!
    
}

class WeatherViewController: UIViewController,UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return forecastData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "WeatherCell", for: indexPath) as! WeatherCell
        let forecast = forecastData[indexPath.row]
        cell.dateLabel.text = "Date: \(forecast.date)"
        cell.tempLabel.text = "Temp: \(forecast.day.avgtemp_c)°C"
        cell.conditionLabel.text = forecast.day.condition.text
        
        if let url = URL(string: "https:\(forecast.day.condition.icon)") {
            let task = URLSession.shared.dataTask(with: url) { (data, response, error) in
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        cell.iconImageView.image = image
                    }
                }
            }
            task.resume()
        }
        return cell
    }
    
    var forecastData: [ForecastDay] = []
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var cityTextField: UITextField!
    @IBOutlet weak var resultLbl: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.tableView.delegate = self
        self.tableView.dataSource = self
        
        tableView.rowHeight = 150
        tableView.estimatedRowHeight = 150
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "WeatherCell")
        if cell == nil {
            print("WeatherCell is not registered properly!")
        } else {
            print("WeatherCell dequeued successfully!")
        }
        
        fetchWeather(for: "Dubai")
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @IBAction func fetchWeatherTapped(_ sender: Any) {
        guard let city = cityTextField.text, !city.isEmpty else {
            print("Please enter a city name")
            return
        }
        fetchWeather(for: city)
        resultLbl.text = "Search Results for: \(city)"
    }
    
    func fetchWeather(for city: String) {
        guard let url = URL(string: "https://api.weatherapi.com/v1/forecast.json?key=822dcdb526e14b9aada70641252505&q=\(city)&days=31") else { return }
        
        let task = URLSession.shared.dataTask(with: url) { (data, response, error) in
            guard let data = data else { return }
            
            do {
                let weatherResponse = try JSONDecoder().decode(WeatherResponse.self, from: data)
                self.forecastData = weatherResponse.forecast.forecastday
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            } catch {
                print(error)
            }
        }
        task.resume()
    }
    
}
