import 'package:material_ui/material_ui.dart';

import '../services/app_services.dart';
import '../widgets/app_button.dart';
import '../widgets/notice_card.dart';

/// Phase 5: record a voice note and play it back.
class AudioScreen extends StatefulWidget {
  const AudioScreen({required this.services, super.key});

  final AppServices services;

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen> {
  bool _isRecording = false;
  String? _recordingPath;
  String? _message;

  /// Starts recording, or stops it and keeps the file the recorder returned.
  Future<void> _toggleRecording() async {
    if (!_isRecording) {
      final bool started = await widget.services.audio.startRecording();
      if (!mounted) {
        return;
      }
      setState(() {
        _isRecording = started;
        _message = started ? null : 'The microphone permission was refused.';
      });
      return;
    }
    final String? path = await widget.services.audio.stopRecording();
    if (!mounted) {
      return;
    }
    setState(() {
      _isRecording = false;
      _recordingPath = path;
      _message = path == null ? 'Nothing was recorded.' : 'Recording saved.';
    });
  }

  Future<void> _play() async {
    final String? path = _recordingPath;
    if (path == null) {
      return;
    }
    await widget.services.audio.play(path);
    if (!mounted) {
      return;
    }
    setState(() {
      _message = 'Playing the recording.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice recorder')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            const NoticeCard(
              title: 'Microphone',
              message:
                  'The recorder asks for the microphone permission the first time you '
                  'tap Record Audio. On iOS the permission text comes from Info.plist.',
              icon: Icons.mic_none,
            ),
            const SizedBox(height: 12),
            Center(
              child: Icon(
                _isRecording ? Icons.mic : Icons.mic_off,
                size: 64,
                color: _isRecording
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: _isRecording ? 'Stop recording' : 'Record Audio',
              icon: _isRecording ? Icons.stop : Icons.fiber_manual_record,
              onPressed: _toggleRecording,
            ),
            // The play button appears only once a recording exists.
            if (_recordingPath != null) ...<Widget>[
              const SizedBox(height: 12),
              AppButton(
                label: 'Play Audio',
                icon: Icons.play_arrow,
                onPressed: _play,
              ),
            ],
            if (_message != null) ...<Widget>[
              const SizedBox(height: 20),
              Center(child: Text(_message!)),
            ],
          ],
        ),
      ),
    );
  }
}
