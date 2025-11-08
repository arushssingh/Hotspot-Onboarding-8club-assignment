import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class VideoRecorderWidget extends StatefulWidget {
  final Function(bool) onRecordingStateChanged;
  final Function(String) onVideoSaved;

  const VideoRecorderWidget({
    super.key,
    required this.onRecordingStateChanged,
    required this.onVideoSaved,
  });

  @override
  State<VideoRecorderWidget> createState() => _VideoRecorderWidgetState();
}

class _VideoRecorderWidgetState extends State<VideoRecorderWidget> {
  CameraController? _cameraController;
  bool _isRecording = false;
  bool _isInitializing = false;

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: true,
    );

    try {
      await _cameraController!.initialize();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  Future<void> _startRecording() async {
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (cameraStatus != PermissionStatus.granted ||
        micStatus != PermissionStatus.granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera/Microphone permission denied')),
        );
      }
      return;
    }

    setState(() {
      _isInitializing = true;
    });

    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      await _initializeCamera();
    }

    setState(() {
      _isInitializing = false;
    });

    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      await _cameraController!.startVideoRecording();

      setState(() {
        _isRecording = true;
      });

      widget.onRecordingStateChanged(true);
    } catch (e) {
      print('Error starting video recording: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start recording: $e')),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    if (_cameraController == null ||
        !_cameraController!.value.isRecordingVideo) {
      return;
    }

    try {
      final file = await _cameraController!.stopVideoRecording();

      setState(() {
        _isRecording = false;
      });

      widget.onRecordingStateChanged(false);
      widget.onVideoSaved(file.path);

      // Dispose camera after recording
      await _cameraController?.dispose();
      _cameraController = null;
    } catch (e) {
      print('Error stopping video recording: $e');
    }
  }

  Future<void> _cancelRecording() async {
    if (_cameraController == null) return;

    try {
      if (_cameraController!.value.isRecordingVideo) {
        await _cameraController!.stopVideoRecording();
      }

      setState(() {
        _isRecording = false;
      });

      widget.onRecordingStateChanged(false);

      // Dispose camera
      await _cameraController?.dispose();
      _cameraController = null;
    } catch (e) {
      print('Error canceling video recording: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isRecording && _cameraController == null) {
      return InkWell(
        onTap: _isInitializing ? null : _startRecording,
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
              if (_isInitializing)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              else
                const Icon(Icons.videocam, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                _isInitializing ? 'Initializing...' : 'Record Video',
                style: const TextStyle(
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

    // Recording UI with camera preview
    if (_cameraController != null && _cameraController!.value.isInitialized) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF9196FF)),
        ),
        child: Column(
          children: [
            // Camera preview
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: AspectRatio(
                aspectRatio: _cameraController!.value.aspectRatio,
                child: CameraPreview(_cameraController!),
              ),
            ),

            // Control buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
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
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
