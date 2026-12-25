import Cocoa
import Carbon
import ApplicationServices
import AVFoundation

// MARK: - Simple File Logger

enum Log {
    static let path = "/tmp/grokvoice.log"
    static func write(_ msg: String) {
        let line = "[\(ISO8601DateFormatter().string(from: Date()))] \(msg)\n"
        if let data = line.data(using: .utf8) {
            if FileManager.default.fileExists(atPath: path),
               let fh = FileHandle(forWritingAtPath: path) {
                fh.seekToEndOfFile()
                fh.write(data)
                try? fh.close()
            } else {
                try? data.write(to: URL(fileURLWithPath: path))
            }
        }
    }
}

// MARK: - Hotkey Model & Persistence

struct HotkeyConfig: Codable, Equatable {
    var keyCode: UInt32
    var carbonModifiers: UInt32

    static let defaultConfig = HotkeyConfig(
        keyCode: UInt32(kVK_Space),
        carbonModifiers: UInt32(optionKey | shiftKey)
    )

    var displayString: String {
        var parts = ""
        if carbonModifiers & UInt32(controlKey) != 0 { parts += "⌃" }
        if carbonModifiers & UInt32(optionKey) != 0 { parts += "⌥" }
        if carbonModifiers & UInt32(shiftKey) != 0 { parts += "⇧" }
        if carbonModifiers & UInt32(cmdKey) != 0 { parts += "⌘" }
        parts += Self.keyName(for: keyCode)
        return parts
    }

    static func carbonModifiers(from flags: NSEvent.ModifierFlags) -> UInt32 {
        var mods: UInt32 = 0
        if flags.contains(.command) { mods |= UInt32(cmdKey) }
        if flags.contains(.option) { mods |= UInt32(optionKey) }
        if flags.contains(.shift) { mods |= UInt32(shiftKey) }
        if flags.contains(.control) { mods |= UInt32(controlKey) }
        return mods
    }

    static func keyName(for keyCode: UInt32) -> String {
        switch Int(keyCode) {
        case kVK_Space: return "Space"
        case kVK_Return: return "Return"
        case kVK_Tab: return "Tab"
        case kVK_Escape: return "Esc"
        case kVK_Delete: return "Delete"
        case kVK_ANSI_A: return "A"
        case kVK_ANSI_B: return "B"
        case kVK_ANSI_C: return "C"
        case kVK_ANSI_D: return "D"
        case kVK_ANSI_E: return "E"
        case kVK_ANSI_F: return "F"
        case kVK_ANSI_G: return "G"
        case kVK_ANSI_H: return "H"
        case kVK_ANSI_I: return "I"
        case kVK_ANSI_J: return "J"
        case kVK_ANSI_K: return "K"
        case kVK_ANSI_L: return "L"
        case kVK_ANSI_M: return "M"
        case kVK_ANSI_N: return "N"
        case kVK_ANSI_O: return "O"
        case kVK_ANSI_P: return "P"
        case kVK_ANSI_Q: return "Q"
        case kVK_ANSI_R: return "R"
        case kVK_ANSI_S: return "S"
        case kVK_ANSI_T: return "T"
        case kVK_ANSI_U: return "U"
        case kVK_ANSI_V: return "V"
        case kVK_ANSI_W: return "W"
        case kVK_ANSI_X: return "X"
        case kVK_ANSI_Y: return "Y"
        case kVK_ANSI_Z: return "Z"
        case kVK_ANSI_0: return "0"
        case kVK_ANSI_1: return "1"
        case kVK_ANSI_2: return "2"
        case kVK_ANSI_3: return "3"
        case kVK_ANSI_4: return "4"
        case kVK_ANSI_5: return "5"
        case kVK_ANSI_6: return "6"
        case kVK_ANSI_7: return "7"
        case kVK_ANSI_8: return "8"
        case kVK_ANSI_9: return "9"
        case kVK_F1: return "F1"
        case kVK_F2: return "F2"
        case kVK_F3: return "F3"
        case kVK_F4: return "F4"
        case kVK_F5: return "F5"
        case kVK_F6: return "F6"
        case kVK_F7: return "F7"
        case kVK_F8: return "F8"
        case kVK_F9: return "F9"
        case kVK_F10: return "F10"
        case kVK_F11: return "F11"
        case kVK_F12: return "F12"
        case kVK_ANSI_Period: return "."
        case kVK_ANSI_Comma: return ","
        case kVK_ANSI_Slash: return "/"
        case kVK_ANSI_Semicolon: return ";"
        case kVK_ANSI_Quote: return "'"
        case kVK_ANSI_LeftBracket: return "["
        case kVK_ANSI_RightBracket: return "]"
        case kVK_ANSI_Backslash: return "\\"
        case kVK_ANSI_Minus: return "-"
        case kVK_ANSI_Equal: return "="
        case kVK_ANSI_Grave: return "`"
        default: return "Key(\(keyCode))"
        }
    }
}

// MARK: - LaunchAgent Helper

enum LaunchAtLogin {
    static let label = "com.zandman.grokvoice"
    static var plistURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/\(label).plist")
    }

    static var isEnabled: Bool {
        FileManager.default.fileExists(atPath: plistURL.path)
    }

    static func setEnabled(_ enabled: Bool) {
        let fm = FileManager.default
        if enabled {
            let dir = plistURL.deletingLastPathComponent()
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
            let execPath = Bundle.main.executablePath ?? "/Applications/GrokVoice.app/Contents/MacOS/GrokVoice"
            let dict: [String: Any] = [
                "Label": label,
                "ProgramArguments": [execPath],
                "RunAtLoad": true,
                "KeepAlive": false
            ]
            if let data = try? PropertyListSerialization.data(fromPropertyList: dict, format: .xml, options: 0) {
                try? data.write(to: plistURL, options: .atomic)
            }
        } else {
            try? fm.removeItem(at: plistURL)
        }
    }
}

