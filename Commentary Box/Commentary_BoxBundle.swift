//
//  Commentary_BoxBundle.swift
//  Commentary Box
//
//  Created by Atharv  on 05/02/26.
//

import WidgetKit
import SwiftUI

@main
struct Commentary_BoxBundle: WidgetBundle {
    var body: some Widget {
        CountdownWidget()
        UpcomingMatchesWidget()
        PreviousMatchesWidget()
        PlayerSpotlightWidget()
        TeamSpotlightWidget()
        ICCRankingWidget()
        Commentary_BoxControl()
        Commentary_BoxLiveActivity()
    }
}
