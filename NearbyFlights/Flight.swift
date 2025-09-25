//
//  Flight.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/24/25.
//


struct Flight: Identifiable, Codable {
    let id: String
    let callsign: String
    let originCountry: String
    let originCity: String?       // New optional
    let latitude: Double
    let longitude: Double
    let altitude: Double          // meters
}
