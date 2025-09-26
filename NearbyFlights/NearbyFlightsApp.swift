//
//  NearbyFlightsApp.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/23/25.
//

import SwiftUI

@main
struct NearbyFlightsApp: App {
    @StateObject private var viewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .onAppear {
                    viewModel.loadStoredData() // load stored flight & location
                }
        }
    }
}



