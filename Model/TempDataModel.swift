//
//  TempDataModel.swift
//  WeatherDashboardTemplate
//
//  Created by Kaveesha Fernando on 2025-12-25.
//

import Foundation

struct TempData: Identifiable, Hashable {
    let id = UUID()
    let time: Date
    let type: String
    let value: Double
    let category: WeatherAdviceCategory
}
