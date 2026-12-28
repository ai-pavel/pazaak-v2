#if !os(WASI)
import Foundation
#endif

enum Mode: String, Codable, CaseIterable {
    case quick = "Быстрая игра", bet = "Партия", league = "Чемпионат", cup = "Кубок"
}

struct Record: Codable {
    var played = 0, won = 0
    mutating func add(_ win:Bool) { played += 1; if win { won += 1 } }
}

struct Competition: Codable {
    var mode: Mode
    var order: [Int]
    var stake = 0, stage = 1
    var series = [0,0]
    var points = Array(repeating:0,count:16)
    var game: Game?
    var note = ""
    var finished = false
    var opponent: Int { order.last! }
    var title: String {
        switch mode {
        case .quick: return mode.rawValue
        case .bet: return "Ставка \(stake)"
        case .league: return "День \(stage) из 15"
        case .cup: return ["1/8 финала","Четвертьфинал","Полуфинал","Финал"][stage-1]+"   \(series[0]) : \(series[1])"
        }
    }
    var ranking: [Int] {
        (0...15).sorted { points[$0] == points[$1] ? $0 < $1 : points[$0] > points[$1] }
    }
    var pairs: [(Int,Int)] {
        (0..<(order.count/2)).map { (order[$0],order[order.count-1-$0]) }
    }
    mutating func settle(_ win:Bool, profile:inout Profile) {
        guard !finished else { return }
        game = nil
        let victor = win ? 0 : 1
        note = win ? "Победа" : "Поражение"
        switch mode {
        case .quick: finished = true
        case .bet:
            if win { profile.credits += 2*stake }
            note += win ? "   +\(stake) кр." : "   −\(stake) кр."
            profile.bets.add(win)
            finished = true
        case .league:
            // Circle method: hold seat zero fixed and rotate the other 15.
            for (a,b) in pairs {
                let w = a == 0 ? win : profile.simulate(a,b)
                points[w ? a : b] += 1
            }
            if win { profile.credits += 300; note += "   +300 кр." }
            if stage == 15 {
                let rank = ranking.firstIndex(of:0)!+1
                profile.leagues.add(rank == 1)
                note += "   •   Место \(rank)"
                if rank == 1 { profile.credits += 3000; note += "   +3000 кр." }
                finished = true
            } else {
                stage += 1
                let last = order.removeLast()
                order.insert(last,at:1)
            }
        case .cup:
            series[victor] += 1
            guard series[victor] == 2 else { return }
            if !win || stage == 4 {
                profile.cups.add(win)
                if win { profile.credits += 50000 }
                note = win ? "Кубок выигран!   +50 000 кр." : "Выбывание из кубка"
                finished = true
            } else {
                var next = [0]
                for (a,b) in pairs.dropFirst() {
                    var n = 0, m = 0
                    while n < 2 && m < 2 {
                        if profile.simulate(a,b) { n += 1 } else { m += 1 }
                    }
                    next.append(n == 2 ? a : b)
                }
                order = next
                stage += 1
                note = "Тур выигран   \(series[0]) : \(series[1])"
                series = [0,0]
            }
        }
    }
}

struct Profile: Codable {
    var credits = 1000
    var names = ["Вы"] + Array(["Atris","Atton Rand","Bao-Dur","Bastila Shan","Calo Nord","Carth Onasi","Darth Malak","Darth Nihilus","Darth Sion","G0-T0","HK-47","Jolee Bindo","Juhani","Kreia","Mandalor","Mira","Mission Vao","T3-M4","Visas Marr","Zaalbar"].shuffled().prefix(15))
    var bets = Record(), leagues = Record(), cups = Record()
    var runs: [String:Competition] = [:]
    var pool = Game.starter
    var rating: Int {
        1000 + 10*(2*bets.won-bets.played) + 50*(2*leagues.won-leagues.played) + 100*(2*cups.won-cups.played)
    }
    func simulate(_ a:Int,_ b:Int)->Bool { Int.random(in:0..<100) < 50+a-b }
    func current(_ mode:Mode)->Competition? { runs[mode.rawValue] }
    mutating func begin(_ mode:Mode, rival:Int = 1, stake:Int = 1)->Bool {
        guard current(mode) == nil else { return false }
        var order = [0]+Array(1...15).shuffled()
        switch mode {
        case .quick: break
        case .bet:
            guard (1...15).contains(rival),stake > 0,stake <= min(credits,10000) else { return false }
            order = [0,rival]
            credits -= stake
        case .league: credits -= 1000
        case .cup:
            guard credits >= 5000 else { return false }
            credits -= 5000
        }
        runs[mode.rawValue] = Competition(mode:mode,order:order,stake:stake)
        return true
    }
    mutating func settle(_ mode:Mode,win:Bool) {
        guard var run = current(mode) else { return }
        run.settle(win,profile:&self)
        runs[mode.rawValue] = run
    }
}

final class Career {
    var profile = Profile()
    var error = ""
    #if !os(WASI)
    let url: URL
    private var readFailed = false
    init(url:URL = FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Pazaak/profile.json")) {
        self.url = url
        if FileManager.default.fileExists(atPath:url.path) {
            do { profile = try JSONDecoder().decode(Profile.self,from:Data(contentsOf:url)) }
            catch { readFailed = true; self.error = "Профиль не прочитан. Сохранение отключено." }
        }
    }
    func save() {
        guard !readFailed else { return }
        do {
            try FileManager.default.createDirectory(at:url.deletingLastPathComponent(),withIntermediateDirectories:true)
            try JSONEncoder().encode(profile).write(to:url,options:.atomic)
            error = ""
        } catch { self.error = "Не удалось сохранить профиль" }
    }
    #endif
    func match(_ mode:Mode)->Game {
        let run = profile.current(mode)!
        if let existing = run.game { return existing }
        var g = Game(pool:profile.pool)
        if mode != .quick {
            let id = run.opponent
            let cards = (0..<10).map { 1+(id*3+$0)%23 }
            g.sides[1].hand = cards.shuffled().prefix(4).map { Card($0) }
            g.cautious = id % 2 == 0
        }
        return g
    }
}
