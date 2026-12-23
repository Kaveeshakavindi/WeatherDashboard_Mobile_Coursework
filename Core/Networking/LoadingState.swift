//
//  LoadingState.swift
//  WeatherDashboardTemplate
//
//  Created by Kaveesha Fernando on 2025-11-25.
//

import Foundation

enum LoadingState<Value: Equatable>: Equatable {
    case idle
    case loading
    case loaded(Value)
    case error(String)
}
