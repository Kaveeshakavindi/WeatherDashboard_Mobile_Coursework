# Weather Dashboard

A native iOS weather dashboard built with SwiftUI. It lets users search for locations, view current conditions and an eight-day forecast, explore nearby points of interest on a map, and save locations for quick access.

## Features

- Search for a city or address with Apple geocoding
- View current temperature, weather description, pressure, sunrise, sunset, and weather guidance
- Display an eight-day forecast chart and selectable daily summaries
- Browse nearby tourist attractions within a 1.5 km radius
- View locations and attractions in MapKit
- Save locations with SwiftData and reload recently used places
- Delete saved places with a swipe action
- Open places or attractions in Google Search
- Revert to London when a location lookup or weather request fails

## Screens

- **Now** - current weather and activity guidance
- **Forecast** - forecast chart and detailed daily forecast
- **Map** - MapKit map with attraction pins
- **Saved** - persisted location history

## Requirements

- macOS with Xcode 15 or later
- iOS 17 or later
- An OpenWeather One Call 3.0 API key
- Internet access

## Getting Started

1. Clone the repository and open the project folder in Xcode.
2. Create or open an iOS App target that includes the Swift source files and `Assets.xcassets`.
3. Add the following usage description to the app target's `Info.plist` for MapKit and location features:

   ```text
   NSLocationWhenInUseUsageDescription
   This app uses your location to show it on the map.
   ```

4. Add an OpenWeather API key.
   - Open `Core/Networking/DefaultNetworkingService.swift`.
   - Replace the API key in the `onecall` request URL with your own key, or move the key to a secure configuration mechanism before distributing the app.
5. Build and run on an iOS simulator or physical device.

The app loads London on first launch. Subsequent launches load the most recently used saved location.

## API and Services

- **OpenWeather One Call 3.0** provides hourly and daily forecast data.
- **CLGeocoder** converts a location search into latitude and longitude.
- **MKLocalSearch** retrieves nearby points of interest.
- **SwiftData** persists saved places and their POIs.
- **MapKit** renders the map, pins, user location, and map controls.

## Project Structure

```text
WeatherDashboardTemplateApp.swift   App entry point and SwiftData container
NavBarView.swift                    Search bar and tab navigation
Core/Networking/                     Networking protocol and URLSession service
Features/                            Tab views and shared UI components
Model/                              Weather, place, and chart models
Utility/                            Location, formatting, advice, and error helpers
ViewModel/MainAppViewModel.swift   App state and location-loading logic
Assets.xcassets/                    App icon and UI image assets
```

## Data Flow

1. The user submits a location name.
2. `MainAppViewModel` checks whether the place is already saved.
3. New locations are geocoded with `CLGeocoder`.
4. OpenWeather is queried using the resulting coordinates.
5. Nearby POIs are fetched with MapKit and cached with the place.
6. SwiftData stores the place and POI data locally.

## Notes

- The app currently uses a weather API endpoint that includes a key directly in source code. Use an environment-specific or server-side key strategy before release.
- The repository contains source and assets but does not include an `.xcodeproj` or Xcode workspace in the checked-out layout, so the files must be placed into an iOS App target in Xcode.
