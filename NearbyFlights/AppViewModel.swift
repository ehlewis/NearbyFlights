//
//  AppViewModel.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/25/25.
//

import SwiftUI
import Combine
import CoreLocation

class AppViewModel: ObservableObject {
    @Published var closestFlight: Flight?
    @Published var lastLocation: CLLocationCoordinate2D?

    private var locationManager: LocationManager
    private var cancellables = Set<AnyCancellable>()

    init(locationManager: LocationManager = LocationManager()) {
        self.locationManager = locationManager

        // Listen for location updates
        self.locationManager.$lastLocation
            .compactMap { $0 }
            .sink { [weak self] coord in
                guard let self = self else { return }

                FlightService.shared.fetchClosestFlight(at: coord) { flight in
                    DispatchQueue.main.async {
                        self.closestFlight = flight

                        if let flight = flight {
                            // Only save if UserDefaults / App Group is available
                            if let _ = UserDefaults(suiteName: SharedStorage.suiteName) {
                                SharedStorage.saveClosestFlight(flight)
                            }
                        }
                    }
                }
            }
            .store(in: &cancellables)
    }

    // Optionally load previous stored values on launch
    func loadStoredData() {
        self.lastLocation = SharedStorage.loadLocation()
        self.closestFlight = SharedStorage.loadClosestFlight()
    }
}