// MARK: - Standalone Offline Whisper "Hey Grok" Wake-Word Listener

final class WhisperWakeListener {
    private let audioEngine = AVAudioEngine()
    private let sampleLock = NSLock()
    private let inferQueue = DispatchQueue(label: "com.zandman.grokvoice.whisper", qos: .userInitiated)

    private let targetSampleRate: Double = 16000.0
    private let maxRingSamples = 16000 * 3
    private var ringSamples: [Int16] = []
    private var lastSpeechTime: Date = .distantPast
    private var lastInferTime: Date = .distantPast
    private var isInferring = false
    private var checkTimer: Timer?

    private(set) var isListening = false
    var onWakeDetected: (() -> Void)?
    var onStatusChange: ((String?) -> Void)?

    private static var whisperCLI: String {
        for candidate in ["/opt/homebrew/bin/whisper-cli", "/usr/local/bin/whisper-cli"] {
            if FileManager.default.isExecutableFile(atPath: candidate) {
                return candidate
            }
        }
        return "/opt/homebrew/bin/whisper-cli"
    }
    private static var modelPath: String {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/GrokVoice/ggml-tiny.en-q5_1.bin")
            .path
    }
    private static let tempWavPath = "/tmp/grokvoice-wake.wav"

    private static let wakePhrases = [
        "hey grok",
        "hey grock",
        "hey groc",
        "hey grog",
        "hey gruk",
        "hey gronk",
        "hey groks",
        "hey brock",
        "hey rock"
    ]

    func start() {
        guard !isListening else { return }
        guard FileManager.default.isExecutableFile(atPath: Self.whisperCLI),
              FileManager.default.fileExists(atPath: Self.modelPath) else {
            let msg = "Whisper model or whisper-cli missing"
            Log.write("wake: \(msg)")
            onStatusChange?(msg)
            return
        }

        requestMicPermission { [weak self] granted in
            DispatchQueue.main.async {
                guard let self else { return }
                guard granted else {
                    Log.write("wake: microphone permission denied")
                    self.onStatusChange?("Allow Microphone for GrokVoice in System Settings")
                    return
                }
                self.onStatusChange?(nil)
                self.startEngine()
            }
        }
    }

    func stop() {
        checkTimer?.invalidate()
        checkTimer = nil
        isListening = false
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        sampleLock.lock()
        ringSamples.removeAll(keepingCapacity: true)
        sampleLock.unlock()
        Log.write("wake: stopped")
    }

