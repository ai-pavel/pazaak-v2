import AVFoundation

enum Cue:String, CaseIterable {
    case scroll = "Scroll", click = "Click", error = "Error", next = "Nextplayer"
    case draw = "Newcard", over = "Over", play = "Playcard"
    case winSet = "Winset", winMatch = "Winmatch", loseSet = "Loseset", loseMatch = "Losematch"
}

let creditsText = (try? String(contentsOf: Bundle.main.resourceURL!.appendingPathComponent("About.txt"),encoding:.utf8)) ?? "About.txt отсутствует"

final class Sound {
    static let shared = Sound()
    private var bank: [Cue:AVAudioPlayer] = [:]
    private var music: AVAudioPlayer?
    var report: (String)->Void = { print($0) }
    var effectsOn: Bool { !UserDefaults.standard.bool(forKey:"muteEffects") }
    var musicOn: Bool { music?.isPlaying == true }
    private var reported = false

    private func player(_ name:String,_ ext:String) throws -> AVAudioPlayer {
        let url = Bundle.main.resourceURL!.appendingPathComponent(name+"."+ext)
        return try AVAudioPlayer(contentsOf:url)
    }
    private func warn(_ message:String) {
        if !reported { reported = true; report(message) }
    }
    func toggleEffects() {
        UserDefaults.standard.set(effectsOn,forKey:"muteEffects")
        reported = false
        if effectsOn { cue(.click) }
        else { for p in bank.values { p.stop() } }
    }
    func cue(_ id:Cue) {
        guard effectsOn else { return }
        do {
            if bank[id] == nil { bank[id] = try player(id.rawValue,"wav") }
            guard let p = bank[id] else { return }
            p.currentTime = 0
            p.volume = id == .scroll ? 0.18 : 0.72
            if !p.play() { warn("Проверьте устройство вывода звука в настройках macOS.") }
        } catch { warn(error.localizedDescription) }
    }
    func setMusic(_ enabled:Bool) {
        if !enabled {
            music?.pause()
            UserDefaults.standard.set(true,forKey:"muteMusic")
            return
        }
        reported = false
        do {
            if music == nil { music = try player("mus_a_503","wav") }
            music?.volume = 0.32
            music?.numberOfLoops = -1
            if music?.play() == true { UserDefaults.standard.set(false,forKey:"muteMusic") }
            else { warn("Не удалось запустить музыку. Проверьте устройство вывода звука.") }
        } catch { warn(error.localizedDescription) }
    }
}

func verifyAudio() throws {
    let resources = Bundle.main.resourceURL!
    for name in Cue.allCases.map({$0.rawValue+".wav"}) + ["mus_a_503.wav"] {
        let file = try AVAudioFile(forReading:resources.appendingPathComponent(name))
        let buffer = AVAudioPCMBuffer(pcmFormat:file.processingFormat,frameCapacity:8192)!
        var peak:Float = 0
        var frames = 0
        while frames < Int(file.length) {
            try file.read(into:buffer,frameCount: AVAudioFrameCount(min(8192, Int(file.length)-frames)))
            if buffer.frameLength == 0 { break }
            frames += Int(buffer.frameLength)
            for i in 0..<Int(buffer.frameLength) { peak = max(peak,abs(buffer.floatChannelData![0][i])) }
        }
        precondition(peak > 0.001 && frames > 0,name)
        if name.hasPrefix("mus_") { precondition(Double(frames)/file.processingFormat.sampleRate > 51) }
    }
    precondition(creditsText.contains("Ревану") && creditsText.contains("Максиму Гребенникову"))
    print("OK — About, 11 эффектов, музыка PCM")
}
