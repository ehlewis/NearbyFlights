//
//  FlightSerivce.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/23/25.
//


import Foundation
import CoreLocation

class FlightService {
    static let shared = FlightService()
    
    func fetchClosestFlight(at location: CLLocationCoordinate2D, completion: @escaping (Flight?) -> Void) {
        // Example using OpenSky API (anonymous endpoints have rate limits)
        let urlStr = "https://opensky-network.org/api/states/all"
        guard let url = URL(string: urlStr) else { completion(nil); return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                    print("Fetch error: \(error)")
                    completion(nil)
                    return
                }
            //print("Response: \(String(describing: response))")
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let states = json["states"] as? [[Any]] else {
                completion(nil)
                return
            }
            //print("Raw JSON: \(String(describing: json))")
            
            var closest: Flight?
            var minDistance = Double.greatestFiniteMagnitude
            
            for state in states {
                if state.count > 6,
                   let callsign = state[1] as? String,
                   let origin = state[2] as? String,
                   let lat = state[6] as? Double,
                   let lon = state[5] as? Double,
                   let altitude = state[7] as? Double {
                    
                    let flight = Flight(
                        id: UUID().uuidString,
                        callsign: callsign.trimmingCharacters(in: .whitespaces),
                        originCountry: origin,
                        originCity: nil,
                        latitude: lat,
                        longitude: lon,
                        altitude: altitude
                    )
                    
                    let flightLoc = CLLocation(latitude: lat, longitude: lon)
                    let userLoc = CLLocation(latitude: location.latitude, longitude: location.longitude)
                    let distance = userLoc.distance(from: flightLoc)
                    
                    if distance < minDistance {
                        minDistance = distance
                        closest = flight
                    }
                }
            }
            print("Closest flight: \(String(describing: closest))")
            completion(closest)
        }.resume()
    }
}