    private func requestMicPermission(completion: @escaping (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .audio) { granted in
                completion(granted)
            }
        default:
            completion(false)
        }
    }

    private func startEngine() {
        let inputNode = audioEngine.inputNode
        let hwFormat = inputNode.outputFormat(forBus: 0)
        guard hwFormat.sampleRate > 0, hwFormat.channelCount > 0 else {
            Log.write("wake: invalid input audio format")
            onStatusChange?("No microphone input detected")
            return
        }

        guard let targetFormat = AVAudioFormat(
            commonFormat: .pcmFormatInt16,
            sampleRate: targetSampleRate,
            channels: 1,
            interleaved: true
        ), let converter = AVAudioConverter(from: hwFormat, to: targetFormat) else {
            Log.write("wake: failed to create AVAudioConverter")
            onStatusChange?("Audio converter init failed")
            return
        }

        sampleLock.lock()
        ringSamples.removeAll(keepingCapacity: true)
        ringSamples.reserveCapacity(maxRingSamples)
        lastSpeechTime = .distantPast
        lastInferTime = .distantPast
        sampleLock.unlock()

        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 2048, format: hwFormat) { [weak self] buffer, _ in
            guard let self else { return }
            let ratio = self.targetSampleRate / hwFormat.sampleRate
            let outFrames = AVAudioFrameCount(Double(buffer.frameLength) * ratio) + 64
            guard let outBuf = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: outFrames) else { return }

            var consumed = false
            var convErr: NSError?
            let status = converter.convert(to: outBuf, error: &convErr) { _, outStatus in
                if consumed {
                    outStatus.pointee = .noDataNow
                    return nil
                }
                consumed = true
                outStatus.pointee = .haveData
                return buffer
            }
            guard status != .error, let ptr = outBuf.int16ChannelData?[0], outBuf.frameLength > 0 else { return }

            let count = Int(outBuf.frameLength)
            var sumSq: Float = 0
            for i in 0..<count {
                let s = Float(ptr[i]) / 32768.0
                sumSq += s * s
            }
            let rms = sqrtf(sumSq / Float(count))

            self.sampleLock.lock()
            if rms > 0.012 {
                self.lastSpeechTime = Date()
            }
            let slice = UnsafeBufferPointer(start: ptr, count: count)
            self.ringSamples.append(contentsOf: slice)
            if self.ringSamples.count > self.maxRingSamples {
                self.ringSamples.removeFirst(self.ringSamples.count - self.maxRingSamples)
            }
            self.sampleLock.unlock()
        }

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            Log.write("wake: audioEngine start failed: \(error)")
            onStatusChange?("Could not access microphone")
            return
        }

        isListening = true
        Log.write("wake: Whisper listener active (hwRate=\(Int(hwFormat.sampleRate))Hz -> 16kHz)")

        checkTimer?.invalidate()
        checkTimer = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: true) { [weak self] _ in
            self?.maybeRunWhisper()
        }
    }

    private func maybeRunWhisper() {
        guard isListening, !isInferring else { return }

        let now = Date()
        sampleLock.lock()
        let sinceSpeech = now.timeIntervalSince(lastSpeechTime)
        let sinceInfer = now.timeIntervalSince(lastInferTime)
        let hasAudio = ringSamples.count >= 16000
        let snapshot: [Int16] = (sinceSpeech < 1.3 && sinceInfer >= 0.9 && hasAudio)
            ? Array(ringSamples.suffix(16000 * 2))
            : []
        sampleLock.unlock()

        guard !snapshot.isEmpty else { return }

        isInferring = true
        lastInferTime = now

        inferQueue.async { [weak self] in
            guard let self else { return }
            defer { self.isInferring = false }

            guard self.writeWav(samples: snapshot, to: Self.tempWavPath) else { return }
            let rawText = self.runWhisperCLI(wavPath: Self.tempWavPath)
            let norm = self.normalize(rawText)
            guard !norm.isEmpty else { return }

            for phrase in Self.wakePhrases {
                if norm.range(of: phrase) != nil {
                    Log.write("wake: MATCH '\(phrase)' in '\(norm)' -> handing off to Grok Bot")
                    DispatchQueue.main.async { [weak self] in
                        self?.stop()
                        self?.onWakeDetected?()
                    }
                    return
                }
            }
        }
    }

    private func writeWav(samples: [Int16], to path: String) -> Bool {
        let dataSize = UInt32(samples.count * 2)
        let chunkSize = 36 + dataSize
        var header = Data(capacity: 44 + Int(dataSize))

        func appendASCII(_ s: String) { header.append(contentsOf: s.utf8) }
        func appendU32(_ v: UInt32) { var le = v.littleEndian; header.append(Data(bytes: &le, count: 4)) }
        func appendU16(_ v: UInt16) { var le = v.littleEndian; header.append(Data(bytes: &le, count: 2)) }

        appendASCII("RIFF")
        appendU32(chunkSize)
        appendASCII("WAVE")
        appendASCII("fmt ")
        appendU32(16)
        appendU16(1)
        appendU16(1)
        appendU32(16000)
        appendU32(32000)
        appendU16(2)
        appendU16(16)
        appendASCII("data")
        appendU32(dataSize)

        samples.withUnsafeBufferPointer { buf in
            if let base = buf.baseAddress {
                header.append(UnsafeBufferPointer(start: UnsafeRawPointer(base).assumingMemoryBound(to: UInt8.self), count: Int(dataSize)))
            }
        }

        do {
            try header.write(to: URL(fileURLWithPath: path), options: .atomic)
            return true
        } catch {
            return false
        }
    }

    private func runWhisperCLI(wavPath: String) -> String {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: Self.whisperCLI)
        proc.arguments = [
            "-m", Self.modelPath,
            "-l", "en",
            "-np",
            "-nt",
            "-bs", "1",
            "-bo", "1",
            "--prompt", "Hey Grok",
            "-f", wavPath
        ]
        let outPipe = Pipe()
        proc.standardOutput = outPipe
        proc.standardError = FileHandle.nullDevice
        do {
            try proc.run()
            proc.waitUntilExit()
            let data = outPipe.fileHandleForReading.readDataToEndOfFile()
            return String(data: data, encoding: .utf8) ?? ""
        } catch {
            return ""
        }
    }

    private func normalize(_ text: String) -> String {
        let lowered = text.lowercased()
        let allowed = lowered.map { ch -> Character in
            (ch.isLetter || ch.isNumber || ch == " ") ? ch : " "
        }
        return String(allowed).split(separator: " ").joined(separator: " ")
    }
}

// MARK: - Global Hotkey Manager (Main toggle + temporary Esc-to-end-call)

final class HotkeyManager {
    private var mainHotKeyRef: EventHotKeyRef?
    private var escHotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?
    private var mainCallback: (() -> Void)?
    private var escCallback: (() -> Void)?

    private func ensureHandlerInstalled() -> Bool {
        if eventHandlerRef != nil { return true }
        var eventSpec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        let selfPtr = Unmanaged.passUnretained(self).toOpaque()
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, userData in
                guard let userData, let event else { return noErr }
                var hkID = EventHotKeyID()
                let err = GetEventParameter(
                    event,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hkID
                )
                guard err == noErr else { return noErr }
                let mgr = Unmanaged<HotkeyManager>.fromOpaque(userData).takeUnretainedValue()
                DispatchQueue.main.async {
                    if hkID.id == 1 {
                        mgr.mainCallback?()
                    } else if hkID.id == 2 {
                        mgr.escCallback?()
                    }
                }
                return noErr
            },
            1,
            &eventSpec,
            selfPtr,
            &eventHandlerRef
        )
        return status == noErr
    }

    func register(config: HotkeyConfig, onTrigger: @escaping () -> Void) -> Bool {
        unregisterMain()
        mainCallback = onTrigger
        guard ensureHandlerInstalled() else { return false }

        let hotKeyID = EventHotKeyID(signature: OSType(0x47564348), id: 1) // 'GVCH'
        let statusReg = RegisterEventHotKey(
            config.keyCode,
            config.carbonModifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &mainHotKeyRef
        )
        return statusReg == noErr
    }

    func registerEscape(onEscape: @escaping () -> Void) {
        unregisterEscape()
        escCallback = onEscape
        guard ensureHandlerInstalled() else { return }
        let escID = EventHotKeyID(signature: OSType(0x47564348), id: 2)
        RegisterEventHotKey(
            UInt32(kVK_Escape),
            0,
            escID,
            GetApplicationEventTarget(),
            0,
            &escHotKeyRef
        )
        Log.write("registered temporary Esc hotkey")
    }

    func unregisterEscape() {
        if let ref = escHotKeyRef {
            UnregisterEventHotKey(ref)
            escHotKeyRef = nil
            Log.write("unregistered temporary Esc hotkey")
        }
    }

    func unregisterMain() {
        if let ref = mainHotKeyRef {
            UnregisterEventHotKey(ref)
            mainHotKeyRef = nil
        }
    }

    func unregisterAll() {
        unregisterMain()
        unregisterEscape()
        if let handler = eventHandlerRef {
            RemoveEventHandler(handler)
            eventHandlerRef = nil
        }
    }

    deinit { unregisterAll() }
}

