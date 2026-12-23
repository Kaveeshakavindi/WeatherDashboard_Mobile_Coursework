//
//  CurrentWeatherCard.swift
//  WeatherDashboardTemplate
//
//  Created by Kaveesha Fernando on 2025-11-26.
//

import SwiftUI

struct CurrentWeatherCard: View {
    let temp: Int
    let description: String
    let min: String
    let max: String
    let icon: String
    let pressure : Int
    let sunrise: String
    let sunset: String
    let tempC: Double
    let vm: MainAppViewModel
    let date: Date
    
    var body: some View {
        
        VStack{
            HStack {
                Text(vm.visited.first?.name ?? "")
                    .foregroundColor(.black)
                    .font(.system(size: 25, weight: .black))
                Spacer()
                Text(DateFormatterUtils.formattedDateTime(from: date.timeIntervalSince1970))
                    .foregroundColor(.gray)
                    .font(.system(size: 16, weight: .medium))
            }
            VStack (alignment: .leading, spacing: 20){
                VStack(alignment: .leading, spacing: 5){
                    HStack{
                        Text("\(temp)°C")
                            .foregroundColor(.black)
                            .font(.system(size: 50))
                            .fontWeight(.heavy)
                        Spacer()
                        AsyncImage(url: URL(string: "https://openweathermap.org/img/wn/\(icon)@2x.png")) { image in
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(width: 150, height: 150)
                        } placeholder: {
                            ProgressView()
                                .frame(width: 150, height: 150)
                        }
                    }
                    Text("\(description.capitalized)")
                        .foregroundColor(.black)
                        .font(.subheadline.bold())
                    HStack{
                        Chip(icon: "arrow.up", value: max)
                        Chip(icon: "arrow.down", value: min)
                    }
                    .foregroundStyle(.black)
                }
                Divider()
                VStack(alignment: .leading) {
                    Text("Details")
                        .font(Font.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.gray)
                    ParamsCard(value: "\(pressure)", type: "pressure")
                    ParamsCard(value: "\(sunrise)", type: "sunrise")
                    ParamsCard(value: "\(sunset)", type: "sunset")
                }
                let category = WeatherAdviceCategory.from(temp: tempC)
                HStack{
                    Image(systemName: category.icon)
                        .resizable()
                        .frame(width: 30, height: 30)
                        .foregroundStyle(category.color)
                    Text(category.adviceText)
                        .font(.subheadline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(category.color.opacity(0.3))
                .cornerRadius(20)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(.white.opacity(0.5))
            .cornerRadius(20)
            .shadow(color: Color.gray.opacity(0.2), radius: 8, x: 0, y: 4)
        }
        .padding()
    }
}


