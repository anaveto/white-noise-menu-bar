import AppKit
import AVFoundation

final class App: NSObject, NSApplicationDelegate {
    let file = try! AVAudioFile(forReading: Bundle.main.url(forResource: "sound", withExtension: "mp3")!)
    let engine = AVAudioEngine()
    let player = AVAudioPlayerNode()
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    var playing = false { didSet { item.button!.appearsDisabled = !playing } }

    func applicationDidFinishLaunching(_ notification: Notification) {
        item.button!.image = NSImage(systemSymbolName: "waveform", accessibilityDescription: "White noise")
        item.button!.target = self
        item.button!.action = #selector(toggle)
        playing = false

        engine.attach(player)
        try! engine.connectNode(player, to: engine.mainMixerNode, format: file.processingFormat)
        // Two rounds are always queued, so the next one follows without a gap.
        schedule()
        schedule()
        NotificationCenter.default.addObserver(self, selector: #selector(outputChanged), name: .AVAudioEngineConfigurationChange, object: engine)
    }

    func schedule() {
        player.scheduleSegment(file, startingFrame: 0, frameCount: AVAudioFrameCount(file.length), at: nil) {
            DispatchQueue.main.async { self.schedule() }
        }
    }

    func play() {
        playing = (try? engine.start()) != nil && (try? player.playAudio()) != nil
    }

    @objc func toggle() {
        if playing {
            player.pause()
            engine.pause()
            playing = false
        } else {
            play()
        }
    }

    // The engine stops itself when the new output has another format. The player sounds again only after a pause.
    @objc func outputChanged() {
        DispatchQueue.main.async {
            if self.playing {
                self.player.pause()
                self.play()
            }
        }
    }
}

let app = App()
NSApplication.shared.delegate = app
NSApplication.shared.run()
