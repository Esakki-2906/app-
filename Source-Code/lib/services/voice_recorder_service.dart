import 'package:speech_to_text/speech_to_text.dart';

/// Availability status for on-device / browser voice transcription.
enum VoiceAvailability {
  unknown,
  available,
  unavailable,
}

/// Thin abstraction over speech-to-text with graceful typed-vent fallback.
///
/// Works on Android (device STT) and supported browsers (Web Speech API)
/// without failing when microphone access or speech services are absent.
class VoiceRecorderService {
  VoiceRecorderService({SpeechToText? speech})
      : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  VoiceAvailability _availability = VoiceAvailability.unknown;
  String? _lastError;

  VoiceAvailability get availability => _availability;
  bool get isAvailable => _availability == VoiceAvailability.available;
  bool get isListening => _speech.isListening;
  String? get lastError => _lastError;

  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String message)? onError,
  }) async {
    if (_availability == VoiceAvailability.available) return true;
    try {
      final ok = await _speech.initialize(
        onStatus: (status) => onStatus?.call(status),
        onError: (err) {
          _lastError = err.errorMsg;
          onError?.call(err.errorMsg);
        },
      );
      _availability =
          ok ? VoiceAvailability.available : VoiceAvailability.unavailable;
      if (!ok) {
        _lastError = 'Microphone transcription unavailable here — type freely below.';
      }
      return ok;
    } catch (e) {
      _availability = VoiceAvailability.unavailable;
      _lastError = 'Voice input unavailable on this device — type freely below.';
      return false;
    }
  }

  Future<bool> startListening({
    required void Function(String recognizedWords, bool isFinal) onResult,
    void Function(double level)? onSoundLevel,
    void Function(String status)? onStatus,
    void Function(String message)? onError,
  }) async {
    final ready = await initialize(onStatus: onStatus, onError: onError);
    if (!ready) return false;

    try {
      await _speech.listen(
        onResult: (result) {
          onResult(result.recognizedWords, result.finalResult);
        },
        onSoundLevelChange: onSoundLevel,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.dictation,
        ),
      );
      return true;
    } catch (_) {
      _lastError = 'Could not start listening — you can still type your vent.';
      onError?.call(_lastError!);
      return false;
    }
  }

  Future<void> stopListening() async {
    try {
      if (_speech.isListening) {
        await _speech.stop();
      }
    } catch (_) {
      // Ignore stop failures when browser/platform already ended session.
    }
  }

  Future<void> cancel() async {
    try {
      if (_speech.isListening) {
        await _speech.cancel();
      }
    } catch (_) {
      // Ignore cancel failures safely.
    }
  }
}
