//
//  NearbyFlightsWidgetLiveActivity.swift
//  NearbyFlightsWidget
//
//  Created by Evan Lewis on 9/23/25.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct NearbyFlightsWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct NearbyFlightsWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: NearbyFlightsWidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension NearbyFlightsWidgetAttributes {
    fileprivate static var preview: NearbyFlightsWidgetAttributes {
        NearbyFlightsWidgetAttributes(name: "World")
    }
}

extension NearbyFlightsWidgetAttributes.ContentState {
    fileprivate static var smiley: NearbyFlightsWidgetAttributes.ContentState {
        NearbyFlightsWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: NearbyFlightsWidgetAttributes.ContentState {
         NearbyFlightsWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: NearbyFlightsWidgetAttributes.preview) {
   NearbyFlightsWidgetLiveActivity()
} contentStates: {
    NearbyFlightsWidgetAttributes.ContentState.smiley
    NearbyFlightsWidgetAttributes.ContentState.starEyes
}
