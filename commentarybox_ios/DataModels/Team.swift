//
//  Team.swift
//  commentarybox_ios
//
//  Created by Atharv  on 28/12/25.
//


struct Team: Identifiable {
    let id = UUID()
    let name: String
    let color: Color
    let logo: String
    let players: [Player]
}

struct Player: Identifiable {
    let id = UUID()
    let name: String
    let role: String
}

enum DummyData {
    static let teams: [Team] = [
        Team(
            name: "India",
            color: .india,
            logo: "flag.fill",
            players: [
                Player(name: "Virat Kohli", role: "Batsman"),
                Player(name: "Rohit Sharma", role: "Batsman")
            ]
        ),
        Team(
            name: "Australia",
            color: .australiaPrimary,
            logo: "flag.fill",
            players: [
                Player(name: "Steve Smith", role: "Batsman"),
                Player(name: "Mitchell Starc", role: "Bowler")
            ]
        )
    ]
}
