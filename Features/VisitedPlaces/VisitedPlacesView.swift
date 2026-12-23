//
//  VisitedPLacesView.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import SwiftUI
import SwiftData


struct VisitedPlacesView: View {
    @EnvironmentObject var vm: MainAppViewModel
    @Binding var selectedTab: Int
    @Environment(\.openURL) var openURL
    
    let utils = DateFormatterUtils()

    var body: some View {
        VStack{
            if vm.isLoading {
                ProgressView("Loading ...")
            }else if !vm.visited.isEmpty {
                VStack (alignment: .leading){
                    Text("Visited Places")
                        .font(.system(size: 25).bold())
                        .padding()
                    List(vm.visited){place in
                        VStack(alignment: .leading){
                            Text(place.name)
                                .font(Font.subheadline.bold())
                            HStack{
                                Text("Latitude: \(place.latitude)")
                                Text("Longtitude:  \(place.longitude)")
                            }
                            .foregroundStyle(Color.gray)
                            .font(Font.caption)
                        }
                        .onTapGesture {
                            Task {
                                do {
                                    try await vm.loadLocation(fromPlace: place)
                                    vm.placeLoadedSuccess = "\(place.name) loaded successfully."
                                    vm.showPlaceLoadedSuccess = true
                                    // switch to 1st tab
                                    await MainActor.run {selectedTab = 0
                                    }
                                } catch {
                                    print("Failed to load location:", error)
                                }
                            }
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                vm.delete(place: place)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        
                        .onLongPressGesture{
                            openGoogleSearch(for: place.name, openURL: openURL)
                        }
                        .listRowBackground(Color.white.opacity(0.5))
                    }
                    .listStyle(.plain)
                    .padding()
                }
                .alert("Place Loaded", isPresented: $vm.showPlaceLoadedSuccess) {
                    Button("OK", role: .cancel) {
                        vm.placeLoadedSuccess = ""
                        vm.showPlaceLoadedSuccess = false
                    }
                } message: {
                    Text(vm.placeLoadedSuccess)
                }
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.pastelLightBlue, Color.white]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }else {
                Text("No data available")
            }
        }
    }
    func openGoogleSearch(for placeName: String, openURL: OpenURLAction) {
        let query = placeName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? placeName
        if let url = URL(string: "https://www.google.com/search?q=\(query)") {
            openURL(url)
        }
    }
}

