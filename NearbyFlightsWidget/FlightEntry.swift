//
//  FlightEntry.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/24/25.
//


import WidgetKit
import SwiftUI
import CoreLocation

struct FlightEntry: TimelineEntry {
    let date: Date
    let flight: Flight?
    let distance: Double?
    var originCity: String?
}
