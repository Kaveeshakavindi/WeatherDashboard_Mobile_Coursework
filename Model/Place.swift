//
//  Place.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import SwiftData
import CoreLocation

@Model
final class Place {
    @Attribute(.unique) var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var lastUsedAt: Date
    var pois: [AnnotationModel] //03/01/2025 : enhancement

    init(
        id: UUID = UUID(),
        name: String,
        latitude: Double,
        longitude: Double,
        pois: [AnnotationModel] //03/01/2025 : enhancement
    ) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.lastUsedAt = .now
        self.pois = pois //03/01/2025 : enhancement
    }
}

@Model
final class AnnotationModel: Identifiable {
    var id: UUID = UUID()
    var name: String
    var latitude: Double
    var longitude: Double


    init(name: String, latitude: Double, longitude: Double ) {
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
    }

}
