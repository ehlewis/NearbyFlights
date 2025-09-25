//
//  NearbyFlightsWidget.swift
//  NearbyFlightsWidget
//
//  Created by Evan Lewis on 9/23/25.
//
import WidgetKit
import SwiftUI
import CoreLocation
import MapKit

private func computeDistance(for flight: Flight?) -> Double? {
    guard let flight = flight,
          let coord = SharedStorage.loadLocation() else {
        return nil
    }
    let flightLoc = CLLocation(latitude: flight.latitude, longitude: flight.longitude)
    let userLoc = CLLocation(latitude: coord.latitude, longitude: coord.longitude)
    return flightLoc.distance(from: userLoc) // in meters
}

struct Provider: TimelineProvider {

    func placeholder(in context: Context) -> FlightEntry {
        FlightEntry(date: Date(), flight: nil, distance: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (FlightEntry) -> Void) {
        let flight = SharedStorage.loadClosestFlight()
        let distance = computeDistance(for: flight)
        completion(FlightEntry(date: Date(), flight: flight, distance: distance))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FlightEntry>) -> Void) {
        guard let userCoord = SharedStorage.loadLocation() else {
            let entry = FlightEntry(date: Date(), flight: nil, distance: nil, originCity: nil)
            let nextUpdate = Date().addingTimeInterval(30)
            completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
            return
        }

        FlightService.shared.fetchClosestFlight(at: userCoord) { flight in
            guard let flight = flight else {
                let entry = FlightEntry(date: Date(), flight: nil, distance: nil, originCity: nil)
                let nextUpdate = Date().addingTimeInterval(30)
                completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
                return
            }

            // Reverse geocode flight's origin location
            let flightLocation = CLLocation(latitude: flight.latitude, longitude: flight.longitude)
            CLGeocoder().reverseGeocodeLocation(flightLocation) { placemarks, error in
                let city = placemarks?.first?.locality
                let distance = computeDistance(for: flight)
                let entry = FlightEntry(date: Date(), flight: flight, distance: distance, originCity: city)

                let nextUpdate = Date().addingTimeInterval(30)
                let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
                completion(timeline)
            }
        }
    }

    // MARK: - Helpers
    private func computeDistance(for flight: Flight?) -> Double? {
        guard let flight = flight,
              let userCoord = SharedStorage.loadLocation() else { return nil }
        let flightLoc = CLLocation(latitude: flight.latitude, longitude: flight.longitude)
        let userLoc = CLLocation(latitude: userCoord.latitude, longitude: userCoord.longitude)
        return userLoc.distance(from: flightLoc)
    }
}



struct NearbyFlightsWidgetEntryView : View {
    var entry: FlightEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let flight = entry.flight {
                Text(flight.callsign)
                    .font(.headline)
                    .bold()

                // Use originCity if available, else fall back to country
                Text("Origin: \(entry.originCity ?? flight.originCountry)")
                    .font(.subheadline)

                let altitudeFeet = flight.altitude * 3.28084
                Text("Altitude: \(Int(altitudeFeet)) ft")
                    .font(.subheadline)

                if let distance = entry.distance {
                    Text("Distance: \(formatDistance(distance))")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            } else {
                Text("No nearby flights")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .containerBackground(for: .widget) { Color(.systemBackground) }
    }

    // MARK: - Helpers
    func formatDistance(_ meters: Double) -> String {
        let km = meters / 1000
        if Locale.current.measurementSystem == "Metric" {
            return String(format: "%.1f km away", km)
        } else {
            let miles = km * 0.621371
            return String(format: "%.1f mi away", miles)
        }
    }
}


struct NearbyFlightsWidget_Previews: PreviewProvider {
    static var previews: some View {
        NearbyFlightsWidgetEntryView(entry: FlightEntry(
            date: Date(),
            flight: Flight(id: "1",
                           callsign: "TEST123",
                           originCountry: "USA",
                           originCity: "TEST_CITY",
                           latitude: 37.6213,  // SFO example
                           longitude: -122.3790,
                           altitude: 10000),
            distance: 12345 // meters
        ))
        .previewContext(WidgetPreviewContext(family: .systemMedium))
    }
}


@main
struct NearbyFlightsWidget: Widget {
    let kind: String = "NearbyFlightsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            NearbyFlightsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Nearby Flight")
        .description("Shows the flight closest to you.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}


