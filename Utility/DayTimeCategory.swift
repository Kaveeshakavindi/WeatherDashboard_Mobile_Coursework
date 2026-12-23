//
//  DayTimeCategory.swift
//  WeatherDashboardTemplate
//
//  Created by Kaveesha Fernando on 2026-07-05.
//

import Foundation

enum DayTimeCategory: String, Codable {
    case morning
    case afternoon
    case evening
    case night

    static func current(day: daily, utils: DateFormatterUtils, date: Date) -> (Int, Double) {
        let hour = Calendar.current.component(.hour, from: date)

        switch hour {
        case 5..<12:
            return (utils.convertToCelsius(day.temp.morn ?? 0.0),
                    utils.convertToCelsiusDouble(day.temp.morn ?? 0.0))
        case 12..<17:
            return (utils.convertToCelsius(day.temp.day ?? 0.0),
                    utils.convertToCelsiusDouble(day.temp.day ?? 0.0))
        case 17..<21:
            return (utils.convertToCelsius(day.temp.eve ?? 0.0),
                    utils.convertToCelsiusDouble(day.temp.eve ?? 0.0))
        default:
            return (utils.convertToCelsius(day.temp.night ?? 0.0),
                    utils.convertToCelsiusDouble(day.temp.night ?? 0.0))
        }
    }
}
