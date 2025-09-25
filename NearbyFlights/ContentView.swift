//
//  ContentView.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/23/25.
//

import SwiftUI
import CoreLocation 

struct ContentView: View {
    @EnvironmentObject var appViewModel: AppViewModel

    var body: some View {
        VStack(spacing: 16) {
            if let flight = appViewModel.closestFlight {
                Text("Closest Flight")
                    .font(.title)
                    .bold()

                Text("Callsign: \(flight.callsign)")

                // Show city if available, otherwise country
                Text("Origin: \(flight.originCity ?? flight.originCountry)")

                // Altitude in feet
                let altitudeFeet = flight.altitude * 3.28084
                Text("Altitude: \(Int(altitudeFeet)) ft")

                // Distance
                if let userLoc = SharedStorage.loadLocation() {
                    let distanceMeters = computeDistance(flight: flight, userCoord: userLoc)
                    Text("Distance: \(formatDistance(distanceMeters))")
                        .foregroundColor(.secondary)
                }
            } else {
                ProgressView("Looking for nearby flights...")
            }
        }
        .padding()
    }

    // MARK: - Helpers
    func computeDistance(flight: Flight, userCoord: CLLocationCoordinate2D) -> Double {
        let flightLoc = CLLocation(latitude: flight.latitude, longitude: flight.longitude)
        let userLoc = CLLocation(latitude: userCoord.latitude, longitude: userCoord.longitude)
        return userLoc.distance(from: flightLoc)
    }

    func formatDistance(_ meters: Double) -> String {
        let km = meters / 1000
        if Locale.current.measurementSystem == "Metric" {
            return String(format: "%.1f km away", km)
        } else {
            let miles = km * 0.621371
            return String(format: "%.1f mi away", miles)
        }
    }
}

#Preview {
    ContentView()
}
