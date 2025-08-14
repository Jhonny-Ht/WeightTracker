//
//  LastWeightWidgetLiveActivity.swift
//  LastWeightWidget
//
//  Created by Johnny Wu on 8/14/25.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct LastWeightWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct LastWeightWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: LastWeightWidgetAttributes.self) { context in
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

extension LastWeightWidgetAttributes {
    fileprivate static var preview: LastWeightWidgetAttributes {
        LastWeightWidgetAttributes(name: "World")
    }
}

extension LastWeightWidgetAttributes.ContentState {
    fileprivate static var smiley: LastWeightWidgetAttributes.ContentState {
        LastWeightWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: LastWeightWidgetAttributes.ContentState {
         LastWeightWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: LastWeightWidgetAttributes.preview) {
   LastWeightWidgetLiveActivity()
} contentStates: {
    LastWeightWidgetAttributes.ContentState.smiley
    LastWeightWidgetAttributes.ContentState.starEyes
}
