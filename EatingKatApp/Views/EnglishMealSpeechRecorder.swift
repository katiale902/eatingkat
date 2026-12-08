import AVFoundation
import Speech
import SwiftUI

/// English-only dictation. Audio buffers and transcription requests stay in memory.
@MainActor
final class EnglishMealSpeechRecorder: ObservableObject {
    @Published var transcript = ""
    @Published private(set) var isRecording = false
    @Published private(set) var message: String?

    private let audio = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var recognizer: SFSpeechRecognizer?

    func start() async {
        guard !isRecording else { return }
        message = nil
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US")),
              recognizer.isAvailable,
              recognizer.supportsOnDeviceRecognition else {
            message = "On-device English dictation is unavailable. Please type your foods instead."
            return
        }
        let speechAuthorized = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
        guard speechAuthorized else {
            message = "Speech recognition permission is required for dictation."
            return
        }
        let microphoneAuthorized = await AVAudioApplication.requestRecordPermission()
        guard microphoneAuthorized else {
            message = "Microphone permission is required for dictation."
            return
        }
        do {
            try AVAudioSession.sharedInstance().setCategory(.record, mode: .measurement, options: .duckOthers)
            try AVAudioSession.sharedInstance().setActive(true)
            let input = audio.inputNode
            let format = input.outputFormat(forBus: 0)
            let request = SFSpeechAudioBufferRecognitionRequest()
            request.requiresOnDeviceRecognition = true
            request.shouldReportPartialResults = true
            self.request = request
            self.recognizer = recognizer
            transcript = ""
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                request.append(buffer)
            }
            recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
                Task { @MainActor [weak self] in
                    guard let self, self.request === request else { return }
                    if let result { self.transcript = result.bestTranscription.formattedString }
                    if let error {
                        self.message = "Dictation stopped. Review the text or type your foods."
                        _ = error
                        self.stop()
                    } else if result?.isFinal == true {
                        self.stop()
                    }
                }
            }
            audio.prepare()
            try audio.start()
            isRecording = true
        } catch {
            message = "Unable to start the microphone. Enter your foods manually."
            stop()
        }
    }

    func stop() {
        if audio.isRunning { audio.stop() }
        audio.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        recognitionTask?.cancel()
        request = nil
        recognitionTask = nil
        recognizer = nil
        isRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    deinit {
        // The view calls stop on disappearance; avoid actor-isolated cleanup in deinit.
    }
}
