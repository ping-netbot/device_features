/// Recording and playback. The real implementation uses record and audioplayers.
abstract class AudioService {
  /// Starts recording to a temporary file. Returns false when the microphone is refused.
  Future<bool> startRecording();

  /// Stops recording and returns the path of the file, or null when nothing was recorded.
  Future<String?> stopRecording();

  /// Plays the recording at the given path.
  Future<void> play(String path);

  /// Stops playback.
  Future<void> stopPlayback();
}
