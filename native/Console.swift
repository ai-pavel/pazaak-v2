import Foundation
import ImageIO

func checkGame() {
    for name in ["BG_MENU","BG_GAME","WIN","ROT_NOM","ROT_PN","CARD_BACK","CARD_GEN","CARD_POS","CARD_NEG","CARD_DBLPOS","CARD_DBLNEG","CARD_GOLD"] {
        let url = Bundle.main.url(forResource:"PZ_"+name,withExtension:"bmp")!
        let src = CGImageSourceCreateWithURL(url as CFURL,nil)!
        precondition(CGImageSourceCreateImageAtIndex(src,0,nil) != nil)
    }
    var side = Side(table:[Card(2),Card(4),Card(6),Card(8)])
    side.effect(Card(21))
    precondition(side.score == -2)
    side.effect(Card(22))
    precondition(side.score == -14)
    var other = Side(table:[Card(5)])
    other.effect(Card(20))
    precondition(other.score == 10)
    precondition(Card(23).options.map{$0.value} == [1,-1,2,-2])
    var game = Game()
    game.sides = [Side(table:[Card(0,19),Card(19)],passed:true),Side(table:[Card(0,20)],passed:true)]
    precondition(game.resolve() && game.wins == [1,0])
    game.startSet()
    game.sides = [Side(table:Array(repeating:Card(1),count:9)),Side(table:[Card(0,20)])]
    precondition(game.resolve() && game.wins == [2,0])
    game.startSet()
    game.sides = [Side(table:[Card(0,21)]),Side()]
    precondition(game.resolve() && game.wins == [2,1])
    game.startSet()
    game.sides = [Side(passed:true),Side(passed:true)]
    precondition(game.resolve() && game.wins == [2,1])
    for _ in 0..<1000 {
        var g = Game(pool:Array((1...23).shuffled().prefix(10)))
        var steps = 0
        while !g.over {
            steps += 1
            precondition(steps < 500)
            if g.result != nil {
                let counts = g.sides.map{$0.remaining}
                g.startSet()
                precondition(g.sides[0].remaining == counts[0] && g.sides[1].remaining <= counts[1])
            } else if g.canPlay && g.sides[0].remaining > 0 && Bool.random() {
                let slot = g.sides[0].hand.firstIndex{$0 != nil}!
                g.play(slot)
                precondition(g.sides[0].hand[slot] == nil)
            } else {
                g.advance(pass:g.sides[0].score >= 17)
            }
            precondition(g.sides.allSatisfy{$0.table.count <= 9})
        }
    }
    checkModes()
    print("OK — 12 BMP, специальные карты, исходы сетов, 1000 партий")
}

func consoleGame() {
    let career = Career()
    while true {
        let p = career.profile
        print("\nПазаак   •   Кредиты \(p.credits)   •   Рейтинг \(p.rating)")
        for (i,m) in Mode.allCases.enumerated() {
            let extra = p.current(m).map { $0.finished ? " • Итоги" : " • "+$0.title } ?? ""
            print("\(i+1) — \(m.rawValue)"+extra)
        }
        print("5 — статистика, 6 — О программе, q — выход")
        if !career.error.isEmpty { print(career.error) }
        guard let cmd = readLine(),cmd != "q" else { return }
        if cmd == "6" { print(creditsText); continue }
        if cmd == "5" {
            for (i,r) in [p.bets,p.leagues,p.cups].enumerated() {
                print(Mode.allCases[i+1].rawValue,"побед",r.won,"из",r.played)
            }
            continue
        }
        guard let n = Int(cmd),1...4 ~= n else { continue }
        let mode = Mode.allCases[n-1]
        if mode == .quick { consoleMatch(career,mode,game:Game(pool:p.pool)); continue }
        if p.current(mode) == nil {
            var rival = 1, stake = 1
            if mode == .bet {
                if p.credits < 1 { print("Нет кредитов"); continue }
                for i in 1...15 { print(i,p.names[i]) }
                print("Номер соперника")
                guard let r = Int(readLine() ?? "") else { continue }
                print("Ставка от 1 до \(min(p.credits,10000))")
                guard let s = Int(readLine() ?? "") else { continue }
                rival = r
                stake = s
            } else {
                print(mode == .league ? "15 дней. Взнос 1000 кр., можно в долг. За победу 300, за первое место 3000." : "4 тура до двух побед в каждом. Взнос 5000 кр., приз 50000.")
                print("Введите + для участия")
                guard readLine() == "+" else { continue }
            }
            guard career.profile.begin(mode,rival:rival,stake:stake) else { print("Проверьте соперника, ставку и баланс"); continue }
            career.save()
        }
        while let run = career.profile.current(mode) {
            print(run.title,run.note)
            if mode == .league {
                for (i,j) in run.ranking.enumerated() { print(i+1,p.names[j],run.points[j]) }
            } else if mode == .cup {
                for (a,b) in run.pairs { print(p.names[a],"—",p.names[b]) }
            }
            if run.finished { career.profile.runs[mode.rawValue] = nil; career.save(); break }
            print("Соперник —",p.names[run.opponent],"• Enter — играть, m — меню")
            guard readLine() == "" else { break }
            consoleMatch(career,mode,game:career.match(mode))
            if career.profile.current(mode)?.game != nil { break }
        }
    }
}

