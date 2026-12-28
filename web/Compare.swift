import Foundation

struct Turn: Codable {
    var game: Game
    var command: Int
    var slot: Int
}
@main struct Compare {
    static func main() throws {
        let turns = try JSONDecoder().decode([Turn].self, from:FileHandle.standardInput.readDataToEndOfFile())
        let results = turns.map { t -> Game in
            var g = t.game
            if t.command == 6 { g.play(t.slot) }
            else { g.advance(pass:t.command == 5) }
            return g
        }
        FileHandle.standardOutput.write(try JSONEncoder().encode(results))
    }
}
