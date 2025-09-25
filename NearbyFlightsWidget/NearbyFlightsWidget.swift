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

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> FlightEntry {
        FlightEntry(date: Date(), flight: Flight(id: "1", callsign: "TEST123", originCountry: "USA", latitude: 0, longitude: 0, altitude: 30000), distance: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (FlightEntry) -> Void) {
        let entry = placeholder(in: context)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FlightEntry>) -> Void) {
        let coord = SharedStorage.loadLocation() ??
            CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194) // fallback
        
        FlightService.shared.fetchClosestFlight(at: coord) { flight in
            var distance: Double? = nil
            if let flight = flight {
                let flightLoc = CLLocation(latitude: flight.latitude, longitude: flight.longitude)
                let userLoc = CLLocation(latitude: coord.latitude, longitude: coord.longitude)
                distance = userLoc.distance(from: flightLoc)
            }

            let entry = FlightEntry(date: Date(), flight: flight, distance: distance)
            let nextUpdate = Calendar.current.date(byAdding: .minute, value: 5, to: Date())!
            let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
            completion(timeline)
        }
    }
}

struct NearbyFlightsWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let flight = entry.flight,
               let dist = entry.distance,
               let userCoord = SharedStorage.loadLocation() {
                
                Text("Closest Flight")
                    .font(.headline)
                Text("Callsign: \(flight.callsign)")
                Text("Altitude: \(Int(flight.altitude)) m")
                Text(formatDistance(dist))
                    .font(.footnote)
                    .foregroundColor(.secondary)

                MapSnapshotView(userCoord: userCoord,
                                flightCoord: CLLocationCoordinate2D(latitude: flight.latitude,
                                                                    longitude: flight.longitude))
                    .frame(height: 100)
            } else {
                Text("No flight data")
                    .padding()
            }
        }
        // Add this line to adopt containerBackground API
        .containerBackground(.clear, for: .widget)
    }

    func formatDistance(_ meters: Double) -> String {
        let km = meters / 1000
        let locale = Locale.current

        if locale.measurementSystem == "Metric" {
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


