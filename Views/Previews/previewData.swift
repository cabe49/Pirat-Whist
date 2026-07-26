import SwiftData

@MainActor
enum PreviewData {

    static let player = Player(
        name: "Hubert",
        email: "piratwhist@gmail.com",
        phone: "12 34 56 78",
        address: "Spillekortvej 117\n9000 Ålborg\nDanmark",
        colorRawValue: 0,
        symbol: "♠",
        isActive: true
    )
    
    static let game1 = makeGame(names: ["Anders", "Bent", "Carsten", "Dennis", "Erik"], results: [125, 80, -35, 10, -180])

    static let game2 = makeGame(names: ["Anna", "Birgit", "Claus", "Dorte", "Emil"], results: [20, -10, 5, -5, -10])

    static var games: [Game] {[game1, game2]}
    static let firstGame: Game = game1

    static let defaultInput = RoundInput(
        declarer: 1,
        partner: 2,
        bid: .nine,
        declarerAlone: false,
        trumpDoubled: false,
        flipCount: 0,
        tricks: 9
    )

    static let solInput = RoundInput(
        declarer: 3,
        partner: 5,
        bid: .sol,
        declarerAlone: false,
        trumpDoubled: true,
        flipCount: 2,
        tricks: 11
    )

    static let container: ModelContainer = {
        do {
            let container = try ModelContainer(
                for: Game.self,
                Round.self,
                Player.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
            
            let round1 = makeRound(
                number: 1,
                declarer: 1,
                partner: 2,
                bid: .sol,
                tricks: 8,
                points: [-50, 200, -50, -50, -50],
                game: game1
            )

            let round2 = makeRound(
                number: 2,
                declarer: 3,
                partner: 4,
                bid: .ten,
                flipCount: 3,
                tricks: 10,
                points: [-96, -96, 192, -96, -96],
                game: game1
            )

            game1.rounds.append(contentsOf: [round1, round2])

            games.forEach {
                container.mainContext.insert($0)
            }

            [round1, round2].forEach {
                container.mainContext.insert($0)
            }

            container.mainContext.insert(player)
            
            try container.mainContext.save()
            
            return container
        } catch {
            fatalError("Kunne ikke oprette previewContainer: \(error)")
        }
    }()

    private static func makeGame(
        names: [String],
        results: [Int] = [0, 0, 0, 0, 0]
    ) -> Game {
        let game = Game()
        return game
    }

    private static func makeRound(
        number: Int,
        declarer: Int,
        partner: Int,
        bid: Bid,
        declarerAlone: Bool = false,
        trumpDoubled: Bool = false,
        flipCount: Int = 0,
        tricks: Int,
        points: [Int],
        game: Game
    ) -> Round {
        Round(
            roundNumber: number,
            declarer: declarer,
            partner: partner,
            bid: bid,
            declarerAlone: declarerAlone,
            trumpDoubled: trumpDoubled,
            flipCount: flipCount,
            tricks: tricks,
            points: points,
            game: game
        )
    }
}
