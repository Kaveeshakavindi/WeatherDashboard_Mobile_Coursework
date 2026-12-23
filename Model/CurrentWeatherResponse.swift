//
//  WeatherResponse.swift
//  WeatherDashboardTemplate
//
//  Created by Kaveesha Fernando on 2025-11-25.
//


import Foundation

//current weather response
struct CurrentWeatherResponse: Codable, Equatable{
    let hourly: [Hourly]
    let daily: [daily]
}

struct Hourly: Codable, Identifiable, Equatable{
    var id: Int { dt ?? 0 }
    let dt : Int?
    let temp : Double?
    let weather: [WeatherRes]
}

struct WeatherRes: Codable, Identifiable, Equatable{
    let id: Int?
    let description: String?
    let icon: String?
}

struct daily: Codable, Identifiable, Equatable{
    var id: Int { dt ?? 0 }
    let dt : Int?
    let sunrise: Int?
    let sunset: Int?
    let summary: String?
    let temp: temp
    let pressure: Int?
    let weather: [WeatherRes]
}

struct temp: Codable, Equatable{
    let day: Double?
    let min: Double?
    let max: Double?
    let night: Double?
    let eve: Double?
    let morn: Double?
}


