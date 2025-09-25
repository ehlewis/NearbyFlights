//
//  AppViewModel.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/25/25.
//


import SwiftUI
import CoreLocation
import Combine

class AppViewModel: ObservableObject {
    @Published var closestFlight: Flight?

    private var locationManager = LocationManager()

    init() {
        // Listen for location updates
        locationManager.$lastLocation
            .compactMap { $0 }
            .sink { coord in
                FlightService.shared.fetchClosestFlight(at: coord) { [weak self] flight in
                    DispatchQueue.main.async {
                        self?.closestFlight = flight
                        if let flight = flight {
                            SharedStorage.saveClosestFlight(flight)
                        }
                    }
                }
            }
            .store(in: &cancellables)
    }

    private var cancellables = Set<AnyCancellable>()
}

