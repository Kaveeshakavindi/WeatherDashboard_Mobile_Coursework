//
//  ForecastView.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import SwiftUI
import Charts
import SwiftData
import SwiftUI
import Charts


struct ForecastView: View {
    @EnvironmentObject var vm: MainAppViewModel
    @State private var selectedDay: daily?
    let utils = DateFormatterUtils()


    var body: some View {
        NavigationStack {
            VStack (alignment: .leading){
                if vm.isLoading {
                    ProgressView("Loading ...")
                }else if let weather = vm.currentWeather {
                    
                    // 1. Build the chart data model: take the first 8 forecast days and
                    var chartData: [TempData] {
                        weather.daily.prefix(8).flatMap { day in
                            [
                                TempData(
                                    time: utils.convertInttoDate(day.dt ?? 0),
                                    type: "High",
                                    value: utils.convertToCelsiusDouble(day.temp.max ?? 0.0),
                                    category: .from(temp: utils.convertToCelsiusDouble(day.temp.max ?? 0.0))
                                )
                            ]
                        }
                    }
                    //----------------------------------
                    // Daily highs and lows
                    // 06/12/2025
                    // feature : 4
                    //----------------------------------
                    ScrollView{
                        VStack(alignment: .leading){
                            Text("8 Day Forecast - \(vm.activePlaceName)")
                                .font(.system(size: 24))
                                .padding(.horizontal)
                                .padding(.vertical)
                            VStack(alignment: .leading){
                                //2. chart displaying 8 day forecast
                                Chart(chartData) { item in
                                    BarMark(
                                        x: .value("Day", item.time, unit: .day),
                                        y: .value("Temperature", item.value)
                                    )
                                    .foregroundStyle(item.category.color)
                                }
                                Spacer()
                            }
                            // 3. Customize x-axis to show abbreviated weekday labels (e.g. "Mon")
                            .chartXAxis {
                                AxisMarks(values: .stride(by: .day)) { value in
                                    AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                                    AxisGridLine()
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 220, idealHeight: 250, maxHeight: 300)
                            .padding()
                            .background(.white)
                            .cornerRadius(20)
                            .shadow(color: Color.gray.opacity(0.2), radius: 8, x: 0, y: 4)
                            
                            //----------------------------------
                            // Detailed daily summary
                            // 06/12/2025
                            // feature : 5
                            //----------------------------------
                            VStack(alignment: .leading){
                                Text("Detailed Daily Summary")
                                    .bold()
                                    .padding(.vertical)
                                
                                // 4. Lazily render one row per forecast day, showing date,
                                LazyVStack(alignment: .leading, spacing: 0) {
                                    ForEach(weather.daily) { day in
                                        let date = DateFormatterUtils.formattedDateWithWeekdayMonthAndDay(from: TimeInterval(day.dt ?? 0))
                                        let celciusTempHigh = Int(utils.convertToCelsiusDouble(day.temp.max ?? 0.0))
                                        let celciusTempMin = Int(utils.convertToCelsiusDouble(day.temp.min ?? 0.0))
                                        
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(date)
                                                .fontWeight(.semibold)
                                                .font(.system(size: 15))
                                            Text(day.summary ?? "")
                                                .foregroundStyle(Color.gray)
                                            HStack {
                                                Text("Low: \(celciusTempMin)")
                                                Text("High: \(celciusTempHigh)")
                                            }
                                            .font(.caption)
                                        }
                                        .padding(.vertical, 8)
                                        .padding(.horizontal, 12)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(Color.white.opacity(0.5))
                                        .cornerRadius(12)
                                        .padding(.vertical, 2)
                                        .contentShape(Rectangle())
                                        
                                        // 5. Tapping a row selects that day, which triggers the sheet below
                                        .onTapGesture {
                                            selectedDay = day
                                        }
                                    }
                                }
                                .padding(.horizontal)
                                
                                // 6. Present a modal sheet with full weather detail for the tapped day
                                .sheet(item: $selectedDay) { day in
                                    let pressure = day.pressure ?? 0
                                    let sunrise = utils.convertTime(day.sunrise ?? 0)
                                    let sunset = utils.convertTime(day.sunset ?? 0)
                                    
                                    let date_dt = utils.convertInttoDate(day.dt ?? 0)
                                    
                                    // 7. Resolve which single temperature value to show, (enhancement)
                                    let (temperature, tempC) = DayTimeCategory.current(day: day, utils: utils, date: date_dt)
                                    
                                    ScrollView{
                                        ZStack (alignment: .top){
                                            LinearGradient(
                                                gradient: Gradient(colors: [Color.pastelLightBlue, Color.white]),
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                            .ignoresSafeArea()
                                            VStack(alignment: .leading) {
                                                
                                                // 8. Dismiss button closes the sheet by clearing the selection
                                                Button("Dismiss") {
                                                    selectedDay = nil
                                                }
                                                .foregroundColor(.black)
                                                .padding(.horizontal, 20)
                                                .padding(.vertical, 10)
                                                .background(Color.white)
                                                .cornerRadius(50)
                                                .padding(.horizontal)
                                                .padding(.vertical)
                                                
                                                // 9. Reuse the shared weather card to show full detail for the selected day in the sheet
                                                CurrentWeatherCard(
                                                    temp: temperature,
                                                    description: day.weather.first?.description ?? "",
                                                    min: "\(utils.convertToCelsius(day.temp.min ?? 0.0))°",
                                                    max: "\(utils.convertToCelsius(day.temp.max ?? 0.0))°",
                                                    icon: weather.hourly.first?.weather.first?.icon ?? "",
                                                    pressure: pressure,
                                                    sunrise: sunrise,
                                                    sunset: sunset,
                                                    tempC: tempC,
                                                    vm: vm,
                                                    date: date_dt
                                                )
                                            }
                                            .frame(maxWidth: .infinity)
                                        }
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                } else {
                    Text("No weather data available")
                    
                }
            }
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.pastelLightBlue, Color.white]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
}

