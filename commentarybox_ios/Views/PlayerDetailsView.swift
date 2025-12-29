//
//  PlayerDetailsView.swift
//  commentarybox_ios
//
//  Created by Atharv  on 18/12/25.
//

import SwiftUI

struct PlayerDetailsView: View {

    @State private var selectedFormat: MatchFormat = .t20

    var body: some View {
        VStack(spacing: 0) {
            // Main Format Tabs
            HStack(spacing: 0) {
                ForEach(MatchFormat.allCases) { format in
                    Button {
                        selectedFormat = format
                    } label: {
                        VStack(spacing: 8) {
                            Text(format.rawValue)
                                .fontWeight(selectedFormat == format ? .bold : .medium)
                                .foregroundStyle(selectedFormat == format ? .primary : .secondary)
                            
                            Rectangle()
                                .fill(selectedFormat == format ? Color.blue : Color.clear)
                                .frame(height: 3)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top)
            .background(.background)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    TeamListView(
                        format: selectedFormat
                    )
                }
                .padding(.vertical)
            }
        }
        .navigationTitle("Player Discovery")
    }
}

#Preview {
    NavigationStack {
        PlayerDetailsView()
    }
}

