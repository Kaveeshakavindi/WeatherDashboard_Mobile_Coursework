//
//  ParamsCard.swift
//  WeatherDashboardTemplate
//
//  Created by Kaveesha Fernando on 2025-12-06.
//

import SwiftUI

struct ParamsCard: View {
    var value: String
    var type: String
    var body: some View {
        VStack (alignment: .leading){
            HStack(spacing: 20 ){
                switch type {
                case "pressure":
                    Image(systemName: "barometer")
                        .resizable()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(.blue)
                    HStack {
                        Text("Pressure")
                        Spacer()
                        Text("\(value) hPa")
                            .fontWeight(.bold)
                    }
                case "sunrise":
                    Image(systemName: "sunrise")
                        .resizable()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(.blue)
                    HStack {
                        Text("Sunrise")
                        Spacer()
                        Text(value)
                            .fontWeight(.bold)
                    }
                case "sunset":
                    Image(systemName: "sunset")
                        .resizable()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(.blue)
                    HStack {
                        Text("Sunset")
                        Spacer()
                        Text(value)
                            .fontWeight(.bold)
                    }
                default:
                    EmptyView()
                }
                Spacer()
            }
        }
        .frame(maxWidth: .infinity)
        
    }
}

