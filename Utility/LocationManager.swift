//
//  LocationManager.swift
//  WeatherDashboardTemplate
//
//  Created by girish lukka on 18/10/2025.
//

import Foundation
import CoreLocation
@preconcurrency import MapKit


@MainActor
final class LocationManager {
    
    //----------------------------------------------------
    // Finds geographic coordinates for a given address
    // 03/01/2026
    //----------------------------------------------------
    func geocodeAddress(_ address: String) async throws -> (name: String, lat: Double, lon: Double) {
        let geocoder = CLGeocoder()
        do{
            // 1. convert a string address into geographic coordinates.
            let placemarks = try await geocoder.geocodeAddressString(address)
            
            guard let firstPlacemark = placemarks.first,
                  let location = firstPlacemark.location else {
                // 2. Throws error if no valid location can be found.
                throw WeatherMapError.geocodingFailed(address)
            }
            // 3. Extracts the name, latitude, and longitude from the first resulting placemark
            let name = firstPlacemark.name ?? address
            let lat = location.coordinate.latitude
            let lon = location.coordinate.longitude
            
            return (name, lat, lon)
            
        } catch let error as WeatherMapError {
            throw error
        } catch {
            // CLGeocoder failures
            throw WeatherMapError.geocodingFailed(address)
            
        }
    }


    //----------------------------------------------------
    // Searches for nearby Points of Interest (POIs)
    // 03/01/2026
    //----------------------------------------------------
    func findPOIs(lat: Double, lon: Double, limit: Int = 5) async throws -> [AnnotationModel] {
        var annotationArray: [AnnotationModel] = []
        
        // 1. find Points of Interest (POIs)
        let coordinates = CLLocationCoordinate2D(latitude: lat, longitude: lon)
        
//        find pois within 1500 m radius
        let POIReq = MKLocalPointsOfInterestRequest(center: coordinates, radius: 1500)
        let search = MKLocalSearch(request: POIReq)
        
        // 2. Executes the search request.
        let response = try await search.start()
        
        // 3. Maps the `MKMapItem` results into an array
        for res in response.mapItems {
            if res.name == nil {
                print("No name for: \(res)")
            }else{
                guard let name = res.name, let coord = res.placemark.location?.coordinate else { continue }
                annotationArray.append(AnnotationModel(name: name, latitude: coord.latitude, longitude: coord.longitude))
            }
        }
        
        // 4. Limits the final array size
        annotationArray = Array(annotationArray.prefix(limit))
        return annotationArray
    }
}
