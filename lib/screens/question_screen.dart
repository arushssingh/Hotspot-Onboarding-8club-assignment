import 'dart:math' as math;
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:camera/camera.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/progress_indicator_widget.dart';

class QuestionScreen extends ConsumerStatefulWidget {
  const QuestionScreen({super.key});

  @override
  ConsumerState<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends ConsumerState<QuestionScreen>
    with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final int maxCharacters = 600;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  bool _isPlaying = false;
  String? _audioPath;
  Timer? _recordingTimer;
  Timer? _waveformTimer;
  int _recordingSeconds = 0;
  int _playbackSeconds = 0;
  List<double> _waveformData = [];

  // Video recording
  CameraController? _cameraController;
  bool _isRecordingVideo = false;
  bool _isPlayingVideo = false;
  String? _videoPath;
  VideoPlayerController? _videoPlayerController;
  int _videoRecordingSeconds = 0;
  int _videoPlaybackSeconds = 0;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _textController.dispose();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _recordingTimer?.cancel();
    _waveformTimer?.cancel();
    _cameraController?.dispose();
    _videoPlayerController?.dispose();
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
        _audioPath = filePath;
        _recordingSeconds = 0;
        _waveformData = [];
      });

      _slideController.forward();

      // Timer for recording duration
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          setState(() {
            _recordingSeconds++;
          });
        }
      });

      // Timer for waveform animation with actual amplitude
      _waveformTimer =
          Timer.periodic(const Duration(milliseconds: 50), (timer) async {
        if (!mounted) {
          timer.cancel();
          return;
        }

        // Get actual amplitude from microphone
        final amplitude = await _audioRecorder.getAmplitude();
        final current = amplitude.current;

        // Normalize amplitude to 0.0 - 1.0 range
        // Amplitude typically ranges from -160 dB (silence) to 0 dB (max)
        // We'll map -50 to 0 dB to our 0.0-1.0 range for better visualization
        double normalizedAmplitude = 0.0;
        if (current > -50) {
          normalizedAmplitude = ((current + 50) / 50).clamp(0.0, 1.0);
        } else {
          normalizedAmplitude = 0.1; // Minimum visible bar
        }

        setState(() {
          // Keep adding new bars, don't remove old ones until we hit max
          if (_waveformData.length >= 50) {
            _waveformData.removeAt(0);
          }
          _waveformData.add(normalizedAmplitude);
        });
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting recording: $e')),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      await _audioRecorder.stop();
      _recordingTimer?.cancel();
      _waveformTimer?.cancel();

      setState(() {
        _isRecording = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error stopping recording: $e')),
        );
      }
    }
  }

  Future<void> _deleteRecording() async {
    await _audioPlayer.stop();
    _waveformTimer?.cancel();
    setState(() {
      _audioPath = null;
      _recordingSeconds = 0;
      _playbackSeconds = 0;
      _waveformData = [];
      _isPlaying = false;
    });
    _slideController.reverse();
  }

  Future<void> _togglePlayback() async {
    if (_audioPath == null) return;

    if (_isPlaying) {
      await _audioPlayer.pause();
      _waveformTimer?.cancel();
    } else {
      // Reset playback position when starting from beginning
      if (_playbackSeconds >= _recordingSeconds) {
        setState(() {
          _playbackSeconds = 0;
        });
      }

      await _audioPlayer.play(DeviceFileSource(_audioPath!));

      // Track playback progress
      _waveformTimer =
          Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (!mounted || !_isPlaying) {
          timer.cancel();
          return;
        }

        setState(() {
          _playbackSeconds += 100;
          // Stop when playback is complete
          if (_playbackSeconds >= _recordingSeconds * 1000) {
            _playbackSeconds = _recordingSeconds * 1000;
            timer.cancel();
          }
        });
      });
    }
  }

  // Video recording methods
  Future<void> _startVideoRecording() async {
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (cameraStatus != PermissionStatus.granted ||
        micStatus != PermissionStatus.granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Camera and microphone permissions required')),
        );
      }
      return;
    }

    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No camera found')),
          );
        }
        return;
      }

      // Use back camera (not mirrored)
      final camera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: true,
      );

      await _cameraController!.initialize();

      final directory = await getApplicationDocumentsDirectory();
      final filePath =
          '${directory.path}/video_${DateTime.now().millisecondsSinceEpoch}.mp4';

      await _cameraController!.startVideoRecording();

      setState(() {
        _isRecordingVideo = true;
        _videoPath = filePath;
        _videoRecordingSeconds = 0;
      });

      _slideController.forward();

      // Timer for video recording duration
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          setState(() {
            _videoRecordingSeconds++;
          });
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _stopVideoRecording() async {
    try {
      if (_cameraController == null ||
          !_cameraController!.value.isRecordingVideo) {
        return;
      }

      final file = await _cameraController!.stopVideoRecording();

      _recordingTimer?.cancel();

      setState(() {
        _videoPath = file.path;
        _isRecordingVideo = false;
      });

      // Initialize video player
      _videoPlayerController = VideoPlayerController.file(File(_videoPath!));
      await _videoPlayerController!.initialize();

      _videoPlayerController!.addListener(() {
        if (mounted) {
          setState(() {
            _isPlayingVideo = _videoPlayerController!.value.isPlaying;
            if (_isPlayingVideo) {
              final position =
                  _videoPlayerController!.value.position.inMilliseconds;
              _videoPlaybackSeconds = position;
            }

            // Check if video playback is complete
            if (!_isPlayingVideo &&
                _videoPlayerController!.value.position >=
                    _videoPlayerController!.value.duration) {
              _videoPlaybackSeconds =
                  _videoPlayerController!.value.duration.inMilliseconds;
            }
          });
        }
      });

      // Dispose camera controller after recording
      await _cameraController?.dispose();
      _cameraController = null;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error stopping video: $e')),
        );
      }
    }
  }

  Future<void> _deleteVideo() async {
    await _videoPlayerController?.dispose();
    _videoPlayerController = null;

    setState(() {
      _videoPath = null;
      _videoRecordingSeconds = 0;
      _videoPlaybackSeconds = 0;
      _isPlayingVideo = false;
    });
    _slideController.reverse();
  }

  Future<void> _toggleVideoPlayback() async {
    if (_videoPlayerController == null) return;

    if (_isPlayingVideo) {
      await _videoPlayerController!.pause();
    } else {
      // Reset to beginning if at end
      if (_videoPlayerController!.value.position >=
          _videoPlayerController!.value.duration) {
        await _videoPlayerController!.seekTo(Duration.zero);
      }
      await _videoPlayerController!.play();
    }
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final answerState = ref.watch(questionAnswerProvider);
    final hasAudio = answerState.audioPath != null;
    final hasVideo = answerState.videoPath != null;

    // Calculate Next button width based on visible record buttons
    final showRecordButtons = !hasAudio || !hasVideo;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Diagonal lines background pattern
          Positioned.fill(
            child: CustomPaint(
              painter: DiagonalLinesPainter(),
            ),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(context),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),

                        // Question number
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            '02',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.16),
                              fontWeight: FontWeight.w400,
                              height: 1.33,
                            ),
                          ),
                        ),

                        // Question title
                        const SizedBox(height: 4),
                        const Text(
                          'Why do you want to host with us?',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.33,
                            letterSpacing: -0.48,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Subtitle
                        Text(
                          'Tell us about your intent and what motivates you to create experiences.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.6),
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(height: 48),

                        // Text answer field
                        _buildTextAnswerField(answerState),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),

                // Bottom buttons
                _buildBottomButtons(
                  context,
                  answerState,
                  showRecordButtons: showRecordButtons,
                ),
              ],
            ),
          ),

          // Slide-up recording UI for audio
          if (_isRecording || _audioPath != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SlideTransition(
                position: _slideAnimation,
                child: _buildRecordingUI(),
              ),
            ),

          // Video recording UI - full screen only when recording/playing
          if (_isRecordingVideo || _isPlayingVideo)
            Positioned.fill(
              child: _buildVideoFullScreenUI(),
            ),

          // Video thumbnail - slide up from bottom after recording
          if (!_isRecordingVideo && !_isPlayingVideo && _videoPath != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SlideTransition(
                position: _slideAnimation,
                child: _buildVideoThumbnailUI(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Flexible(
            child: ProgressIndicatorWidget(currentStep: 2, totalSteps: 6),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTextAnswerField(QuestionAnswerState answerState) {
    final focusNode = FocusNode();

    return GestureDetector(
      onTap: () {
        focusNode.requestFocus();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        constraints: const BoxConstraints(
          minHeight: 280,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(8),
          border: _textController.text.isNotEmpty
              ? Border.all(color: const Color(0xFF9196FF))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _textController,
              focusNode: focusNode,
              maxLength: maxCharacters,
              maxLines: null,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText: '/ Start typing here',
                hintStyle: TextStyle(
                  fontSize: 20,
                  color: Colors.white.withOpacity(0.16),
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                  letterSpacing: -0.2,
                ),
                border: InputBorder.none,
                counterText: '',
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (text) {
                ref
                    .read(questionAnswerProvider.notifier)
                    .updateTextAnswer(text);
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButtons(
    BuildContext context,
    QuestionAnswerState answerState, {
    required bool showRecordButtons,
  }) {
    final hasAnyAnswer = answerState.textAnswer.trim().isNotEmpty;

    // Control animation based on enabled state
    if (hasAnyAnswer) {
      _fadeController.forward();
    } else {
      _fadeController.reverse();
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      decoration: const BoxDecoration(
        color: Color(0xFF000000),
      ),
      child: Column(
        children: [
          // Audio and Video buttons row
          Row(
            children: [
              // Microphone button
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0D0D),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon:
                      const Icon(Icons.mic_none, color: Colors.white, size: 24),
                  onPressed: () {
                    if (_audioPath == null && !_isRecording) {
                      _startRecording();
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Video button
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0D0D),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.videocam_outlined,
                      color: Colors.white, size: 24),
                  onPressed: () {
                    if (_videoPath == null && !_isRecordingVideo) {
                      _startVideoRecording();
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Next button
              Expanded(
                child: InkWell(
                  onTap: hasAnyAnswer
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Answer submitted successfully!'),
                              backgroundColor: Color(0xFF9196FF),
                            ),
                          );
                        }
                      : null,
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 56,
                        padding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 24),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: hasAnyAnswer
                                ? Colors.transparent
                                : Colors.white.withOpacity(0.1),
                            width: 1,
                          ),
                        ),
                        foregroundDecoration: hasAnyAnswer
                            ? BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Colors.grey.withOpacity(
                                        0.3 * _fadeAnimation.value),
                                    Colors.grey.withOpacity(
                                        0.15 * _fadeAnimation.value),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              )
                            : null,
                        child: child,
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Next',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: hasAnyAnswer
                                ? Colors.white
                                : Colors.white.withOpacity(0.3),
                            height: 1.25,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward,
                          color: hasAnyAnswer
                              ? Colors.white
                              : Colors.white.withOpacity(0.3),
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingUI() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      decoration: const BoxDecoration(
        color: Color(0xFF000000),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Recording/Recorded container
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                // Title and delete button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isRecording ? 'Recording Audio...' : 'Audio Recorded',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.6),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (!_isRecording)
                      Row(
                        children: [
                          Text(
                            _isPlaying
                                ? _formatDuration(_playbackSeconds ~/ 1000)
                                : _formatDuration(_recordingSeconds),
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.6),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: _deleteRecording,
                            child: Icon(
                              Icons.delete_outline,
                              color: const Color(0xFF9196FF),
                              size: 20,
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        _formatDuration(_recordingSeconds),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.6),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                // Playback button and waveform
                Row(
                  children: [
                    // Play/Pause or Recording button
                    GestureDetector(
                      onTap: _isRecording ? _stopRecording : _togglePlayback,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _isRecording
                              ? const Color(0xFF8B8FFF)
                              : const Color(0xFF8B8FFF),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isRecording
                              ? Icons.mic
                              : (_isPlaying ? Icons.pause : Icons.play_arrow),
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Waveform
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: CustomPaint(
                          painter: WaveformPainter(
                            waveformData: _waveformData,
                            isRecording: _isRecording,
                            isPlaying: _isPlaying,
                            playbackProgress: _isPlaying || _playbackSeconds > 0
                                ? _playbackSeconds / (_recordingSeconds * 1000)
                                : 0.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!_isRecording) ...[
            const SizedBox(height: 16),
            // Next button
            InkWell(
              onTap: () {
                print('Audio path: $_audioPath');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Audio submitted successfully!'),
                    backgroundColor: Color(0xFF9196FF),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color.fromRGBO(128, 128, 128, 0.3),
                      Color.fromRGBO(128, 128, 128, 0.15),
                    ],
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Next',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                        height: 1.25,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVideoFullScreenUI() {
    return Container(
      color: const Color(0xFF000000),
      child: Stack(
        children: [
          // Full screen video preview/playback
          Positioned.fill(
            child: _isRecordingVideo && _cameraController != null
                ? CameraPreview(_cameraController!)
                : (_videoPlayerController != null &&
                        _videoPlayerController!.value.isInitialized)
                    ? VideoPlayer(_videoPlayerController!)
                    : const SizedBox(),
          ),

          // Top bar with timer
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isRecordingVideo
                          ? 'Recording Video...'
                          : 'Playing Video',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      _isPlayingVideo
                          ? _formatDuration(_videoPlaybackSeconds ~/ 1000)
                          : _formatDuration(_videoRecordingSeconds),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Close button when playing
                    if (_isPlayingVideo)
                      GestureDetector(
                        onTap: () async {
                          await _videoPlayerController?.pause();
                          setState(() {
                            _isPlayingVideo = false;
                          });
                        },
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    const Spacer(),
                    // Stop/Pause button
                    GestureDetector(
                      onTap: () {
                        if (_isRecordingVideo) {
                          _stopVideoRecording();
                        } else {
                          _toggleVideoPlayback();
                        }
                      },
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: Color(0xFF8B8FFF),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isRecordingVideo
                              ? Icons.stop
                              : (_isPlayingVideo
                                  ? Icons.pause
                                  : Icons.play_arrow),
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (_isPlayingVideo) const SizedBox(width: 56),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoThumbnailUI() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      decoration: const BoxDecoration(
        color: Color(0xFF000000),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Video thumbnail container
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                // Video thumbnail
                GestureDetector(
                  onTap: () {
                    // Play video in full screen
                    _toggleVideoPlayback();
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      width: 64,
                      height: 64,
                      color: Colors.black,
                      child: Stack(
                        children: [
                          if (_videoPlayerController != null &&
                              _videoPlayerController!.value.isInitialized)
                            SizedBox.expand(
                              child: FittedBox(
                                fit: BoxFit.cover,
                                child: SizedBox(
                                  width:
                                      _videoPlayerController!.value.size.width,
                                  height:
                                      _videoPlayerController!.value.size.height,
                                  child: VideoPlayer(_videoPlayerController!),
                                ),
                              ),
                            ),
                          // Play overlay
                          Center(
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.play_arrow,
                                color: Colors.black,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Video info
                Expanded(
                  child: Text(
                    'Video Recorded • ${_formatDuration(_videoRecordingSeconds)}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                // Delete button
                GestureDetector(
                  onTap: _deleteVideo,
                  child: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFF9196FF),
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Next button
          InkWell(
            onTap: () {
              print('Video path: $_videoPath');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Video submitted successfully!'),
                  backgroundColor: Color(0xFF9196FF),
                ),
              );
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color.fromRGBO(128, 128, 128, 0.3),
                    Color.fromRGBO(128, 128, 128, 0.15),
                  ],
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Next',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                      height: 1.25,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Waveform painter
class WaveformPainter extends CustomPainter {
  final List<double> waveformData;
  final bool isRecording;
  final bool isPlaying;
  final double playbackProgress;

  WaveformPainter({
    required this.waveformData,
    required this.isRecording,
    this.isPlaying = false,
    this.playbackProgress = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (waveformData.isEmpty) return;

    final whitePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final purplePaint = Paint()
      ..color = const Color(0xFF8B8FFF)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final maxBars = 40;
    final barWidth = 3.0;
    final spacing = 6.0;
    final totalBarWidth = barWidth + spacing;

    final centerY = size.height / 2;

    // Calculate how many bars we can show based on available width
    final visibleBars = (size.width / totalBarWidth).floor().clamp(1, maxBars);

    // Get the most recent data points to display
    final startIndex =
        (waveformData.length - visibleBars).clamp(0, waveformData.length);
    final visibleData = waveformData.sublist(startIndex);

    // Calculate playback position in bars
    final playbackBarIndex = (visibleData.length * playbackProgress).floor();

    // Draw bars from left to right
    for (int i = 0; i < visibleData.length; i++) {
      final x = i * totalBarWidth;
      final amplitude = visibleData[i];

      // Make the bar height responsive to amplitude
      final barHeight =
          (amplitude * size.height * 0.7).clamp(4.0, size.height * 0.9);

      // Use purple for played portion during playback, white for rest
      final paint =
          (!isRecording && i <= playbackBarIndex) ? purplePaint : whitePaint;

      canvas.drawLine(
        Offset(x, centerY - barHeight / 2),
        Offset(x, centerY + barHeight / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(WaveformPainter oldDelegate) => true;
}

// Custom painter for diagonal lines background
class DiagonalLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 40.0; // Space between diagonal lines
    const waveAmplitude = 3.0; // Wave height
    const waveFrequency = 0.02; // Wave frequency

    // Draw diagonal wavy lines from top-left to bottom-right with fade effect
    for (double i = -size.height; i < size.width; i += spacing) {
      final path = Path();

      // Start point
      path.moveTo(i, 0);

      // Draw wavy line along diagonal
      for (double y = 0; y <= size.height; y += 5) {
        final x = i + y;
        final wave = waveAmplitude * math.sin(y * waveFrequency);
        path.lineTo(x + wave, y);
      }

      // Create gradient from top to bottom (fade out as it goes down)
      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withOpacity(0.06), // More visible at top
          Colors.white.withOpacity(0.04), // Slightly visible in middle
          Colors.white.withOpacity(0.01), // Very faint at bottom
        ],
        stops: const [0.0, 0.5, 1.0],
      );

      final paint = Paint()
        ..shader =
            gradient.createShader(Rect.fromLTWH(i, 0, size.height, size.height))
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