// MARK: - Grok Bot Accessibility Trigger

enum GrokBotTrigger {
    static let bundleID = "com.anysphere.sand"
    static let appPath = "/Applications/Grok Bot.app"
    static let endCallLabels: Set<String> = [
        "end call",
        "end voice chat",
        "stop voice chat",
        "hang up",
        "leave call",
        "end the current voice chat"
    ]

    enum TriggerResult {
        case startedCall
        case endedCall
        case needsAccessibility
        case appNotFound
        case buttonNotFound
    }

    enum CallState {
        case active
        case ended
        case indeterminate
    }

    static func checkCallState() -> CallState {
        guard AXIsProcessTrusted() else { return .indeterminate }
        guard let running = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first else {
            return .ended
        }
        if running.isHidden {
            return .indeterminate
        }
        let appEl = AXUIElementCreateApplication(running.processIdentifier)
        AXUIElementSetAttributeValue(appEl, "AXManualAccessibility" as CFString, kCFBooleanTrue)
        guard let windows = copyAttr(appEl, kAXWindowsAttribute) as? [AXUIElement], !windows.isEmpty else {
            return .indeterminate
        }
        if findEndCallButton(in: appEl) != nil {
            return .active
        }
        if findVoiceChatButton(in: appEl) != nil {
            return .ended
        }
        return .indeterminate
    }

    /// Waits until Grok Bot's live call UI actually mounts, then fires the "go ahead" chime!
    static func waitForCallReadyThenChime() {
        DispatchQueue.global(qos: .userInitiated).async {
            for _ in 0..<18 { // up to ~2.7s
                Thread.sleep(forTimeInterval: 0.15)
                if checkCallState() == .active {
                    // Brief extra 250ms for WebRTC mic stream to open
                    Thread.sleep(forTimeInterval: 0.25)
                    DispatchQueue.main.async {
                        Log.write("callReady: live call UI mounted -> playing go-ahead chime")
                        if let snd = NSSound(named: NSSound.Name("Tink")) {
                            snd.volume = 0.4
                            snd.play()
                        }
                    }
                    return
                }
            }
            // Fallback if Grok Bot was hidden during cold boot so AX couldn't inspect End button
            DispatchQueue.main.async {
                Log.write("callReady: fallback chime")
                if let snd = NSSound(named: NSSound.Name("Tink")) {
                    snd.volume = 0.4
                    snd.play()
                }
            }
        }
    }

    static func endVoiceChatIfActive(completion: @escaping (Bool) -> Void) {
        guard AXIsProcessTrusted() else {
            completion(false)
            return
        }
        guard let running = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first else {
            completion(false)
            return
        }

        let wasHidden = running.isHidden
        let previousFrontApp = NSWorkspace.shared.frontmostApplication

        DispatchQueue.global(qos: .userInteractive).async {
            if wasHidden {
                DispatchQueue.main.sync {
                    _ = running.unhide()
                }
                Thread.sleep(forTimeInterval: 0.18)
            }

            let appEl = AXUIElementCreateApplication(running.processIdentifier)
            AXUIElementSetAttributeValue(appEl, "AXManualAccessibility" as CFString, kCFBooleanTrue)

            var ended = false
            for attempt in 0..<8 {
                if attempt > 0 { Thread.sleep(forTimeInterval: 0.15) }
                if let endBtn = findEndCallButton(in: appEl) {
                    let err = AXUIElementPerformAction(endBtn, kAXPressAction as CFString)
                    Log.write("endVoiceChat: pressed end btn -> \(err.rawValue)")
                    if err == .success {
                        ended = true
                        break
                    }
                }
            }

            if wasHidden {
                Thread.sleep(forTimeInterval: 0.15)
                DispatchQueue.main.async {
                    running.hide()
                    if let prev = previousFrontApp, prev.bundleIdentifier != bundleID {
                        prev.activate(options: [])
                    }
                }
            }

            DispatchQueue.main.async { completion(ended) }
        }
    }

