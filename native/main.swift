import AppKit
import AVFoundation

final class Controller:NSObject, NSApplicationDelegate {
    var window:NSWindow!
    var board:Board!
    let sound = Sound.shared
    var musicItem:NSMenuItem!
    var effectsItem:NSMenuItem!
    @objc func about() {
        let panel = NSAlert()
        panel.messageText = "О программе"
        panel.informativeText = creditsText + "\n\nВерсия для macOS 0.4"
        panel.addButton(withTitle:"Закрыть")
        panel.runModal()
    }
    func updateSoundMenu() {
        effectsItem.state = sound.effectsOn ? .on : .off
        musicItem.state = sound.musicOn ? .on : .off
        board.needsDisplay = true
    }
    @objc func music() {
        sound.setMusic(!sound.musicOn)
        updateSoundMenu()
    }
    @objc func effects() {
        sound.toggleEffects()
        updateSoundMenu()
    }
    @objc func restart() { board.home() }
    @objc func rules() { NSWorkspace.shared.open(Bundle.main.url(forResource:"Rules",withExtension:"txt")!) }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool { true }
    func applicationDidFinishLaunching(_ note:Notification) {
        let bar = NSMenu()
        let menu = NSMenu(title:"Pazaak")
        bar.addItem(withTitle:"Pazaak",action:nil,keyEquivalent:"").submenu = menu
        menu.addItem(withTitle:"О программе…",action:#selector(about),keyEquivalent:"").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle:"Главное меню",action:#selector(restart),keyEquivalent:"n").target = self
        musicItem = menu.addItem(withTitle:"Музыка",action:#selector(music),keyEquivalent:"M")
        musicItem.target = self
        effectsItem = menu.addItem(withTitle:"Звуковые эффекты",action:#selector(effects),keyEquivalent:"E")
        effectsItem.target = self
        menu.addItem(withTitle:"Правила 2005 года",action:#selector(rules),keyEquivalent:"?").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle:"Закрыть",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
        NSApp.mainMenu = bar
        let frame = NSRect(x:0,y:0,width:734,height:550)
        window = NSWindow(contentRect:frame,styleMask:[.titled,.closable,.miniaturizable],backing:.buffered,defer:false)
        window.title = "Пазаак"
        window.isReleasedWhenClosed = false
        board = Board(frame:frame)
        board.controller = self
        window.contentView = board
        window.acceptsMouseMovedEvents = true
        window.makeFirstResponder(board)
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps:true)
        sound.report = { text in
            DispatchQueue.main.async {
                let alert = NSAlert()
                alert.messageText = "Проблема со звуком"
                alert.informativeText = text
                alert.runModal()
            }
        }
        sound.setMusic(!UserDefaults.standard.bool(forKey:"muteMusic"))
        updateSoundMenu()
    }
}
if CommandLine.arguments.contains("--test") {
    do { try verifyAudio() } catch { print(error); exit(1) }
    checkGame()
    exit(0)
}
if CommandLine.arguments.contains("--console") {
    consoleGame()
    exit(0)
}
if CGSessionCopyCurrentDictionary() == nil && CGMainDisplayID() == 0 {
    print("Нет доступа к графическому сеансу macOS. Открываю текстовую версию.")
    consoleGame()
    exit(0)
}
let app = NSApplication.shared
let controller = Controller()
app.delegate = controller
app.setActivationPolicy(.regular)
app.run()
