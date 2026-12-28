import FoundationEssentials

// The browser exchanges UTF-8 JSON through a single fixed buffer per instance.
private let capacity = 65536
private let bytes = UnsafeMutablePointer<UInt8>.allocate(capacity:capacity)
private let career = Career()
@_cdecl("buffer") public func buffer() -> UnsafeMutablePointer<UInt8> { bytes }

private struct Snapshot: Encodable {
    let profile: Profile
    let rating: Int
    let titles: [String:String]
    let ranks: [Int]
}

@_cdecl("pazaak") public func step(_ cmd:Int32,_ index:Int32,_ a:Int32,_ b:Int32)->Int32 {
    guard Mode.allCases.indices.contains(Int(index)) else { return -1 }
    let mode = Mode.allCases[Int(index)], key = mode.rawValue, slot = Int(a)
    func input<T: Decodable>(_ type:T.Type) -> T? {
        guard slot > 0 && slot < capacity else { return nil }
        return try? JSONDecoder().decode(type,from:Data(bytes:bytes,count:slot))
    }
    switch cmd {
    case 0: break
    case 1:
        guard let profile = input(Profile.self), profile.names.count == 16, profile.pool.count == 10 else { return -1 }
        career.profile = profile
    case 2:
        if mode == .quick { career.profile.runs[key] = nil }
        guard career.profile.begin(mode,rival:slot,stake:Int(b)) else { return -1 }
    case 3:
        guard career.profile.current(mode)?.finished == false else { return -1 }
        let game = career.match(mode)
        career.profile.runs[key]?.game = game
    case 4...9:
        guard var g = career.profile.current(mode)?.game else { return -1 }
        switch cmd {
        case 4: g.advance()
        case 5: g.advance(pass:true)
        case 6,7,8:
            guard g.canPlay, (0...3).contains(slot), let c = g.sides[0].hand[slot] else { return -1 }
            if cmd == 6 { g.play(slot) }
            else if cmd == 7 && c.reversible { g.sides[0].hand[slot]?.value *= -1 }
            else if cmd == 8 && c.id == 23 { g.sides[0].hand[slot]?.value = abs(c.value)==1 ? c.value*2 : c.value/2 }
            else { return -1 }
        default:
            guard g.result != nil else { return -1 }
            if g.over { career.profile.settle(mode,win:g.wins[0]==3); break }
            g.startSet()
        }
        if cmd != 9 || !g.over { career.profile.runs[key]?.game = g }
    case 10:
        guard career.profile.current(mode)?.finished == true else { return -1 }
        career.profile.runs[key] = nil
    case 11:
        guard let pool = input([Int].self), pool.count == 10, Set(pool).count == 10,
              pool.allSatisfy({ (1...23).contains($0) }) else { return -1 }
        career.profile.pool = pool
    default: return -1
    }
    let p = career.profile
    let view = Snapshot(profile:p,rating:p.rating,titles:p.runs.mapValues{$0.title},ranks:p.current(.league)?.ranking ?? [])
    guard let data = try? JSONEncoder().encode(view), data.count < capacity else { return -1 }
    data.copyBytes(to:bytes,count:data.count)
    return Int32(data.count)
}
