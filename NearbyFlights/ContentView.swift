//
//  ContentView.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/23/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var locationManager: LocationManager
    @State var closestFlight: Flight?

    var body: some View {
        VStack(spacing: 16) {
            if let flight = closestFlight {
                Text("Closest Flight")
                    .font(.title2).bold()
                Text("Callsign: \(flight.callsign)")
                Text("Origin: \(flight.originCountry)")
                Text("Altitude: \(Int(flight.altitude)) m")
            } else {
                Text("Locating flights…")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .onReceive(locationManager.$lastLocation) { _ in
            closestFlight = SharedStorage.loadClosestFlight()
        }
        .onAppear {
            closestFlight = SharedStorage.loadClosestFlight()
        }
    }
}


#Preview {
    ContentView()
}
