//
//  LocationManager.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/24/25.
//


import Foundation
import CoreLocation
import Combine

import Foundation
import CoreLocation
import Combine

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var lastLocation: CLLocationCoordinate2D?

    private let manager = CLLocationManager()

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
        print("Location update: \(loc.coordinate.latitude), \(loc.coordinate.longitude)")
    }
}

