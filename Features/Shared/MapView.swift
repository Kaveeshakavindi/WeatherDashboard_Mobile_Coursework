//
//  Map.swift
//  WeatherDashboardTemplate
//
//  Created by Kaveesha Fernando on 2025-12-22.
//

import SwiftUI
import MapKit



struct MapView: View {
    var cameraLat: Double
    var cameraLon: Double
    let locationManager = CLLocationManager()
    
    @State private var lookAroundView: MKLookAroundScene?
    @State private var showLookAroundView = false
    @State private var route : MKRoute?
    @State private var isTapped: Bool = false
    @Environment(\.openURL) var openURL
    
    let utils = DateFormatterUtils()
    
    
    @AppStorage("selectedAttraction") private var selectedAttraction = ""
    
    @EnvironmentObject var vm: MainAppViewModel
    
    var body: some View {
        //----------------------------------------------
        // 25/12/2025
        // feature : 9
        //-----------------------------------------------
        Map(position: $vm.cameraPosition, content: {
            
            // 1. Read the current list of points of interest (POIs) from the view model
            let attractions : [AnnotationModel] = vm.pois
            ForEach(attractions) { attraction in
                
                // 2. Build the map coordinate for this attraction from its stored lat/lon
                let coordinate = CLLocationCoordinate2D(latitude: attraction.latitude, longitude: attraction.longitude)
                Annotation(attraction.name, coordinate: coordinate, anchor: .bottom){
                    
                    // 3. Render the pin icon for the attraction
                    Image(systemName: "mappin")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .padding(7)
                        .background(.red.gradient, in: .circle)
                    
                    // 4. Long-press context menu action: search this attraction on Google
                        .contextMenu{
                            Button("Google search", systemImage: "magnifyingglass"){
                                // feature : 11
                                openGoogleSearch(for: attraction.name, openURL: openURL)
                            }
                        }
                    
                    // 5. Tap action: recenter/focus the map camera on this pin
                        .onTapGesture {
                            vm.focus(on: coordinate)
                            print("focus")
                        }
                }
            }
            
            // 6. Show the user's own live location on the map
            UserAnnotation()
            
            // 7. If a route has been calculated, draw it as a red polyline overlay
            if let route = route{
                MapPolyline(route)
                    .stroke(.red, lineWidth: 5)
            }
        })
        
        // 8. Whenever the persisted "selectedAttraction" changes (eg: tapped from the list),
        //    look up its coordinates and animate the camera to focus on it
        .onChange(of: selectedAttraction) {
            let selectedPOI = vm.pois.first { $0.name == selectedAttraction }
            let centerCoordinates = CLLocationCoordinate2D(
                latitude: selectedPOI?.latitude ?? cameraLat,
                longitude: selectedPOI?.longitude ?? cameraLon
            )

            withAnimation {
                vm.cameraPosition = .region(
                    MKCoordinateRegion(
                        center: centerCoordinates,
                        latitudinalMeters: vm.latMeters,
                        longitudinalMeters: vm.lonMeters
                    )
                )
            }
        }

        // 9. Enable the "Look Around" street-view style viewer when triggered
        .lookAroundViewer(isPresented: $showLookAroundView, initialScene: lookAroundView)
        
        // 10. Add standard map controls (location button, compass, pitch toggle, scale)
        .mapControls{
            MapUserLocationButton()
            MapCompass()
            MapPitchToggle()
            MapScaleView()
        }
        
        // 11. Use the standard (non-satellite, non-hybrid) map style
        .mapStyle(.standard)
    }
    
    //----------------------------------------------
    // 25/12/2025
    // feature : 11
    //-----------------------------------------------
    func openGoogleSearch(for placeName: String, openURL: OpenURLAction) {
        
        // 1. URL-encode the place name so spaces/special characters are safe in a query string
        let query = placeName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? placeName
        
        // 2. Build the Google search URL and open it in the default browser
        if let url = URL(string: "https://www.google.com/search?q=\(query)") {
            openURL(url)
        }
    }
}
