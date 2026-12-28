import AppKit

final class Board: NSView {
    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }
    var pool = Game.starter, savedPool = Game.starter
    enum Screen { case home, setup, stats, table }
    weak var controller: Controller?
    let career = Career()
    func feedback(_ before:Game, wasPlaying:Bool) {
        let sound = Sound.shared
        guard screen == .table && !picking else { sound.cue(.click); return }
        if !wasPlaying || before.round != game.round {
            sound.cue(.draw)
        } else if game.result != nil && before.result == nil {
            if game.wins[0] > before.wins[0] { sound.cue(game.over ? .winMatch : .winSet) }
            else if game.wins[1] > before.wins[1] { sound.cue(game.over ? .loseMatch : .loseSet) }
            else { sound.cue(.next) }
        } else if game.sides[0].remaining < before.sides[0].remaining {
            sound.cue(.play)
        } else if game.deck.count < before.deck.count {
            sound.cue(game.sides[0].score > 20 ? .over : .next)
        } else { sound.cue(.click) }
    }
    var screen = Screen.home
    var mode = Mode.quick
    var rival = 1, stake = "100"
    var game = Game()
    var picking = false
    var hover = -1
    var hits: [(NSRect, () -> Void)] = []
    var images = [String:NSImage]()
    let gold = NSColor(red:1,green:0.84,blue:0.45,alpha:1)
    let ice = NSColor(red:0.57,green:0.93,blue:1,alpha:1)
    let handX = [[83,152,220,290],[386,455,523,592]]
    func rect(_ x:Int,_ y:Int,_ w:Int,_ h:Int)->NSRect {
        NSRect(x:x,y:y,width:w,height:h)
    }
    func art(_ key:String,_ r:NSRect) {
        if images[key] == nil {
            images[key] = NSImage(contentsOf:Bundle.main.url(forResource:"PZ_"+key,withExtension:"bmp")!)
        }
        images[key]!.draw(in:r,from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
    }
    func label(_ s:String,_ r:NSRect,_ size:CGFloat = 13,_ color:NSColor = .white) {
        let font = NSFont.systemFont(ofSize:size,weight:.semibold)
        let attrs:[NSAttributedString.Key:Any] = [.font:font,.foregroundColor:color]
        let m = s.size(withAttributes:attrs)
        s.draw(at:NSPoint(x:r.midX-m.width/2,y:r.midY-m.height/2),withAttributes:attrs)
    }
    func hit(_ r:NSRect,_ action:@escaping ()->Void) {
        if hover == hits.count {
            gold.setStroke()
            let path = NSBezierPath(roundedRect:r.insetBy(dx:1,dy:1),xRadius:4,yRadius:4)
            path.lineWidth = 2
            path.stroke()
        }
        hits.append((r,action))
    }
    func button(_ s:String,_ r:NSRect,_ action:@escaping ()->Void) {
        let path = NSBezierPath(roundedRect:r,xRadius:4,yRadius:4)
        NSColor(white:0.06,alpha:0.98).setFill()
        path.fill()
        gold.withAlphaComponent(0.56).setStroke()
        path.stroke()
        label(s,r,13,hover == hits.count ? gold : .white)
        hit(r,action)
    }
    func card(_ c:Card,_ r:NSRect, picker:Bool = false) {
        art("CARD_"+c.art,r)
        let text = picker && c.reversible ? (c.id == 23 ? "±1/2" : "±"+String(c.face.dropFirst())) : c.face
        label(text,r.offsetBy(dx:0,dy:-6),text.count > 3 ? 13 : 17)
        if c.id == 20 && c.value != 0 {
            label(String(c.value),r.offsetBy(dx:0,dy:24),12,.black)
        }
    }
    func newMatch() {
        if picking { career.profile.pool = pool; career.save() }
        savedPool = career.profile.pool
        screen = .table
        game = Game(pool:savedPool)
        picking = false
        refresh()
    }
    func refresh() {
        hover = -1
        hits.removeAll()
        needsDisplay = true
        window?.invalidateCursorRects(for:self)
    }
    override func resetCursorRects() {
        for (r,_) in hits { addCursorRect(r,cursor:.pointingHand) }
    }
    override func mouseMoved(with event:NSEvent) {
        let next = index(event) ?? -1
        if hover != next {
            if next >= 0 && screen == .home { Sound.shared.cue(.scroll) }
            hover = next
            needsDisplay = true
        }
    }
    func index(_ event:NSEvent)->Int? {
        let p = convert(event.locationInWindow,from:nil)
        return hits.firstIndex { $0.0.contains(p) }
    }
    override func mouseDown(with event:NSEvent) {
        guard event.clickCount == 1, let i = index(event) else {return}
        let before = game, playing = screen == .table && !picking
        let oldEffects = Sound.shared.effectsOn
        let action = hits[i].1
        action()
        if oldEffects == Sound.shared.effectsOn { feedback(before,wasPlaying:playing) }
        if screen == .table { checkpoint() }
        refresh()
    }
    override func keyDown(with event:NSEvent) {
        if event.isARepeat { return }
        if !picking && event.keyCode == 53 { home(); return }
        if screen != .table {
            if screen == .setup && mode == .bet && career.profile.current(.bet) == nil {
                if event.keyCode == 51 && !stake.isEmpty { stake.removeLast() }
                else if let d = event.characters, d.count == 1, Int(d) != nil, stake.count < 5 { stake += d }
                refresh()
            }
            return
        }
        let before = game, playing = !picking
        if picking {
            if event.keyCode == 53 { picking = false }
            else if event.keyCode == 36 && pool.count == 10 { newMatch() }
        } else if event.keyCode == 36 || event.keyCode == 49 {
            next()
        } else if event.charactersIgnoringModifiers == "p" || event.charactersIgnoringModifiers == "з" {
            game.advance(pass:true)
        } else if let n = Int(event.charactersIgnoringModifiers ?? ""), 1...4 ~= n {
            guard game.canPlay && game.sides[0].hand[n-1] != nil else {
                Sound.shared.cue(.error)
                return
            }
            game.play(n-1)
        } else { return }
        feedback(before,wasPlaying:playing)
        checkpoint()
        refresh()
    }
    func next() {
        if game.over { finishGame() }
        else if game.result != nil { game.startSet() }
        else { game.advance() }
    }
    func choose() {
        label("Выберите 10 карт для новой партии",rect(0,18,734,34),22,gold)
        label("Из них четыре карты случайно попадут в руку. Выбрано \(pool.count) из 10.",rect(0,55,734,20))
        for id in 1...23 {
            let col = (id-1)%6, row = (id-1)/6
            let r = rect(106+col*92+(row == 3 ? 46 : 0),90+row*87,60,74)
            card(Card(id),r,picker:true)
            if pool.contains(id) {
                ice.setStroke()
                let p = NSBezierPath(roundedRect:r.insetBy(dx:-3,dy:-3),xRadius:6,yRadius:6)
                p.lineWidth = 3
                p.stroke()
            }
            hit(r) { [unowned self] in
                if let i = pool.firstIndex(of:id) { pool.remove(at:i) }
                else if pool.count < 10 { pool.append(id) }
            }
        }
        let help = ["±1T выигрывает ничью","D удваивает последнюю карту","2&4 меняет знак положительных двоек и четвёрок","3&6 меняет знак положительных троек и шестёрок","±1/2 даёт выбор между +1, −1, +2 и −2"]
        label((18...22).contains(hover) ? help[hover-18] : "Нажмите на карту, чтобы добавить или убрать её.",rect(0,436,734,30),14,ice)
        button("Назад",rect(75,480,105,34)) { [unowned self] in picking = false }
        button("Очистить",rect(190,480,115,34)) { [unowned self] in pool = [] }
        button("Стандартная",rect(315,480,145,34)) { [unowned self] in pool = Game.starter }
        if pool.count == 10 { button("Начать партию",rect(470,480,185,34)) { [unowned self] in newMatch() } }
    }
    override func draw(_ dirtyRect:NSRect) {
        hits.removeAll()
        if screen != .table { menuScreen(); return }
        art("BG_GAME",bounds)
        let run = career.profile.current(mode)
        label(run?.title ?? mode.rawValue,rect(128,8,478,27),15,gold)
        button("Меню",rect(617,9,88,25)) { [unowned self] in home() }
        if picking {
            NSColor(white:0.025,alpha:0.91).setFill()
            bounds.fill()
            choose()
            return
        }
        for i in 0...1 {
            let side = game.sides[i], left = i == 0
            label(left ? "Вы" : (run.map { career.profile.names[$0.opponent] } ?? "Соперник"),rect(left ? 125:421,56,187,22),15)
            label(String(side.score),rect(left ? 322:371,57,40,25),18,side.score > 20 ? .systemRed : gold)
            label(String(game.wins[i]),rect(left ? 84:615,56,34,37),18)
            for j in 0..<game.wins[i] { art("WIN",rect(left ? 86:630,124+28*j,19,25)) }
            for (j,c) in side.table.enumerated() {
                let x = (left ? [143,211,280] : [395,464,532])[j%3]
                card(c,rect(x,92+j/3*78,60,74))
            }
            for (j,item) in side.hand.enumerated() {
                guard let c = item else { continue }
                let x = handX[i][j], r = rect(x,349,60,74)
                if !left { art("CARD_BACK",r); continue }
                card(c,r)
                if game.canPlay {
                    hit(r) { [unowned self] in game.play(j) }
                    if c.reversible {
                        let flip = rect(x+7,428,20,20)
                        art("ROT_PN",flip)
                        hit(flip) { [unowned self] in game.sides[0].hand[j]?.value *= -1 }
                    }
                    if c.id == 23 {
                        let swap = rect(x+33,428,20,20)
                        art("ROT_NOM",swap)
                        hit(swap) { [unowned self] in game.sides[0].hand[j]?.value = abs(c.value) == 1 ? c.value*2 : c.value/2 }
                    }
                }
            }
        }
        let a = game.sides[0], b = game.sides[1]
        let hint = a.score > 20 ? "Перебор" : (a.used ? "Карта сыграна" : "Ваш ход")
        label(game.result ?? hint,rect(83,325,266,19),13,gold)
        label("Сет \(game.round)   •   "+(b.passed ? "Соперник пасует" : "До трёх побед"),rect(385,325,267,19),12,ice)
        if game.result == nil {
            button("Конец хода",rect(386,454,128,21)) { [unowned self] in next() }
            button("Пас",rect(524,454,127,21)) { [unowned self] in game.advance(pass:true) }
        } else {
            button(game.over ? "Итоги" : "Следующий сет",rect(386,454,265,21)) { [unowned self] in next() }
        }
        if mode == .quick {
            button("Выбрать колоду",rect(386,479,265,21)) { [unowned self] in pool = savedPool; picking = true }
        } else {
            label(career.error.isEmpty ? "Баланс   \(career.profile.credits) кр." : career.error,rect(386,479,265,21),12,ice)
        }
        label("Клик по карте — сыграть     •     Пробел — продолжить     •     P — пас",rect(0,520,734,24),12)
    }
}