    static func toggleVoiceChat(
        defaultToGrokBot: Bool,
        silentBackground: Bool,
        completion: @escaping (TriggerResult) -> Void
    ) {
        guard AXIsProcessTrusted() else {
            Log.write("trigger: NOT AXIsProcessTrusted")
            let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            AXIsProcessTrustedWithOptions(opts)
            completion(.needsAccessibility)
            return
        }

        let appURL = URL(fileURLWithPath: appPath)
        guard FileManager.default.fileExists(atPath: appURL.path) else {
            Log.write("trigger: Grok Bot.app not found")
            completion(.appNotFound)
            return
        }

        let previousFrontApp = NSWorkspace.shared.frontmostApplication
        let wasGrokFront = (previousFrontApp?.bundleIdentifier == bundleID)
        let runningBefore = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first

        if let running = runningBefore, !running.isHidden, hasOpenWindow(pid: running.processIdentifier) {
            let appEl = AXUIElementCreateApplication(running.processIdentifier)
            AXUIElementSetAttributeValue(appEl, "AXManualAccessibility" as CFString, kCFBooleanTrue)
            if let endBtn = findEndCallButton(in: appEl) {
                let err = AXUIElementPerformAction(endBtn, kAXPressAction as CFString)
                Log.write("toggle: found active call, pressed end -> \(err.rawValue)")
                if err == .success {
                    completion(.endedCall)
                    return
                }
            }

            Log.write("trigger: warm background path (pid=\(running.processIdentifier))")
            if !silentBackground {
                running.activate(options: [.activateAllWindows])
            }
            runAXSequence(
                pid: running.processIdentifier,
                attempts: 20,
                delay: 0.2,
                defaultToGrokBot: defaultToGrokBot,
                hideAfterClick: false,
                restorePrevApp: nil,
                completion: completion
            )
            return
        }

        Log.write("trigger: cold/reopen path")
        let cfg = NSWorkspace.OpenConfiguration()
        cfg.activates = !silentBackground
        cfg.hides = false
        NSWorkspace.shared.openApplication(at: appURL, configuration: cfg) { app, err in
            guard let app else {
                Log.write("trigger: openApplication failed: \(String(describing: err))")
                DispatchQueue.main.async { completion(.appNotFound) }
                return
            }
            Log.write("trigger: openApplication pid=\(app.processIdentifier)")
            if silentBackground && !wasGrokFront,
               let prev = previousFrontApp,
               prev.bundleIdentifier != bundleID {
                DispatchQueue.main.async {
                    prev.activate(options: [])
                }
            }
            runAXSequence(
                pid: app.processIdentifier,
                attempts: 60,
                delay: 0.25,
                defaultToGrokBot: defaultToGrokBot,
                hideAfterClick: silentBackground && !wasGrokFront,
                restorePrevApp: (silentBackground && !wasGrokFront) ? previousFrontApp : nil,
                completion: completion
            )
        }
    }

    private static func hasOpenWindow(pid: pid_t) -> Bool {
        let appEl = AXUIElementCreateApplication(pid)
        if let windows = copyAttr(appEl, kAXWindowsAttribute) as? [AXUIElement] {
            return !windows.isEmpty
        }
        return false
    }

    private static func runAXSequence(
        pid: pid_t,
        attempts: Int,
        delay: TimeInterval,
        defaultToGrokBot: Bool,
        hideAfterClick: Bool,
        restorePrevApp: NSRunningApplication?,
        completion: @escaping (TriggerResult) -> Void
    ) {
        DispatchQueue.global(qos: .userInteractive).async {
            var switchedBot = !defaultToGrokBot

            for attempt in 0..<attempts {
                if attempt > 0 {
                    Thread.sleep(forTimeInterval: delay)
                }

                let liveApp = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first
                let currentPID = liveApp?.processIdentifier ?? pid
                let appEl = AXUIElementCreateApplication(currentPID)
                AXUIElementSetAttributeValue(appEl, "AXManualAccessibility" as CFString, kCFBooleanTrue)

                if let endBtn = findEndCallButton(in: appEl) {
                    let err = AXUIElementPerformAction(endBtn, kAXPressAction as CFString)
                    Log.write("attempt \(attempt): active call detected, pressed end -> \(err.rawValue)")
                    if err == .success {
                        if hideAfterClick {
                            Thread.sleep(forTimeInterval: 0.2)
                            DispatchQueue.main.async {
                                liveApp?.hide()
                                if let prev = restorePrevApp, prev.bundleIdentifier != bundleID {
                                    prev.activate(options: [])
                                }
                            }
                        }
                        DispatchQueue.main.async { completion(.endedCall) }
                        return
                    }
                }

                if !switchedBot {
                    if isAlreadyOnGrokBotChat(in: appEl) {
                        Log.write("attempt \(attempt): already on Grok Bot chat")
                        switchedBot = true
                    } else if let sidebarBtn = findGrokBotSidebarButton(in: appEl) {
                        let err = AXUIElementPerformAction(sidebarBtn, kAXPressAction as CFString)
                        Log.write("attempt \(attempt): pressed Grok Bot sidebar btn -> \(err.rawValue)")
                        if err == .success {
                            switchedBot = true
                            Thread.sleep(forTimeInterval: 0.4)
                        }
                    } else if attempt >= 3 {
                        Log.write("attempt \(attempt): Grok Bot sidebar entry not found -> falling back to current chat")
                        switchedBot = true
                    }
                }

                if switchedBot, let voiceBtn = findVoiceChatButton(in: appEl) {
                    let err = AXUIElementPerformAction(voiceBtn, kAXPressAction as CFString)
                    Log.write("attempt \(attempt): pressed Start voice chat -> \(err.rawValue)")
                    if err == .success {
                        if hideAfterClick {
                            Thread.sleep(forTimeInterval: 0.6)
                            DispatchQueue.main.async {
                                liveApp?.hide()
                                if let prev = restorePrevApp, prev.bundleIdentifier != bundleID {
                                    prev.activate(options: [])
                                }
                            }
                        } else if let prev = restorePrevApp, prev.bundleIdentifier != bundleID {
                            DispatchQueue.main.async {
                                prev.activate(options: [])
                            }
                        }
                        DispatchQueue.main.async { completion(.startedCall) }
                        return
                    }
                }
            }

            Log.write("runAXSequence: timed out (switchedBot=\(switchedBot))")
            DispatchQueue.main.async { completion(.buttonNotFound) }
        }
    }

