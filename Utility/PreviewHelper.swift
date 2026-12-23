//
//  PreviewHelper.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 19/10/2025.
//

import Foundation
import SwiftData

extension ModelContainer {
    static var preview: ModelContainer {
        do {
            // all models used in SwiftData
            let schema = Schema([Place.self, AnnotationModel.self])
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create preview container: \(error)")
        }
    }
}
