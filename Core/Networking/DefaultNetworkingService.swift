//
//  DefaultNetworkingService.swift
//  WeatherDashboardTemplate
//
//  Created by Kaveesha Fernando on 2025-11-25.
//

import Foundation

public class DefaultNetworkingService : NetworkingService{
    
    func fetch <T:Decodable> (from urlString: String, type: T.Type) async throws -> T {
        
        // 1. Validate and construct the URL; bail out early with a clear error if malformed
        guard let url = URL(string: urlString) else {
            throw WeatherMapError.invalidURL(urlString)
        }
        
        do{
            // 2. Perform the network request
            let (data,response) = try await URLSession.shared.data(from: url)
            
            // 3. Check the HTTP status code; anything other than 200 is treated as a failure
            guard let res = response as? HTTPURLResponse, res.statusCode == 200 else {
                let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
                throw WeatherMapError.invalidResponse(code: statusCode)
            }
            
            // 4. Decode the raw JSON data into the requested Decodable type
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        }
        
        // 5. Pass through errors that are already WeatherMapError as-is
        catch let error as WeatherMapError {
            throw error
        }
        
        // 6. Wrap JSON decoding failures in a WeatherMapError
        catch let error as DecodingError{
            throw WeatherMapError.decodingError(error)
        }
        
        // 7. Wrap URL/networking-layer failures in a WeatherMapError
        catch let error as URLError{
            throw WeatherMapError.networkError(error)
        }
        
        // 8. Catch-all: wrap any other unexpected error as a network error too
        catch {
            throw WeatherMapError.networkError(error)
        }
    }
    
    //API call: current weather response
    nonisolated func CurrentWeather(lat: Double, lon: Double) async throws -> CurrentWeatherResponse {
        
        // 1. Build the OpenWeather One Call 3.0 endpoint URL for the given coordinates,
        let url = "https://api.openweathermap.org/data/3.0/onecall?lat=\(lat)&lon=\(lon)&exclude=current&appid=c0dd5a6aa8268ed98d826ea13b9c79a2"
        
        // 2. Delegate to the generic fetch helper, decoding the response as CurrentWeatherResponse
        return try await fetch(from: url, type: CurrentWeatherResponse.self)
    }
}
