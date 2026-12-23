//
//  NetworkingService.swift
//  WeatherDashboardTemplate
//
//  Created by Kaveesha Fernando on 2025-11-25.
//

import Foundation

protocol NetworkingService{
    @MainActor
    func CurrentWeather(lat: Double, lon: Double) async throws -> CurrentWeatherResponse
}
