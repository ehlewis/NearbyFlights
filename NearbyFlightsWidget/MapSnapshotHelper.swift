//
//  MapSnapshotView.swift
//  NearbyFlights
//
//  Created by Evan Lewis on 9/24/25.
//


import SwiftUI
import MapKit

struct MapSnapshotView: View {
    let userCoord: CLLocationCoordinate2D
    let flightCoord: CLLocationCoordinate2D

    @State private var snapshotImage: UIImage?

    var body: some View {
        Group {
            if let image = snapshotImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                Color.gray.opacity(0.3)
                    .overlay(ProgressView())
            }
        }
        .onAppear {
            generateSnapshot()
        }
    }

    private func generateSnapshot() {
        let options = MKMapSnapshotter.Options()
        // Center on midpoint between user + flight
        let midLat = (userCoord.latitude + flightCoord.latitude) / 2
        let midLon = (userCoord.longitude + flightCoord.longitude) / 2
        options.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: midLat, longitude: midLon),
            span: MKCoordinateSpan(latitudeDelta: abs(userCoord.latitude - flightCoord.latitude) * 2 + 0.2,
                                   longitudeDelta: abs(userCoord.longitude - flightCoord.longitude) * 2 + 0.2)
        )
        options.size = CGSize(width: 150, height: 100)
        options.scale = UIScreen.main.scale

        let snapshotter = MKMapSnapshotter(options: options)
        snapshotter.start { snapshot, error in
            guard let snapshot = snapshot, error == nil else { return }

            UIGraphicsBeginImageContextWithOptions(options.size, true, 0)
            snapshot.image.draw(at: .zero)

            // Draw user point
            let userPoint = snapshot.point(for: userCoord)
            UIColor.blue.setFill()
            UIBezierPath(ovalIn: CGRect(x: userPoint.x-5, y: userPoint.y-5, width: 10, height: 10)).fill()

            // Draw flight point
            let flightPoint = snapshot.point(for: flightCoord)
            UIColor.red.setFill()
            UIBezierPath(ovalIn: CGRect(x: flightPoint.x-5, y: flightPoint.y-5, width: 10, height: 10)).fill()

            let composed = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()

            DispatchQueue.main.async {
                snapshotImage = composed
            }
        }
    }
}
