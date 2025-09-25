//
//  NearbyFlightsWidgetBundle.swift
//  NearbyFlightsWidget
//
//  Created by Evan Lewis on 9/23/25.
//

import WidgetKit
import SwiftUI


struct NearbyFlightsWidgetBundle: WidgetBundle {
    var body: some Widget {
        NearbyFlightsWidget()
        NearbyFlightsWidgetControl()
        NearbyFlightsWidgetLiveActivity()
    }
}
