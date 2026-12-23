//
//  NavBarView.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 19/10/2025.
//

//WBS: https://docs.google.com/spreadsheets/d/16ZEFULdqyI3gH9n3pBBCNljmjNZvK7ZS9dPPmDigR4c/edit?gid=0#gid=0

import SwiftUI
import SwiftData

struct NavBarView: View {
    @EnvironmentObject var vm: MainAppViewModel
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(
                gradient: Gradient(colors: [Color.pastelLightBlue, Color.white]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
               
                // 🔍 Search Bar
                HStack(spacing: 12) {

                    TextField("Search location", text: $vm.query)
                        .textFieldStyle(.plain)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 12)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .submitLabel(.search)
                        .onSubmit {
                            vm.submitQuery()
                        }

                    Button {
                        vm.submitQuery()
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(Color.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal)
                
                TabView(selection: $selectedTab){
                    
                    CurrentWeatherView()
                        .tabItem { Label("Now", systemImage: "sun.max.fill") }
                        .tag(0)
                    
                    ForecastView()
                        .tabItem { Label("Forecast", systemImage: "calendar") }
                        .tag(1)
                    
                    PlaceMapView()
                        .tabItem { Label("Map", systemImage: "map") }
                        .tag(2)
                    
                    VisitedPlacesView(selectedTab: $selectedTab)
                        .tabItem { Label("Saved", systemImage: "globe") }
                        .tag(3)
                }
                
            }
        }
        
        .frame(maxWidth: .infinity,maxHeight: .infinity, alignment: .top)

        .overlay {
            if vm.isLoading {
                ProgressView("Loading…")
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .alert(item: $vm.appError) { error in
            Alert(
                title: Text("Error"),
                message: Text(error.localizedDescription),
                dismissButton: .default(Text("OK"))
            )
        }
        .alert("Success", isPresented: $vm.showSuccessAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(vm.appSuccess)
        }
        .alert("Success", isPresented: $vm.showPlaceLoadedSuccess) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(vm.placeLoadedSuccess)
        }
    }
}
