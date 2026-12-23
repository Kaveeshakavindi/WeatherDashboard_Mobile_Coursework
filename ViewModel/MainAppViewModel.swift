//
//  MainAppViewModel.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import SwiftUI
import SwiftData
import MapKit

@MainActor
final class MainAppViewModel: ObservableObject {
    @Published var query = ""
    @Published var currentWeather: CurrentWeatherResponse?
    @Published var forecast: [CurrentWeatherResponse] = []
    @Published var pois: [AnnotationModel] = []
    @Published var mapRegion = MKCoordinateRegion()
    @Published var cameraPosition: MapCameraPosition = .automatic
    @Published var visited: [Place] = []
    @Published var isLoading = false
    @Published var appError: WeatherMapError?
    @Published var appSuccess: String = ""
    @Published var showSuccessAlert : Bool = false
    @Published var placeLoadedSuccess: String = ""
    @Published var showPlaceLoadedSuccess : Bool = false
    @Published var activePlaceName: String = ""
    @Published var selectedTab: Int = 0
    @Published var latMeters : Double = 490.2
    @Published var lonMeters : Double = 490.2
    private let defaultPlaceName = "London"

    // WeatherService model to manage fetching and decoding weather data
    private let service: NetworkingService
    @Published var state: LoadingState<CurrentWeatherResponse> = .idle
    
    // LocationManager to manage address conversion and tourist places
    private let locationManager = LocationManager()

    // context to manage database operations
    private let context: ModelContext

    //-----------------------------------------------------------------
    // 06/01/2026
    // initialization and initial fetch
    //-----------------------------------------------------------------
    init(context: ModelContext, service: NetworkingService = DefaultNetworkingService()) {
        
        // 1. Initialize the ModelContext and service
        self.context = context
        self.service = service
        
        // 2. fetch previously visited places from SwiftData, sorted by most recent use
        do {
            self.visited = try context.fetch(
                FetchDescriptor(
                    sortBy: [SortDescriptor(\Place.lastUsedAt, order: .reverse)]
                )
            )
        } catch {
            appError = .missingData(message: "Failed to load saved locations.")
            self.visited = []
        }

        // 3. If no visited places exist (first launch), load the default locatio
        if visited.isEmpty {
            Task {
                await loadDefaultLocation()
            }
        } else if let mostRecent = visited.first {
            
            // 4. Otherwise, load the most recently used place
            Task {
                do {
                       try await loadLocation(fromPlace: mostRecent)
                } catch {
                    appError = (error as? WeatherMapError) ?? .networkError(error)
                }
            }
        }
    }

    //-----------------------------------------------------------------
    // 03/01/2026
    // UI triggered
    //-----------------------------------------------------------------
    func submitQuery() {
        let city = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !city.isEmpty else {
            appError = .missingData(message: "Please enter a valid location.")
            return
        }
        Task {
            do {
                try await loadLocation(byName: city)
                appSuccess = "Fetched and saved: \(city)"
                showSuccessAlert = true
                query = ""
            } catch {
                // error is set in loadLocation
                query = ""
            }
        }
    }
    
    //-----------------------------------------------------------------
    // 03/01/2026
    // to call in other async functions
    //-----------------------------------------------------------------
    func search() async throws {
        let city = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !city.isEmpty else {
            appError = .missingData(message: "Please enter a valid location.")
            return
        }
        Task {
            do {
                try await loadLocation(byName: city)
                query = ""
            } catch {
                if let weatherError = error as? WeatherMapError {
                    appError = weatherError
                } else {
                    appError = .networkError(error)
                }
                throw error
            }
        }
    }
    
    //-----------------------------------------------------------------
    // 03/01/2026
    // load default location
    //-----------------------------------------------------------------
    func loadDefaultLocation(resetError: Bool = true) async {
        isLoading = true
        if resetError { appError = nil }
        activePlaceName = defaultPlaceName
        do {
            try await loadLocation(byName: defaultPlaceName)
        } catch {
            appError = (error as? WeatherMapError) ?? .networkError(error)
        }
        isLoading = false
    }

