import AppKit
import AVFoundation

final class App: NSObject, NSApplicationDelegate {
    let player = try! AVAudioPlayer(contentsOf: Bundle.main.url(forResource: "sound", withExtension: "mp3")!)
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    func applicationDidFinishLaunching(_ notification: Notification) {
        player.numberOfLoops = -1
        item.button!.image = NSImage(systemSymbolName: "waveform", accessibilityDescription: "White noise")
        item.button!.target = self
        item.button!.action = #selector(toggle)
        item.button!.appearsDisabled = true
    }

    @objc func toggle() {
        if player.isPlaying { player.pause() } else { player.play() }
        item.button!.appearsDisabled = !player.isPlaying
    }
}

let app = App()
NSApplication.shared.delegate = app
NSApplication.shared.run()
