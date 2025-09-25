//
//  NearbyFlightsApp.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/23/25.
//

import SwiftUI

@main
struct NearbyFlightsApp: App {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var appViewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(locationManager)
                .environmentObject(appViewModel)
        }
    }
}


