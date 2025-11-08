import 'dart:async';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:math' as math;

class AudioRecorderWidget extends StatefulWidget {
  final Function(bool) onRecordingStateChanged;
  final Function(String) onAudioSaved;

  const AudioRecorderWidget({
    super.key,
    required this.onRecordingStateChanged,
    required this.onAudioSaved,
  });

  @override
  State<AudioRecorderWidget> createState() => _AudioRecorderWidgetState();
}

class _AudioRecorderWidgetState extends State<AudioRecorderWidget>
    with SingleTickerProviderStateMixin {
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  Timer? _waveformTimer;
  List<double> _waveformData = [];
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _waveformTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final status = await Permission.microphone.request();

    if (status != PermissionStatus.granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone permission denied')),
        );
      }
      return;
    }

    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath =
          '${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: filePath,
      );

      setState(() {
        _isRecording = true;
      });

      widget.onRecordingStateChanged(true);
      _animationController.forward();

      // Simulate waveform animation
      _waveformTimer = Timer.periodic(
        const Duration(milliseconds: 100),
        (timer) {
          if (!mounted) {
            timer.cancel();
            return;
          }

          setState(() {
            if (_waveformData.length >= 50) {
              _waveformData.removeAt(0);
            }
            _waveformData.add(math.Random().nextDouble());
          });
        },
      );
    } catch (e) {
      print('Error starting recording: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start recording: $e')),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();

      _waveformTimer?.cancel();
      _animationController.reverse();

      setState(() {
        _isRecording = false;
        _waveformData.clear();
      });

      widget.onRecordingStateChanged(false);

      if (path != null) {
        widget.onAudioSaved(path);
      }
    } catch (e) {
      print('Error stopping recording: $e');
    }
  }

  Future<void> _cancelRecording() async {
    try {
      await _audioRecorder.stop();

      _waveformTimer?.cancel();
      _animationController.reverse();

      setState(() {
        _isRecording = false;
        _waveformData.clear();
      });

      widget.onRecordingStateChanged(false);
    } catch (e) {
      print('Error canceling recording: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isRecording) {
      return InkWell(
        onTap: _startRecording,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF101010)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.mic, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Record Audio',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Recording UI with waveform
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF9196FF)),
      ),
      child: Column(
        children: [
          // Waveform visualization
          SizedBox(
            height: 80,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: _waveformData.isEmpty
                  ? [
                      const CircularProgressIndicator(
                        color: Color(0xFF9196FF),
                        strokeWidth: 2,
                      ),
                    ]
                  : List.generate(
                      _waveformData.length,
                      (index) {
                        final height = _waveformData[index] * 60 + 10;
                        return Container(
                          width: 3,
                          height: height,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: const Color(0xFF9196FF),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(height: 20),

          // Control buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Cancel button
              TextButton.icon(
                onPressed: _cancelRecording,
                icon: const Icon(Icons.close, color: Colors.white54),
                label: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white54),
                ),
              ),

              // Stop/Save button
              ElevatedButton.icon(
                onPressed: _stopRecording,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9196FF),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.stop, color: Colors.white),
                label: const Text(
                  'Save',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