func consoleMatch(_ career:Career,_ mode:Mode,game:Game) {
    var g = game
    while true {
        if mode != .quick {
            career.profile.runs[mode.rawValue]?.game = g
            career.save()
        }
        print("\nСет \(g.round)   Победы \(g.wins[0]) : \(g.wins[1])")
        for i in [1,0] {
            let s = g.sides[i]
            print(i == 0 ? "Вы" : "Соперник", s.table.map{String($0.value)}.joined(separator:" "), "=",s.score,s.passed ? "пас" : "")
        }
        if let result = g.result {
            print(result)
            if g.over {
                if mode != .quick {
                    career.profile.settle(mode,win:g.wins[0] == 3)
                    career.save()
                }
                return
            }
            print("Enter — следующий сет, q — меню")
        } else {
            for (j,c) in g.sides[0].hand.enumerated() {
                if let c = c { print("[\(j+1)] \(c.face)",terminator:"   ") }
            }
            print("\n1–4 — сыграть, -1…-4 — сменить знак, v1…v4 — номинал")
            print("Enter — конец хода, p — пас, q — меню")
        }
        guard let cmd = readLine()?.lowercased(), cmd != "q" else { return }
        if g.result != nil { g.startSet(); continue }
        if cmd.isEmpty || ["p","п","з"].contains(cmd) { g.advance(pass:!cmd.isEmpty); continue }
        guard let n = cmd.last?.wholeNumberValue, 1...4 ~= n, let c = g.sides[0].hand[n-1] else {continue}
        if cmd == "-"+String(n) && c.reversible { g.sides[0].hand[n-1]?.value *= -1 }
        else if cmd == "v"+String(n) && c.id == 23 { g.sides[0].hand[n-1]?.value = abs(c.value)==1 ? c.value*2 : c.value/2 }
        else if cmd == String(n) { g.play(n-1) }
    }
}

func checkModes() {
    var p = Profile()
    precondition(p.credits == 1000 && Set(p.names).count == 16)
    precondition(!p.begin(.cup) && !p.begin(.bet,stake:1001) && !p.begin(.bet,stake:0))
    precondition(p.begin(.bet,rival:15,stake:1000))
    p.settle(.bet,win:false)
    precondition(p.credits == 0 && p.bets.played == 1)
    precondition(p.begin(.league) && p.credits == -1000)
    precondition(!p.begin(.league) && !p.begin(.bet) && !p.begin(.cup))
    var meetings = Set<Int>()
    for day in 1...15 {
        let r = p.current(.league)!
        precondition(r.stage == day && r.pairs.count == 8)
        for (a,b) in r.pairs {
            precondition(meetings.insert(min(a,b)*16+max(a,b)).inserted)
        }
        p.settle(.league,win:true)
    }
    precondition(meetings.count == 120 && p.current(.league)!.points.reduce(0,+) == 120)
    precondition(p.credits == 6500 && p.leagues.won == 1)
    precondition(p.begin(.cup) && p.credits == 1500)
    for stage in 1...4 {
        let r = p.current(.cup)!
        precondition(r.stage == stage && r.order.count == 32 >> stage && r.series == [0,0])
        p.settle(.cup,win:true)
        p.settle(.cup,win:false)
        precondition(p.current(.cup)!.series == [1,1])
        p.settle(.cup,win:true)
    }
    p.settle(.cup,win:true)
    precondition(p.credits == 51500 && p.cups.won == 1 && p.cups.played == 1)
    p.runs.removeAll()
    precondition(!p.begin(.bet,stake:10001) && p.begin(.bet,stake:10000))
    p.settle(.bet,win:true)
    precondition(p.credits == 61500 && p.bets.won == 1)
    precondition(p.begin(.cup))
    p.settle(.cup,win:false)
    p.settle(.cup,win:false)
    precondition(p.current(.cup)!.finished && p.credits == 56500 && p.cups.played == 2)
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at:dir) }
    let url = dir.appendingPathComponent("profile.json")
    let c = Career(url:url)
    precondition(c.profile.begin(.league))
    c.profile.settle(.league,win:true)
    let g = c.match(.league)
    c.profile.runs[Mode.league.rawValue]?.game = g
    c.save()
    let loaded = Career(url:url)
    precondition(loaded.profile.credits == 300 && loaded.profile.current(.league)?.stage == 2)
    precondition(loaded.match(.league).deck == g.deck && !loaded.profile.begin(.league))
    print("OK — ставки, 120 встреч, 4 тура, выбывание, призы, сохранение")
}
