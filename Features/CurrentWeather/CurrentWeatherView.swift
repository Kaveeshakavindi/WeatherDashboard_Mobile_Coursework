//
//  CurrentWeatherView.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import SwiftUI

struct CurrentWeatherView: View {
    @EnvironmentObject var vm: MainAppViewModel
    let utils = DateFormatterUtils()
    
    var body: some View {
        NavigationStack{
            ZStack (alignment: .center){
                LinearGradient(
                    gradient: Gradient(colors: [Color.pastelLightBlue, Color.white]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                if vm.isLoading {
                    ProgressView("Loading ...")
                }else if let weather = vm.currentWeather {
                    ScrollView{
                        let pressure = weather.daily.first?.pressure ?? 0
                        let sunrise = utils.convertTime(weather.daily.first?.sunrise ?? 0)
                        let sunset = utils.convertTime(weather.daily.first?.sunset ?? 0)
                        let tempC = utils.convertToCelsiusDouble(weather.hourly.first?.temp ?? 0.0)
                        let temp = utils.convertToCelsius(weather.hourly.first?.temp ?? 0.0)
                        
                        CurrentWeatherCard(
                            temp: temp,
                            description: weather.hourly.first?.weather.first?.description ?? "",
                            min: "\(utils.convertToCelsius(weather.daily.first?.temp.min ?? 0.0))°",
                            max: "\(utils.convertToCelsius(weather.daily.first?.temp.max ?? 0.0))°",
                            icon: weather.hourly.first?.weather.first?.icon ?? "",
                            pressure: pressure,
                            sunrise: sunrise,
                            sunset: sunset,
                            tempC: tempC,
                            vm: vm,
                            date: Date()
                        )
                    }
                }
                else {
                    Text("No weather data available")
                }
            }
        }
    }
}