    private static func copyAttr(_ el: AXUIElement, _ name: String) -> AnyObject? {
        var value: AnyObject?
        return AXUIElementCopyAttributeValue(el, name as CFString, &value) == .success ? value : nil
    }

    private static func isAlreadyOnGrokBotChat(in appEl: AXUIElement) -> Bool {
        guard let windows = copyAttr(appEl, kAXWindowsAttribute) as? [AXUIElement] else { return false }
        for win in windows {
            var visited = 0
            if findElement(win, depth: 0, maxDepth: 20, visited: &visited, predicate: { el in
                guard let role = copyAttr(el, kAXRoleAttribute) as? String, role == "AXHeading" else { return false }
                let desc = (copyAttr(el, kAXDescriptionAttribute) as? String) ?? ""
                let title = (copyAttr(el, kAXTitleAttribute) as? String) ?? ""
                return desc == "Grok Bot" || title == "Grok Bot"
            }) != nil {
                return true
            }
        }
        return false
    }

    private static func findGrokBotSidebarButton(in appEl: AXUIElement) -> AXUIElement? {
        guard let windows = copyAttr(appEl, kAXWindowsAttribute) as? [AXUIElement] else { return nil }
        for win in windows {
            var visited = 0
            if let btn = findElement(win, depth: 0, maxDepth: 24, visited: &visited, predicate: { el in
                guard let role = copyAttr(el, kAXRoleAttribute) as? String, role == kAXButtonRole as String else { return false }
                let desc = (copyAttr(el, kAXDescriptionAttribute) as? String) ?? ""
                return desc == "Grok Bot" || desc.hasPrefix("Grok Bot,")
            }) {
                return btn
            }
        }
        return nil
    }

    private static func findVoiceChatButton(in appEl: AXUIElement) -> AXUIElement? {
        guard let windows = copyAttr(appEl, kAXWindowsAttribute) as? [AXUIElement] else { return nil }
        for win in windows {
            var visited = 0
            if let btn = findElement(win, depth: 0, maxDepth: 35, visited: &visited, predicate: { el in
                guard let role = copyAttr(el, kAXRoleAttribute) as? String, role == kAXButtonRole as String else { return false }
                let desc = ((copyAttr(el, kAXDescriptionAttribute) as? String) ?? "").lowercased()
                let title = ((copyAttr(el, kAXTitleAttribute) as? String) ?? "").lowercased()
                return desc == "start voice chat" || title == "start voice chat"
            }) {
                return btn
            }
        }
        return nil
    }

    private static func findEndCallButton(in appEl: AXUIElement) -> AXUIElement? {
        guard let windows = copyAttr(appEl, kAXWindowsAttribute) as? [AXUIElement] else { return nil }
        for win in windows {
            var visited = 0
            if let btn = findElement(win, depth: 0, maxDepth: 35, visited: &visited, predicate: { el in
                guard let role = copyAttr(el, kAXRoleAttribute) as? String, role == kAXButtonRole as String else { return false }
                let desc = ((copyAttr(el, kAXDescriptionAttribute) as? String) ?? "").lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                let title = ((copyAttr(el, kAXTitleAttribute) as? String) ?? "").lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                return endCallLabels.contains(desc) || endCallLabels.contains(title)
            }) {
                return btn
            }
        }
        return nil
    }

    private static func findElement(
        _ el: AXUIElement,
        depth: Int,
        maxDepth: Int,
        visited: inout Int,
        predicate: (AXUIElement) -> Bool
    ) -> AXUIElement? {
        if depth > maxDepth || visited > 8000 { return nil }
        visited += 1
        if predicate(el) { return el }
        if let children = copyAttr(el, kAXChildrenAttribute) as? [AXUIElement] {
            for child in children {
                if let found = findElement(child, depth: depth + 1, maxDepth: maxDepth, visited: &visited, predicate: predicate) {
                    return found
                }
            }
        }
        return nil
    }
}

// MARK: - Shortcut Recorder Window

final class ShortcutRecorderWindow: NSWindow {
    private let label = NSTextField(labelWithString: "Press your new shortcut…")
    private let hint = NSTextField(labelWithString: "Use at least one modifier (⌘, ⌥, ⌃, ⇧) + a key.\nPress Esc to cancel.")
    private var monitor: Any?
    var onSave: ((HotkeyConfig) -> Void)?
    var onCancel: (() -> Void)?
    private var didSave = false

    init(current: HotkeyConfig) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 340, height: 140),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        title = "Set Grok Voice Shortcut"
        isReleasedWhenClosed = false
        level = .floating
        center()

        let content = NSView(frame: NSRect(x: 0, y: 0, width: 340, height: 140))
        label.font = .systemFont(ofSize: 20, weight: .semibold)
        label.alignment = .center
        label.frame = NSRect(x: 20, y: 78, width: 300, height: 32)
        label.stringValue = "Current: \(current.displayString)"

        hint.font = .systemFont(ofSize: 12)
        hint.textColor = .secondaryLabelColor
        hint.alignment = .center
        hint.maximumNumberOfLines = 2
        hint.frame = NSRect(x: 20, y: 26, width: 300, height: 40)

        content.addSubview(label)
        content.addSubview(hint)
        contentView = content
    }

    func startRecording() {
        NSApp.activate()
        makeKeyAndOrderFront(nil)
        stopMonitoring()
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            if event.keyCode == UInt16(kVK_Escape) {
                self.stopMonitoring()
                self.close()
                return nil
            }
            let flags = event.modifierFlags.intersection([.command, .option, .shift, .control])
            let mods = HotkeyConfig.carbonModifiers(from: flags)
            guard mods != 0 else {
                NSSound.beep()
                return nil
            }
            let cfg = HotkeyConfig(keyCode: UInt32(event.keyCode), carbonModifiers: mods)
            self.label.stringValue = cfg.displayString
            self.stopMonitoring()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                self.didSave = true
                self.close()
                self.onSave?(cfg)
            }
            return nil
        }
    }

    private func stopMonitoring() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
    }

    override func close() {
        stopMonitoring()
        super.close()
        if !didSave { onCancel?() }
    }
}

