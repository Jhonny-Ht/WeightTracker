//
//  LastWeightWidgetBundle.swift
//  LastWeightWidget
//
//  Created by Johnny Wu on 8/14/25.
//

import WidgetKit
import SwiftUI

@main
struct LastWeightWidgetBundle: WidgetBundle {
    var body: some Widget {
        LastWeightWidget()
        LastWeightWidgetControl()
        LastWeightWidgetLiveActivity()
    }
}
