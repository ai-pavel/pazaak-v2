import AppKit

extension Board {
    func home() {
        checkpoint()
        screen = .home
        picking = false
        refresh()
    }
    func checkpoint() {
        if screen == .table && mode != .quick {
            career.profile.runs[mode.rawValue]?.game = game
        }
        career.save()
    }
    func startGame() {
        game = career.match(mode)
        screen = .table
        checkpoint()
    }
    func finishGame() {
        if mode == .quick { screen = .home; return }
        career.profile.settle(mode,win:game.wins[0] == 3)
        screen = .setup
        career.save()
    }
    func select(_ choice:Mode) {
        mode = choice
        if choice == .quick { newMatch(); return }
        screen = .setup
        stake = String(min(100,max(1,career.profile.credits)))
    }
    func menuScreen() {
        let p = career.profile
        if screen == .home {
            art("BG_MENU",bounds)
            label("Кредиты   \(p.credits)      •      Рейтинг   \(p.rating)",rect(150,257,434,30),15,gold)
            for (i,m) in Mode.allCases.enumerated() {
                let extra = p.current(m).map { $0.finished ? "   •   Итоги" : "   •   "+$0.title } ?? ""
                button(m.rawValue+extra,rect(175,295+i*38,384,31)) { [unowned self] in select(m) }
            }
            button("Рейтинг и статистика",rect(175,459,384,31)) { [unowned self] in screen = .stats }
            button("О программе",rect(38,504,160,31)) { [unowned self] in controller?.about() }
            button(Sound.shared.effectsOn ? "Звук включён" : "Включить звук",rect(217,504,148,31)) { [unowned self] in controller?.effects() }
            button(Sound.shared.musicOn ? "Музыка включена" : "Включить музыку",rect(383,504,182,31)) { [unowned self] in controller?.music() }
            if !career.error.isEmpty { label(career.error,rect(0,0,734,22),14,.systemRed) }
            return
        }
        art("BG_GAME",bounds)
        NSColor(white:0.025,alpha:0.93).setFill()
        bounds.fill()
        button("‹  Меню",rect(28,22,96,30)) { [unowned self] in home() }
        label(screen == .stats ? "Статистика" : mode.rawValue,rect(170,16,394,42),24,gold)
        label("\(p.credits) кр.",rect(566,22,145,30),15,ice)
        if screen == .stats {
            label("Рейтинг   \(p.rating)",rect(0,90,734,36),20,ice)
            for (i,r) in [p.bets,p.leagues,p.cups].enumerated() {
                let y = 165+i*68
                label(["Партии со ставкой","Чемпионаты","Кубки"][i],rect(75,y,248,42),17,gold)
                label("Побед   \(r.won)    /    Сыграно   \(r.played)",rect(320,y,330,42),16)
            }
            label("Быстрая игра не влияет на рейтинг и статистику.",rect(0,410,734,24))
            return
        }
        if let run = p.current(mode) {
            label(run.note.isEmpty ? run.title : run.note,rect(0,65,734,32),17,ice)
            if mode == .league {
                for (i,id) in run.ranking.enumerated() {
                    let x = 52+i/8*325, y = 117+i%8*34
                    let c = id == 0 ? gold : (id == run.opponent && !run.finished ? ice : NSColor.white)
                    label(String(i+1),rect(x,y,36,30),14,c)
                    label(p.names[id],rect(x+38,y,185,30),15,c)
                    label("\(run.points[id]) поб.",rect(x+225,y,75,30),14,c)
                }
            } else if mode == .cup {
                for (i,pair) in run.pairs.enumerated() {
                    let y = 111+i*36, c = i == 0 ? gold : NSColor.white
                    label(p.names[pair.0],rect(70,y,250,30),16,c)
                    label(i == 0 ? "\(run.series[0]) : \(run.series[1])" : "—",rect(320,y,94,30),15,c)
                    label(p.names[pair.1],rect(414,y,250,30),16,c)
                }
            } else {
                label("Вы   —   "+p.names[run.opponent],rect(0,185,734,54),23)
                label(run.title+" кр.",rect(0,245,734,34),17,gold)
            }
            if run.finished {
                button("Завершить",rect(190,466,354,38)) { [unowned self] in
                    career.profile.runs[mode.rawValue] = nil
                    home()
                }
            } else {
                label(run.title+"   •   "+p.names[run.opponent],rect(0,412,734,35),17,gold)
                button(run.game == nil ? "Играть" : "Продолжить",rect(190,465,354,38)) { [unowned self] in startGame() }
            }
            return
        }
        var action = ""
        if mode == .bet {
            label("Выберите соперника",rect(0,74,734,26),16)
            for i in 1...15 {
                let r = rect(42+(i-1)%3*220,118+(i-1)/3*42,208,34)
                button((rival == i ? "✓   " : "")+p.names[i],r) { [unowned self] in rival = i }
            }
            label("Введите ставку с клавиатуры   •   от 1 до \(max(0,min(10000,p.credits))) кр.",rect(0,343,734,28),14,ice)
            button("Стереть",rect(136,387,104,32)) { [unowned self] in stake = "" }
            label(stake.isEmpty ? "—" : stake,rect(247,383,240,40),24,gold)
            button("Максимум",rect(494,387,104,32)) { [unowned self] in stake = String(max(0,min(10000,p.credits))) }
            if let amount = Int(stake),amount > 0 && amount <= min(10000,p.credits) { action = "Играть на \(amount) кр." }
        } else {
            let league = mode == .league
            let lines = league ? ["16 участников   •   15 дней","Каждый день вы играете с новым соперником.","За победу в партии начисляется 300 кредитов.","Приз за первое место — 3 000 кредитов.","Взнос можно внести в долг."] :
            ["16 участников   •   4 тура","В каждом туре нужно выиграть две партии.","Проигравший выбывает из турнира.","Победитель получает 50 000 кредитов.","Для участия нужно 5 000 кредитов."]
            for (i,line) in lines.enumerated() { label(line,rect(0,124+i*55,734,38),i == 0 ? 21 : 16,i == 0 ? gold : .white) }
            if league || p.credits >= 5000 { action = league ? "Вступить за 1 000 кр." : "Вступить за 5 000 кр." }
        }
        if action.isEmpty {
            label(mode == .cup ? "Не хватает \(5000-p.credits) кр." : (p.credits < 1 ? "Нет кредитов для ставки" : "Введите допустимую ставку"),rect(0,464,734,36),17,gold)
        } else {
            button(action,rect(185,463,364,40)) { [unowned self] in
                if career.profile.begin(mode,rival:rival,stake:Int(stake) ?? 1) {
                    if mode == .bet { startGame() }
                    career.save()
                }
            }
        }
    }
}
