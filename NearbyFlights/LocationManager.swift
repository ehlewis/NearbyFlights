//
//  LocationManager.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/24/25.
//


import Foundation
import CoreLocation
import Combine

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var lastLocation: CLLocationCoordinate2D?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        lastLocation = loc.coordinate
        SharedStorage.saveLocation(loc.coordinate)

        // Update closest flight
        let flights = loadFlights()
        if let closest = flights.min(by: { distance($0, loc.coordinate) < distance($1, loc.coordinate) }) {
            SharedStorage.saveClosestFlight(closest)
        }
    }

    private func distance(_ flight: Flight, _ coord: CLLocationCoordinate2D) -> Double {
        let flightLocation = CLLocation(latitude: flight.latitude, longitude: flight.longitude)
        let userCL = CLLocation(latitude: coord.latitude, longitude: coord.longitude)
        return flightLocation.distance(from: userCL)
    }

    func loadFlights() -> [Flight] {
        return [
            Flight(id: "1", callsign: "TEST123", originCountry: "USA", latitude: 37.6213, longitude: -122.3790, altitude: 10000),
            Flight(id: "2", callsign: "TEST456", originCountry: "UK", latitude: 37.7749, longitude: -122.4194, altitude: 12000)
        ]
    }
}

