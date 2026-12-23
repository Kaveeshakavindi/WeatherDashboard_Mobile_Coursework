//
//  Chip.swift
//  WeatherDashboardTemplate
//
//  Created by Kaveesha Fernando on 2025-12-22.
//

import SwiftUI

struct Chip: View {
    var icon: String
    var value: String
    var body: some View {
        VStack{
            Label(value, systemImage: icon)
                .padding(.vertical, 7)
                .padding(.horizontal, 20)
                .foregroundStyle(.red)
                .bold()
                .font(.system(size: 15))
                .background(Color.red.opacity(0.1))
                .cornerRadius(20)
        }
    }
}