    //-----------------------------------------------------------------
    // 03/01/2026
    // Validate weather data and fetch POIs by name
    //-----------------------------------------------------------------
    func loadLocation(byName: String) async throws {
        isLoading = true
        // 1. check if place already exists
        if let visitedPlace = visited.first(where: { $0.name == byName }) {
            try await loadLocation(fromPlace: visitedPlace)
            placeLoadedSuccess = "\(visitedPlace.name) loaded from your saved locations."
            showPlaceLoadedSuccess = true
            isLoading = false
            return
        }
        
        do {
            // 2. geocode the new place
            let (name, lat, lon) = try await locationManager.geocodeAddress(byName)
            
            // 5. create place object and insert into visited array
            let newPlace = Place(
                name: name,
                latitude: lat,
                longitude: lon,
                pois: []
            )
            context.insert(newPlace)
            visited.append(newPlace)
            
            // 3. fail fast weather data fetch chaeck
            // 4. fetch POIs
            // 6. load all
            try await loadAll(for: newPlace)
            appSuccess = "Fetched and saved: \(newPlace.name)"
            showSuccessAlert = true
            
        }catch {
            //7. handle all errors: log, set appError, revert to default
            let weatherError = (error as? WeatherMapError) ?? .networkError(error)
            await revertToDefaultWithAlert(weatherError)
            throw weatherError
        }
        isLoading = false
    }

    //-----------------------------------------------------------------
    // 03/01/2026
    // Validate weather data and fetch POIs by place
    //-----------------------------------------------------------------
    func loadLocation(fromPlace place: Place) async throws {
        isLoading = true
        do{
            place.lastUsedAt = .now
            try context.save()
            try await loadAll(for: place)
        }catch{
            let weatherError = (error as? WeatherMapError) ?? .networkError(error)
            await revertToDefaultWithAlert(weatherError)
            throw weatherError
        }
        isLoading = false
    }

    //-----------------------------------------------------------------
    // 03/01/2026
    // revert to default - london
    //-----------------------------------------------------------------
    private func revertToDefaultWithAlert(_ error: WeatherMapError) async {
        await loadDefaultLocation(resetError: false)
        appError = error
    }

    //-----------------------------------------------------------------
    // 03/01/2026
    // zoom
    //-----------------------------------------------------------------
    func focus(on coordinate: CLLocationCoordinate2D, zoom: Double = 0.02) {
        withAnimation {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: coordinate,
                    latitudinalMeters: latMeters + latMeters * zoom,
                    longitudinalMeters: lonMeters + lonMeters * zoom
                )
            )
        }
    }


    //-----------------------------------------------------------------
    // 03/01/2026
    // load all function - set UI, fetch POIs, refresh weather data
    //-----------------------------------------------------------------
    private func loadAll(for place: Place) async throws {
        activePlaceName = place.name
        print("Loading data for \(place.name)...")
        
        // 1. refresh weather data
        do {
            let weather = try await service.CurrentWeather(lat: place.latitude, lon: place.longitude)
            currentWeather = weather
        } catch let error as WeatherMapError {
            appError = error
            throw error
        } catch {
            appError = .networkError(error)
            throw WeatherMapError.networkError(error)
        }
        
        // 2. Checks if the `Place` object has existing annotations (POIs).
        // If empty, fetch new POIs
        if place.pois.isEmpty {
            do{
                let POIs = try await locationManager.findPOIs(
                    lat: place.latitude,
                    lon: place.longitude
                )
                print("pois count: \(pois.count)")
                place.pois = POIs // save pois for place object
                try context.save() // persists in swift data
                pois = POIs // update ui
            } catch let error as WeatherMapError {
                appError = error
                pois = []
            } catch {
                appError = .missingData(message: "Unable to load nearby places.")
                pois = []
            }
        }else{
            pois = place.pois // if annotations exist, use cached list
            print("pois count: \(pois.count)")
        }
        // 3. update the map view.
        let coordinate = CLLocationCoordinate2D(
                latitude: place.latitude,
                longitude: place.longitude
        )
        focus(on: coordinate)
        
        // 4. Ensures the place is at the top of the visited list
        if let existingIndex = visited.firstIndex(where: { $0.id == place.id }) {
            visited.remove(at: existingIndex)
        }
        visited.insert(place, at: 0)
    }

    //-----------------------------------------------------------------
    // 03/01/2026
    // delete place from ModelContext and visited array
    //-----------------------------------------------------------------
    func delete(place: Place) {
        // 1. Deletes from the ModelContext and removes it from the visited
        if let index = visited.firstIndex(where: { $0.id == place.id }) {
            visited.remove(at: index)
        }
        context.delete(place)
        // 2. Attempts to save the context
        do {
            try context.save()
        } catch {
            if let weatherError = error as? WeatherMapError {
                appError = weatherError
            } else {
                appError = .networkError(error)
            }
        }
    }
}
