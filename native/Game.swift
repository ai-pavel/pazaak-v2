#if !os(WASI)
import Foundation
#endif

// Order from UnitMain's card descriptions at $4729E8 ... $4731E0.
struct Card: Codable {
    let id: Int // 0 = main deck
    var value: Int
    init(_ id: Int, _ points: Int? = nil) {
        self.id = id
        value = points ?? (id <= 18 ? ((id-1)%6+1) * (7...12 ~= id ? -1 : 1) : ([19,23].contains(id) ? 1 : 0))
    }
    var reversible: Bool { (13...19).contains(id) || id == 23 }
    var face: String {
        switch id {
        case 20: return "D"
        case 21: return "2&4"
        case 22: return "3&6"
        default: return (value > 0 && id != 0 ? "+" : "") + String(value) + (id == 19 ? "T" : "")
        }
    }
    var art: String {
        if id == 0 { return "GEN" }
        if id >= 19 { return "GOLD" }
        return (reversible ? "DBL" : "") + (value < 0 ? "NEG" : "POS")
    }
    var options: [Card] {
        if id == 23 { return [1,-1,2,-2].map { Card(id,$0) } }
        return reversible ? [self,Card(id,-value)] : [self]
    }
}

struct Side: Codable {
    var hand: [Card?] = []
    var table: [Card] = []
    var passed = false
    var used = false
    var score: Int { table.reduce(0) { $0 + $1.value } }
    var tie: Bool { table.contains { $0.id == 19 } }
    var remaining: Int { hand.compactMap { $0 }.count }
    mutating func put(_ card: Card) {
        table.append(card)
        if score == 20 || table.count == 9 { passed = true }
    }
    // $478E18, with special effects interpreted from the original help strings.
    mutating func effect(_ card: Card) {
        var c = card
        if c.id == 20 { c.value = table.last?.value ?? 0 }
        if c.id == 21 || c.id == 22 {
            let n = c.id - 19
            for i in table.indices where [n,2*n].contains(table[i].value) {
                table[i].value *= -1
            }
        }
        put(c)
        used = true
    }
}

struct Game: Codable {
    static let starter = [13,14,15,16,17,18,19,20,21,23]
    var sides = [Side(),Side()]
    var wins = [0,0]
    var deck = [Int]()
    var result: String?
    var round = 0
    var cautious = true
    var over: Bool { wins.contains(3) }
    var canPlay: Bool { result == nil && !sides[0].used && !sides[0].passed && sides[0].table.count < 9 }

    init(pool: [Int] = Game.starter) {
        for i in 0...1 {
            let cards = i == 0 ? pool : Array(13...22)
            sides[i].hand = cards.shuffled().prefix(4).map { Card($0) }
        }
        startSet()
    }

    mutating func startSet() {
        round += 1
        result = nil
        for i in 0...1 { sides[i] = Side(hand:sides[i].hand) }
        deck = (1...10).flatMap { Array(repeating:$0,count:4) }.shuffled()
        if round % 2 == 0 { opponent() }
        if !resolve() { draw(0) }
    }

    mutating func draw(_ i: Int) {
        guard !sides[i].passed else { return }
        sides[i].used = false
        sides[i].put(Card(0,deck.removeLast()))
    }

    mutating func play(_ slot: Int) {
        guard canPlay, let card = sides[0].hand[slot] else { return }
        sides[0].hand[slot] = nil
        sides[0].effect(card)
        if sides[0].passed { advance() }
    }

    mutating func opponent() {
        guard !sides[1].passed else { return }
        draw(1)
        let me = sides[1], human = sides[0]
        if me.passed { return }
        // $4796D4: keep the hand intact if a passed opponent has been beaten.
        if human.passed && me.score <= 20 && me.score > human.score {
            sides[1].passed = true
            return
        }
        // Approximation of the candidate ranking at $479700 ... $47A02E.
        var best: (slot:Int, side:Side, rank:Int)?
        for (slot,item) in me.hand.enumerated() {
            for card in item?.options ?? [] {
                var trial = me
                trial.effect(card)
                guard trial.score <= 20 else { continue }
                let rank = trial.table.count == 9 ? 50 : 2*trial.score + (trial.tie ? 1 : 0)
                if rank > (best?.rank ?? -100) { best = (slot,trial,rank) }
            }
        }
        if let b = best, me.score > 20 || b.side.score == 20 || b.side.table.count == 9 ||
            (human.passed && b.side.score > human.score) || (b.side.score >= 19 && me.score < 18) {
            sides[1] = b.side
            sides[1].hand[b.slot] = nil
        }
        let score = sides[1].score
        // $47A033 ... $47A0BD: two thresholds and a check for a standing player.
        let threshold = cautious && human.remaining < 2 ? 18 : 19
        if human.passed ? (score > human.score || (score == human.score && score >= threshold)) : score >= threshold {
            sides[1].passed = true
        }
    }

    mutating func advance(pass: Bool = false) {
        guard result == nil else { return }
        if pass { sides[0].passed = true }
        // $479608 recursion expressed as a loop.
        while !resolve() {
            opponent()
            if resolve() { return }
            if !sides[0].passed {
                draw(0)
                if !sides[0].passed { return }
            }
        }
    }

    @discardableResult mutating func resolve() -> Bool {
        if result != nil { return true }
        let a = sides[0], b = sides[1]
        let winner: Int
        if a.score > 20 { winner = 1 }
        else if b.score > 20 { winner = 0 }
        else if a.table.count == 9 { winner = 0 }
        else if b.table.count == 9 { winner = 1 }
        else if !a.passed || !b.passed { return false }
        else if a.score != b.score { winner = a.score > b.score ? 0 : 1 }
        else if a.tie != b.tie { winner = a.tie ? 0 : 1 }
        else { result = "Ничья"; return true }
        wins[winner] += 1
        result = winner == 0 ? (over ? "Вы выиграли партию!" : "Вы выиграли сет") :
            (over ? "Соперник выиграл партию" : "Соперник выиграл сет")
        return true
    }
}
