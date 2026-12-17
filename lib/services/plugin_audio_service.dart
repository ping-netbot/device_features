import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'audio_service.dart';

/// The real implementation: record writes the file, audioplayers plays it back.
class PluginAudioService implements AudioService {
  PluginAudioService({AudioRecorder? recorder, AudioPlayer? player})
    : _recorder = recorder ?? AudioRecorder(),
      _player = player ?? AudioPlayer();

  final AudioRecorder _recorder;
  final AudioPlayer _player;

  String? _path;

  @override
  Future<bool> startRecording() async {
    if (!await _recorder.hasPermission()) {
      return false;
    }
    final Directory directory = await getTemporaryDirectory();
    _path = '${directory.path}/streetbite_recording.m4a';
    await _recorder.start(const RecordConfig(), path: _path!);
    return true;
  }

  @override
  Future<String?> stopRecording() async {
    final String? path = await _recorder.stop();
    return path ?? _path;
  }

  @override
  Future<void> play(String path) async {
    await _player.stop();
    await _player.play(DeviceFileSource(path));
  }

  @override
  Future<void> stopPlayback() => _player.stop();
}
