//
//  SharedStorage.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/24/25.
//

import Foundation
import CoreLocation

struct SharedStorage {
    static let suiteName = "group.com.ehlewis.NearbyFlights"
    
    // MARK: - Debug App Group Access
    private static func checkAppGroupAccess() {
        if let _ = UserDefaults(suiteName: suiteName) {
            print("App Group access OK")
        } else {
            print("App Group access FAILED")
        }
    }
    
    static func saveLocation(_ coord: CLLocationCoordinate2D) {
        checkAppGroupAccess()
        guard let defaults = UserDefaults(suiteName: suiteName) else { return }
        defaults.set(coord.latitude, forKey: "lastLat")
        defaults.set(coord.longitude, forKey: "lastLon")
    }

    static func loadLocation() -> CLLocationCoordinate2D? {
        checkAppGroupAccess()
        guard let defaults = UserDefaults(suiteName: suiteName),
              let lat = defaults.value(forKey: "lastLat") as? CLLocationDegrees,
              let lon = defaults.value(forKey: "lastLon") as? CLLocationDegrees
        else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    static func saveClosestFlight(_ flight: Flight) {
        checkAppGroupAccess()
        guard let defaults = UserDefaults(suiteName: suiteName) else { return }
        if let data = try? JSONEncoder().encode(flight) {
            defaults.set(data, forKey: "closestFlight")
        }
    }

    static func loadClosestFlight() -> Flight? {
        checkAppGroupAccess()
        guard let defaults = UserDefaults(suiteName: suiteName),
              let data = defaults.data(forKey: "closestFlight"),
              let flight = try? JSONDecoder().decode(Flight.self, from: data) else {
            return nil
        }
        return flight
    }
}
