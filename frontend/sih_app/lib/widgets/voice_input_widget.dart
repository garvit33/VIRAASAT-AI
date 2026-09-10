import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:record/record.dart';

class VoiceInputWidget extends StatefulWidget {
  final String language;
  final List<String> languages;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<File> onAudioRecorded;

  const VoiceInputWidget({
    super.key,
    required this.language,
    required this.languages,
    required this.onLanguageChanged,
    required this.onAudioRecorded,
  });

  @override
  State<VoiceInputWidget> createState() => _VoiceInputWidgetState();
}

class _VoiceInputWidgetState extends State<VoiceInputWidget> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();

  static const MethodChannel _storageChannel =
      MethodChannel('viraasat/app_storage');

  String? _recordingPath;

  bool _isRecording = false;
  bool _hasRecording = false;
  bool _isPlaying = false;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();

    _audioPlayer.onDurationChanged.listen((duration) {
      if (!mounted) return;

      setState(() {
        _duration = duration;
      });
    });

    _audioPlayer.onPositionChanged.listen((position) {
      if (!mounted) return;

      setState(() {
        _position = position;
      });
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (!mounted) return;

      setState(() {
        _isPlaying = false;
        _position = _duration;
      });
    });
  }

  @override
  void dispose() {
    _recorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<String> _getCacheDirectory() async {
    final path = await _storageChannel.invokeMethod<String>(
      'getCacheDirectory',
    );

    if (path == null || path.isEmpty) {
      throw Exception('Unable to get app cache directory.');
    }

    return path;
  }

  // ============================================================
  // RECORD
  // ============================================================

  Future<void> _startRecording() async {
    try {
      await _stopPlayback();

      final hasPermission = await _recorder.hasPermission();

      if (!hasPermission) {
        if (mounted) {
          _showMessage('Microphone permission is required.');
        }
        return;
      }

      final cacheDirectory = await _getCacheDirectory();

      // IMPORTANT:
      // Encoder is WAV, so the file extension must also be .wav.
      final path =
          '$cacheDirectory/voice_${DateTime.now().microsecondsSinceEpoch}.wav';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );

      if (!mounted) return;

      setState(() {
        _recordingPath = path;
        _hasRecording = false;
        _isRecording = true;
        _isPlaying = false;
        _duration = Duration.zero;
        _position = Duration.zero;
      });
    } catch (e) {
      debugPrint('START RECORDING ERROR: $e');

      if (!mounted) return;

      _showMessage('Could not start recording.');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final recording = await _recorder.isRecording();

      if (!recording) {
        if (!mounted) return;

        setState(() {
          _isRecording = false;
        });

        return;
      }

      final path = await _recorder.stop();

      if (path == null || path.isEmpty) {
        if (!mounted) return;

        setState(() {
          _isRecording = false;
        });

        _showMessage('No recording was created.');
        return;
      }

      final file = File(path);

      if (!await file.exists()) {
        if (!mounted) return;

        setState(() {
          _isRecording = false;
        });

        _showMessage('Recording file could not be found.');
        return;
      }

      final size = await file.length();

      debugPrint('===== VOICE RECORDING DEBUG =====');
      debugPrint('Path: $path');
      debugPrint('Exists: true');
      debugPrint('Size: $size bytes');
      debugPrint('=================================');

      if (size == 0) {
        await _deleteLocalRecording();

        if (!mounted) return;

        setState(() {
          _recordingPath = null;
          _hasRecording = false;
          _isRecording = false;
        });

        _showMessage('The recording is empty.');
        return;
      }

      await _prepareAudioFile(file);
    } catch (e) {
      debugPrint('VOICE RECORDING ERROR: $e');

      if (!mounted) return;

      setState(() {
        _isRecording = false;
        _isPlaying = false;
      });

      _showMessage('Could not stop recording.');
    }
  }

  // ============================================================
  // UPLOAD AUDIO
  // ============================================================

  Future<void> _pickAudioFile() async {
    try {
      await _stopPlayback();

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'wav',
          'mp3',
          'm4a',
          'aac',
          'ogg',
          'webm',
        ],
        withData: false,
      );

      if (result == null || result.files.single.path == null) {
        return;
      }

      final path = result.files.single.path!;
      final file = File(path);

      if (!await file.exists()) {
        _showMessage('Selected audio file could not be found.');
        return;
      }

      final size = await file.length();

      if (size == 0) {
        _showMessage('The selected audio file is empty.');
        return;
      }

      debugPrint('===== AUDIO FILE UPLOADED =====');
      debugPrint('Path: $path');
      debugPrint('Size: $size bytes');
      debugPrint('================================');

      await _prepareAudioFile(file);
    } catch (e) {
      debugPrint('AUDIO PICKER ERROR: $e');

      if (mounted) {
        _showMessage('Could not select the audio file.');
      }
    }
  }

  // ============================================================
  // COMMON AUDIO PREVIEW
  // ============================================================

  Future<void> _prepareAudioFile(File file) async {
    try {
      await _stopPlayback();

      setState(() {
        _recordingPath = file.path;
        _hasRecording = true;
        _isRecording = false;
        _isPlaying = false;
        _duration = Duration.zero;
        _position = Duration.zero;
      });

      await _audioPlayer.setSource(
        DeviceFileSource(file.path),
      );

      final duration = await _audioPlayer.getDuration();

      if (!mounted) return;

      setState(() {
        _duration = duration ?? Duration.zero;
        _position = Duration.zero;
      });
    } catch (e) {
      debugPrint('AUDIO PREVIEW ERROR: $e');

      if (!mounted) return;

      setState(() {
        _hasRecording = false;
        _isRecording = false;
      });

      _showMessage(
        'This audio file could not be played. Please choose another file.',
      );
    }
  }

  // ============================================================
  // PLAYBACK
  // ============================================================

  Future<void> _togglePlayback() async {
    try {
      if (_recordingPath == null) {
        return;
      }

      final file = File(_recordingPath!);

      if (!await file.exists()) {
        _showMessage('Audio file is no longer available.');
        return;
      }

      final size = await file.length();

      if (size == 0) {
        _showMessage('The audio file is empty.');
        return;
      }

      if (_isPlaying) {
        await _audioPlayer.pause();

        if (!mounted) return;

        setState(() {
          _isPlaying = false;
        });

        return;
      }

      if (_duration > Duration.zero && _position >= _duration) {
        await _audioPlayer.seek(Duration.zero);
      }

      await _audioPlayer.resume();

      if (!mounted) return;

      setState(() {
        _isPlaying = true;
      });
    } catch (e) {
      debugPrint('AUDIO PLAYBACK ERROR: $e');

      if (!mounted) return;

      setState(() {
        _isPlaying = false;
      });

      _showMessage('Could not play the audio.');
    }
  }

  Future<void> _stopPlayback() async {
    try {
      await _audioPlayer.stop();

      if (!mounted) return;

      setState(() {
        _isPlaying = false;
        _position = Duration.zero;
      });
    } catch (_) {
      // Playback cleanup failure is non-critical.
    }
  }

  // ============================================================
  // USE AUDIO
  // ============================================================

  Future<void> _useRecording() async {
    try {
      if (_recordingPath == null) {
        return;
      }

      await _stopPlayback();

      final file = File(_recordingPath!);

      if (!await file.exists()) {
        if (mounted) {
          _showMessage('Audio file is no longer available.');
        }
        return;
      }

      final size = await file.length();

      debugPrint('===== AUDIO SENT TO AI =====');
      debugPrint('Path: ${file.path}');
      debugPrint('Exists: true');
      debugPrint('Size: $size bytes');
      debugPrint('============================');

      if (size == 0) {
        if (mounted) {
          _showMessage('The audio file is empty.');
        }
        return;
      }

      // Pass the local file to the parent.
      widget.onAudioRecorded(file);

      if (!mounted) return;

      setState(() {
        _hasRecording = true;
        _isPlaying = false;
      });
    } catch (e) {
      debugPrint('USE AUDIO ERROR: $e');

      if (mounted) {
        _showMessage('Could not use this audio.');
      }
    }
  }

  // ============================================================
  // CANCEL / REMOVE
  // ============================================================

  Future<void> _cancelRecording() async {
    try {
      if (_isRecording) {
        await _recorder.stop();
      }

      await _stopPlayback();

      // Don't delete files selected from outside the app.
      // Only delete recordings created in our cache directory.
      if (_recordingPath != null &&
          _recordingPath!.contains('voice_')) {
        await _deleteLocalRecording();
      }

      if (!mounted) return;

      setState(() {
        _recordingPath = null;
        _hasRecording = false;
        _isRecording = false;
        _isPlaying = false;
        _duration = Duration.zero;
        _position = Duration.zero;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _recordingPath = null;
        _hasRecording = false;
        _isRecording = false;
        _isPlaying = false;
        _duration = Duration.zero;
        _position = Duration.zero;
      });
    }
  }

  Future<void> _recordAgain() async {
    await _stopPlayback();

    if (_recordingPath != null &&
        _recordingPath!.contains('voice_')) {
      await _deleteLocalRecording();
    }

    if (!mounted) return;

    setState(() {
      _recordingPath = null;
      _hasRecording = false;
      _isRecording = false;
      _isPlaying = false;
      _duration = Duration.zero;
      _position = Duration.zero;
    });

    await _startRecording();
  }

  Future<void> _deleteLocalRecording() async {
    if (_recordingPath == null) {
      return;
    }

    try {
      final file = File(_recordingPath!);

      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Temporary file cleanup failure is non-critical.
    }
  }

  // ============================================================
  // UI HELPERS
  // ============================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  String _formatDuration(Duration duration) {
    final minutes =
        duration.inMinutes.remainder(60).toString().padLeft(2, '0');

    final seconds =
        duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final isRecording = _isRecording;
    final hasRecording = _hasRecording;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          initialValue: widget.language,
          decoration: InputDecoration(
            labelText: 'Language',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
          ),
          items: widget.languages
              .map(
                (language) => DropdownMenuItem<String>(
                  value: language,
                  child: Text(language),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              widget.onLanguageChanged(value);
            }
          },
        ),

        const SizedBox(height: 16),

        // ============================================================
        // IDLE
        // ============================================================

        if (!isRecording && !hasRecording)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.mic_none_rounded,
                  size: 42,
                ),

                const SizedBox(height: 10),

                const Text(
                  'Add a voice description',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Record your voice or upload an existing audio file.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _startRecording,
                    icon: const Icon(Icons.mic),
                    label: const Text('Start Recording'),
                  ),
                ),

                const SizedBox(height: 8),

                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _pickAudioFile,
                    icon: const Icon(Icons.upload_file_rounded),
                    label: const Text('Upload Audio'),
                  ),
                ),
              ],
            ),
          ),

        // ============================================================
        // RECORDING
        // ============================================================

        if (isRecording)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.fiber_manual_record,
                  size: 28,
                ),

                const SizedBox(height: 8),

                const Text(
                  'Recording...',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Speak naturally in your own language.',
                ),

                const SizedBox(height: 18),

                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _stopRecording,
                    icon: const Icon(Icons.stop),
                    label: const Text('Stop Recording'),
                  ),
                ),

                const SizedBox(height: 8),

                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _cancelRecording,
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ),

        // ============================================================
        // AUDIO PREVIEW
        // ============================================================

        if (!isRecording && hasRecording)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 30,
                    ),

                    const SizedBox(width: 10),

                    const Expanded(
                      child: Text(
                        'Voice recording ready',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // AUDIO PLAYER
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _togglePlayback,
                        iconSize: 32,
                        tooltip: _isPlaying ? 'Pause' : 'Play',
                        icon: Icon(
                          _isPlaying
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_filled_rounded,
                        ),
                      ),

                      Expanded(
                        child: Slider(
                          value: _duration.inMilliseconds > 0
                              ? _position.inMilliseconds
                                  .clamp(
                                    0,
                                    _duration.inMilliseconds,
                                  )
                                  .toDouble()
                              : 0,
                          max: _duration.inMilliseconds > 0
                              ? _duration.inMilliseconds.toDouble()
                              : 1,
                          onChanged: _duration.inMilliseconds > 0
                              ? (value) async {
                                  final position = Duration(
                                    milliseconds: value.round(),
                                  );

                                  await _audioPlayer.seek(position);

                                  if (!mounted) return;

                                  setState(() {
                                    _position = position;
                                  });
                                }
                              : null,
                        ),
                      ),

                      SizedBox(
                        width: 48,
                        child: Text(
                          _formatDuration(
                            _isPlaying ? _position : _duration,
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 22,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'This voice recording will be used by AI '
                          'to understand your product and generate '
                          'its catalog details.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _recordAgain,
                    icon: const Icon(Icons.mic_rounded),
                    label: const Text('Record Again'),
                  ),
                ),

                const SizedBox(height: 8),

                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _pickAudioFile,
                    icon: const Icon(Icons.upload_file_rounded),
                    label: const Text('Choose Different Audio'),
                  ),
                ),

                const SizedBox(height: 8),

                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _cancelRecording,
                    child: const Text('Remove Recording'),
                  ),
                ),

                const SizedBox(height: 8),

                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _useRecording,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Use This Recording'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}