// MARK: - App Delegate

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private let hotkeyManager = HotkeyManager()
    private let wakeListener = WhisperWakeListener()
    private var recorderWindow: ShortcutRecorderWindow?
    private var callMonitorTimer: Timer?
    private var callStartedAt: Date = .distantPast
    private var consecutiveEndedChecks = 0

    private let defaultsKey = "GrokVoiceHotkeyConfig"
    private let defaultBotKey = "GrokVoiceDefaultToGrokBot"
    private let silentBgKey = "GrokVoiceSilentBackground"
    private let wakeWordKey = "GrokVoiceWakeWordEnabled"

    private var config: HotkeyConfig = .defaultConfig
    private var lastStatusNote: String?
    private var isCallActive = false

    private var defaultToGrokBot: Bool {
        get {
            if UserDefaults.standard.object(forKey: defaultBotKey) == nil { return true }
            return UserDefaults.standard.bool(forKey: defaultBotKey)
        }
        set { UserDefaults.standard.set(newValue, forKey: defaultBotKey) }
    }

    private var silentBackground: Bool {
        get {
            if UserDefaults.standard.object(forKey: silentBgKey) == nil { return true }
            return UserDefaults.standard.bool(forKey: silentBgKey)
        }
        set { UserDefaults.standard.set(newValue, forKey: silentBgKey) }
    }

    private var wakeWordEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: wakeWordKey) == nil { return true }
            return UserDefaults.standard.bool(forKey: wakeWordKey)
        }
        set { UserDefaults.standard.set(newValue, forKey: wakeWordKey) }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        loadConfig()
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        registerCurrentHotkey()

        wakeListener.onWakeDetected = { [weak self] in
            guard let self, !self.isCallActive else { return }
            self.startVoice(playReadyChime: true)
        }
        wakeListener.onStatusChange = { [weak self] note in
            self?.lastStatusNote = note
            self?.updateStatusIcon()
        }

        if wakeWordEnabled {
            wakeListener.start()
        }
        updateStatusIcon()
        Log.write("launched GrokVoice v1.0.0 trusted=\(AXIsProcessTrusted()) wakeEnabled=\(wakeWordEnabled)")

        if !AXIsProcessTrusted() {
            let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            AXIsProcessTrustedWithOptions(opts)
        }
    }

    private func updateStatusIcon() {
        guard let button = statusItem.button else { return }
        let symbolName: String
        if isCallActive {
            symbolName = "waveform.circle.fill"
        } else if wakeWordEnabled && wakeListener.isListening {
            symbolName = "waveform.badge.mic"
        } else {
            symbolName = "waveform.circle"
        }
        if let img = NSImage(systemSymbolName: symbolName, accessibilityDescription: "Grok Voice")
            ?? NSImage(systemSymbolName: "waveform.circle", accessibilityDescription: "Grok Voice") {
            img.isTemplate = true
            button.image = img
        } else {
            button.title = "GV"
        }
    }

    private func loadConfig() {
        if let data = UserDefaults.standard.data(forKey: defaultsKey),
           let saved = try? JSONDecoder().decode(HotkeyConfig.self, from: data) {
            config = saved
        }
    }

    private func saveConfig(_ newConfig: HotkeyConfig) {
        config = newConfig
        if let data = try? JSONEncoder().encode(newConfig) {
            UserDefaults.standard.set(data, forKey: defaultsKey)
        }
        registerCurrentHotkey()
    }

    private func registerCurrentHotkey() {
        let ok = hotkeyManager.register(config: config) { [weak self] in
            self?.triggerVoice()
        }
        if !ok {
            lastStatusNote = "Could not register \(config.displayString) (already in use)"
        }
    }

    private func startCallMonitor() {
        stopCallMonitor()
        callStartedAt = Date()
        consecutiveEndedChecks = 0
        callMonitorTimer = Timer.scheduledTimer(withTimeInterval: 1.8, repeats: true) { [weak self] _ in
            guard let self, self.isCallActive else { return }
            guard Date().timeIntervalSince(self.callStartedAt) >= 3.0 else { return }
            DispatchQueue.global(qos: .utility).async {
                let state = GrokBotTrigger.checkCallState()
                DispatchQueue.main.async {
                    guard self.isCallActive else { return }
                    switch state {
                    case .ended:
                        self.consecutiveEndedChecks += 1
                        if self.consecutiveEndedChecks >= 2 {
                            Log.write("callMonitor: detected call ended inside Grok Bot -> resetting state & resuming wake listener")
                            self.setCallActive(false)
                        }
                    case .active:
                        self.consecutiveEndedChecks = 0
                    case .indeterminate:
                        break
                    }
                }
            }
        }
    }

    private func stopCallMonitor() {
        callMonitorTimer?.invalidate()
        callMonitorTimer = nil
        consecutiveEndedChecks = 0
    }

    private func setCallActive(_ active: Bool) {
        isCallActive = active
        if active {
            hotkeyManager.registerEscape { [weak self] in
                self?.endActiveCall()
            }
            startCallMonitor()
        } else {
            stopCallMonitor()
            hotkeyManager.unregisterEscape()
            if wakeWordEnabled {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
                    guard let self, !self.isCallActive, self.wakeWordEnabled else { return }
                    self.wakeListener.start()
                    self.updateStatusIcon()
                }
            }
        }
        updateStatusIcon()
    }

    private func startVoice(playReadyChime: Bool) {
        GrokBotTrigger.toggleVoiceChat(
            defaultToGrokBot: defaultToGrokBot,
            silentBackground: silentBackground
        ) { [weak self] result in
            guard let self else { return }
            switch result {
            case .startedCall:
                self.lastStatusNote = nil
                self.setCallActive(true)
                if playReadyChime {
                    GrokBotTrigger.waitForCallReadyThenChime()
                }
            case .endedCall:
                self.lastStatusNote = nil
                self.setCallActive(false)
            case .needsAccessibility:
                self.setCallActive(false)
                self.lastStatusNote = "Enable Accessibility for GrokVoice in System Settings"
                NSSound.beep()
            case .appNotFound:
                self.setCallActive(false)
                self.lastStatusNote = "Grok Bot.app not found in /Applications"
                NSSound.beep()
            case .buttonNotFound:
                self.setCallActive(false)
                self.lastStatusNote = "Start voice chat button not visible (clear draft box?)"
                NSSound.beep()
            }
        }
    }

    @objc private func endActiveCall() {
        GrokBotTrigger.endVoiceChatIfActive { [weak self] _ in
            self?.setCallActive(false)
        }
    }

    @objc private func triggerVoice() {
        if isCallActive {
            endActiveCall()
            return
        }
        wakeListener.stop()
        updateStatusIcon()
        startVoice(playReadyChime: true)
    }

    @objc private func openShortcutRecorder() {
        hotkeyManager.unregisterAll()
        let win = ShortcutRecorderWindow(current: config)
        win.onSave = { [weak self] newCfg in
            self?.saveConfig(newCfg)
        }
        win.onCancel = { [weak self] in
            self?.registerCurrentHotkey()
        }
        recorderWindow = win
        win.startRecording()
    }

    @objc private func toggleWakeWord() {
        wakeWordEnabled = !wakeWordEnabled
        if wakeWordEnabled && !isCallActive {
            wakeListener.start()
        } else {
            wakeListener.stop()
        }
        updateStatusIcon()
    }

    @objc private func toggleDefaultBot() {
        defaultToGrokBot = !defaultToGrokBot
    }

    @objc private func toggleSilentBackground() {
        silentBackground = !silentBackground
    }

    @objc private func toggleLaunchAtLogin() {
        LaunchAtLogin.setEnabled(!LaunchAtLogin.isEnabled)
    }

    @objc private func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func quitApp() {
        stopCallMonitor()
        wakeListener.stop()
        NSApp.terminate(nil)
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        if isCallActive {
            let stopItem = NSMenuItem(
                title: "End Voice Chat  (Esc or \(config.displayString))",
                action: #selector(endActiveCall),
                keyEquivalent: ""
            )
            stopItem.target = self
            menu.addItem(stopItem)
        } else {
            let triggerItem = NSMenuItem(
                title: "Start Grok Voice Chat  (\(config.displayString))",
                action: #selector(triggerVoice),
                keyEquivalent: ""
            )
            triggerItem.target = self
            menu.addItem(triggerItem)
        }

        let wakeItem = NSMenuItem(
            title: "Listen for \"Hey Grok\"",
            action: #selector(toggleWakeWord),
            keyEquivalent: ""
        )
        wakeItem.target = self
        wakeItem.state = wakeWordEnabled ? .on : .off
        menu.addItem(wakeItem)

        let changeItem = NSMenuItem(
            title: "Change Shortcut…",
            action: #selector(openShortcutRecorder),
            keyEquivalent: ""
        )
        changeItem.target = self
        menu.addItem(changeItem)

        menu.addItem(.separator())

        let botItem = NSMenuItem(
            title: "Always Open Grok Bot Chat",
            action: #selector(toggleDefaultBot),
            keyEquivalent: ""
        )
        botItem.target = self
        botItem.state = defaultToGrokBot ? .on : .off
        menu.addItem(botItem)

        let silentItem = NSMenuItem(
            title: "Silent Background Mode",
            action: #selector(toggleSilentBackground),
            keyEquivalent: ""
        )
        silentItem.target = self
        silentItem.state = silentBackground ? .on : .off
        menu.addItem(silentItem)

        let loginItem = NSMenuItem(
            title: "Launch at Login",
            action: #selector(toggleLaunchAtLogin),
            keyEquivalent: ""
        )
        loginItem.target = self
        loginItem.state = LaunchAtLogin.isEnabled ? .on : .off
        menu.addItem(loginItem)

        if !AXIsProcessTrusted() {
            let axItem = NSMenuItem(
                title: "Grant Accessibility Permission…",
                action: #selector(openAccessibilitySettings),
                keyEquivalent: ""
            )
            axItem.target = self
            menu.addItem(axItem)
        }

        if let note = lastStatusNote {
            menu.addItem(.separator())
            let noteItem = NSMenuItem(title: note, action: nil, keyEquivalent: "")
            noteItem.isEnabled = false
            menu.addItem(noteItem)
        }

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: "Quit GrokVoice",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
