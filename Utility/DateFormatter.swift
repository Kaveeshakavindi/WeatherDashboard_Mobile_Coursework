//  DateFormatter.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 19/10/2025.
//
import Foundation
import SwiftUI

class DateFormatterUtils {
    static let shared: DateFormatter = {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd-MM-yyyy HH:mm:ss"
        return dateFormatter
    }()

    static let shortDateFormat: DateFormatter = {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yyyy"
        return dateFormatter
    }()

    static let timeFormat: DateFormatter = {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm:ss"
        return dateFormatter
    }()

    static let customFormat: DateFormatter = {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        return dateFormatter
    }()

    static func formattedDate(from timestamp: Int, format: String) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = format
        return dateFormatter.string(from: date)
    }

    static func formattedCurrentDate(format: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = format
        return dateFormatter.string(from: Date())
    }

    static func formattedDateWithStyle(from timestamp: Int, style: DateFormatter.Style) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = style
        return dateFormatter.string(from: date)
    }

    static func formattedDate12Hour(from timestamp: TimeInterval) -> String {
            let date = Date(timeIntervalSince1970: timestamp)
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "hh:mm a"
            return dateFormatter.string(from: date)
    }

    static func formattedDateWithDay(from timestamp: TimeInterval) -> String {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "hh a E"
            let dateString = dateFormatter.string(from: Date(timeIntervalSince1970: timestamp))
            return dateString
    }

    static func formattedDateWithWeekdayAndDay(from timestamp: TimeInterval) -> String {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "EEEE dd"
            return dateFormatter.string(from: Date(timeIntervalSince1970: timestamp))
    }


    static func formattedDateTime(from timestamp: TimeInterval) -> String {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "EEEE, MMM dd, yyyy 'at' HH:mm"
            return dateFormatter.string(from: Date(timeIntervalSince1970: timestamp))
    }
    
    //----------------------------------------------------
    // return date in format Day, month(3) date
    // 06/12/2025
    //----------------------------------------------------
    static func formattedDateWithWeekdayMonthAndDay(from timestamp: TimeInterval) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMM dd"
        return dateFormatter.string(from: Date(timeIntervalSince1970: timestamp))
    }

    //----------------------------------------------------
    // extract only city from timezone
    // 08/01/2025
    //----------------------------------------------------
    func extractCity(timezone: String) -> String {
        let city = timezone.split(separator: "/").last!
        return String(city)
    }
    
    //----------------------------------------------------
    // convert time int into readable format
    // 08/01/2025
    //----------------------------------------------------
    func convertTime(_ time: Int) -> String {
        let timestamp = time
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))

        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        formatter.timeZone = .current

        let readableTime = formatter.string(from: date)
        return readableTime
    }
    
    //----------------------------------------------------
    // convert dt in Int into Date
    // 08/01/2025
    //----------------------------------------------------
    func convertInttoDate(_ dt: Int) -> Date {
        let date = Date(timeIntervalSince1970: TimeInterval(dt))
        return date
    }
    
    //----------------------------------------------------
    // get day given the date
    // 08/01/2025
    //----------------------------------------------------
    func getDayName(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    //----------------------------------------------------
    // convert kelvin to celcius -> int
    // 08/01/2025
    //----------------------------------------------------
    func convertToCelsius(_ kelvin: Double) -> Int {
        return Int(kelvin - 273.15)
    }
    
    //----------------------------------------------------
    // convert kelvin to celcius -> Double
    // 08/01/2025
    //----------------------------------------------------
    func convertToCelsiusDouble(_ kelvin: Double) -> Double {
        return Double(kelvin - 273.15)
    }
   
}

