//
//  PlaceMapView.swift
//  WeatherDashboardTemplate
//
//  Created by Kaveesha Fernando on 2025-12-22.
//

import SwiftUI
import MapKit

struct PlaceMapView: View {
    @AppStorage("selectedAttraction") private var selectedAttraction = ""
    @EnvironmentObject var vm: MainAppViewModel
    @Environment(\.verticalSizeClass) var vSizeClass
    
    var body: some View {
        NavigationStack{
            ScrollView{
                VStack{
                    //feature : 7
                    MapView(
                        cameraLat:  vm.visited.first?.latitude ?? 0.0,
                        cameraLon: vm.visited.first?.longitude ?? 0.0,
                    )
                    .frame(height: vSizeClass == .compact ? 220 : 350)
                    .cornerRadius(16)
                    .padding(.horizontal)
                    VStack (alignment: .leading){
                        //feature : 8
                        Text("Top 5 Tourist Attractions in \(vm.visited.first?.name ?? "")")
                            .padding(.horizontal)
                            .bold()
                        LazyVStack(alignment: .leading, spacing: 0) {
                            ForEach(vm.pois) { poi in
                                HStack(spacing: 8) {
                                    Image(systemName: "mappin.circle.fill")
                                        .foregroundStyle(.red)
                                        .frame(width: 12, height: 12)
                                    Text(poi.name)
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.white.opacity(0.5))
                                .cornerRadius(12)
                                .padding(.vertical, 2)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedAttraction = poi.name
                                    print(selectedAttraction)
                                }
                            }
                            
                        }
                        .padding(.horizontal)
                        
                    }}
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


#Preview {
    PlaceMapView()
}
