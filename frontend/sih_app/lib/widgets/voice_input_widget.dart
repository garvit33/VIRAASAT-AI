import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:record/record.dart';

class VoiceInputWidget extends StatefulWidget {
  final String language;
  final List<String> languages;
  final String inputText;

  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<String> onTextChanged;
  final ValueChanged<File> onAudioRecorded;

  const VoiceInputWidget({
    super.key,
    required this.language,
    required this.languages,
    required this.inputText,
    required this.onLanguageChanged,
    required this.onTextChanged,
    required this.onAudioRecorded,
  });

  @override
  State<VoiceInputWidget> createState() =>
      _VoiceInputWidgetState();
}

class _VoiceInputWidgetState
    extends State<VoiceInputWidget> {
  final AudioRecorder _recorder = AudioRecorder();

  final TextEditingController _textController =
      TextEditingController();

  static const MethodChannel _storageChannel =
      MethodChannel('viraasat/app_storage');

  String? _recordingPath;

  bool _isRecording = false;
  bool _hasRecording = false;

  @override
  void initState() {
    super.initState();

    _textController.text = widget.inputText;
  }

  @override
  void didUpdateWidget(
    covariant VoiceInputWidget oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (widget.inputText != _textController.text) {
      _textController.text = widget.inputText;

      _textController.selection =
          TextSelection.fromPosition(
        TextPosition(
          offset: _textController.text.length,
        ),
      );
    }
  }

  Future<String> _getCacheDirectory() async {
    final path =
        await _storageChannel.invokeMethod<String>(
      'getCacheDirectory',
    );

    if (path == null || path.isEmpty) {
      throw Exception(
        'Unable to get app cache directory.',
      );
    }

    return path;
  }

  Future<void> _startRecording() async {
    try {
      final hasPermission =
          await _recorder.hasPermission();

      if (!hasPermission) {
        return;
      }

      final cacheDirectory =
          await _getCacheDirectory();

      final path =
          '$cacheDirectory/voice_'
          '${DateTime.now().microsecondsSinceEpoch}.m4a';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: path,
      );

      if (!mounted) return;

      setState(() {
        _recordingPath = path;
        _hasRecording = false;
        _isRecording = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isRecording = false;
      });
    }
  }

  Future<void> _stopRecording() async {
    try {
      final recording =
          await _recorder.isRecording();

      if (!recording) {
        if (!mounted) return;

        setState(() {
          _isRecording = false;
        });

        return;
      }

      final path =
          await _recorder.stop();

      if (path == null || path.isEmpty) {
        if (!mounted) return;

        setState(() {
          _isRecording = false;
        });

        return;
      }

      final file = File(path);

      if (!await file.exists()) {
        if (!mounted) return;

        setState(() {
          _isRecording = false;
        });

        return;
      }

      if (!mounted) return;

      setState(() {
        _recordingPath = path;
        _hasRecording = true;
        _isRecording = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isRecording = false;
      });
    }
  }

  Future<void> _cancelRecording() async {
    try {
      if (_isRecording) {
        await _recorder.stop();
      }

      await _deleteLocalRecording();

      if (!mounted) return;

      setState(() {
        _recordingPath = null;
        _hasRecording = false;
        _isRecording = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _recordingPath = null;
        _hasRecording = false;
        _isRecording = false;
      });
    }
  }

  Future<void> _recordAgain() async {
    await _deleteLocalRecording();

    if (!mounted) return;

    setState(() {
      _recordingPath = null;
      _hasRecording = false;
      _isRecording = false;
    });

    await _startRecording();
  }

  Future<void> _useRecording() async {
    try {
      if (_recordingPath == null) {
        return;
      }

      final file =
          File(_recordingPath!);

      if (!await file.exists()) {
        return;
      }

      widget.onAudioRecorded(file);

      if (!mounted) return;

      setState(() {
        _recordingPath = null;
        _hasRecording = false;
      });
    } catch (e) {
      // Parent handles upload errors.
    }
  }

  Future<void> _deleteLocalRecording() async {
    if (_recordingPath == null) {
      return;
    }

    try {
      final file =
          File(_recordingPath!);

      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Temporary file cleanup failure is non-critical.
    }
  }

  @override
  void dispose() {
    _recorder.dispose();
    _textController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isRecording = _isRecording;
    final bool hasRecording = _hasRecording;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.stretch,
      children: [
        // ----------------------------------------------------
        // LANGUAGE
        // ----------------------------------------------------

        DropdownButtonFormField<String>(
          initialValue: widget.language,

          decoration: InputDecoration(
            labelText: 'Language',

            border: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(18),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(18),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(18),
            ),

            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
          ),

          items: widget.languages
              .map(
                (language) =>
                    DropdownMenuItem<String>(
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

        // ----------------------------------------------------
        // ARTISAN STORY
        // ----------------------------------------------------

        TextField(
          controller: _textController,

          maxLines: 5,

          onChanged:
              widget.onTextChanged,

          decoration: InputDecoration(
            labelText: 'Artisan Story',

            hintText:
                'Tell us about your craft, story, technique...',

            alignLabelWithHint: true,

            contentPadding:
                const EdgeInsets.fromLTRB(
              20,
              20,
              16,
              20,
            ),

            border: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(24),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(24),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(24),
            ),

            suffixIcon: IconButton(
              iconSize: 36,

              tooltip: 'Record voice',

              icon: Icon(
                isRecording
                    ? Icons.mic
                    : Icons.mic_none,
              ),

              onPressed:
                  (!isRecording && !hasRecording)
                      ? _startRecording
                      : null,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // ----------------------------------------------------
        // IDLE MESSAGE
        // ----------------------------------------------------

        if (!isRecording && !hasRecording)
          const Padding(
            padding:
                EdgeInsets.only(left: 4),

            child: Text(
              'Speak or type naturally in your own language.',
            ),
          ),

        // ----------------------------------------------------
        // RECORDING
        // ----------------------------------------------------

        if (isRecording)
          LayoutBuilder(
            builder: (context, constraints) {
              final width =
                  constraints.maxWidth.isFinite
                      ? constraints.maxWidth
                      : MediaQuery.sizeOf(context)
                              .width -
                          40;

              return SizedBox(
                width: width,

                child: Container(
                  padding:
                      const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(20),

                    border: Border.all(),
                  ),

                  child: Column(
                    mainAxisSize:
                        MainAxisSize.min,

                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,

                    children: [
                      const Row(
                        mainAxisSize:
                            MainAxisSize.min,

                        children: [
                          Icon(
                            Icons.fiber_manual_record,
                          ),

                          SizedBox(width: 10),

                          Text(
                            'Recording...',
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Speak naturally',
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        height: 48,

                        child: ElevatedButton(
                          onPressed:
                              _stopRecording,

                          child:
                              const Text('Stop'),
                        ),
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        height: 48,

                        child:
                            OutlinedButton(
                          onPressed:
                              _cancelRecording,

                          child:
                              const Text(
                            'Cancel',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

        // ----------------------------------------------------
        // RECORDING READY
        // ----------------------------------------------------

        if (!isRecording && hasRecording)
          LayoutBuilder(
            builder: (context, constraints) {
              final width =
                  constraints.maxWidth.isFinite
                      ? constraints.maxWidth
                      : MediaQuery.sizeOf(context)
                              .width -
                          40;

              return SizedBox(
                width: width,

                child: Container(
                  padding:
                      const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(20),

                    border: Border.all(),
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,

                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                          ),

                          SizedBox(width: 8),

                          Text(
                            'Voice recording ready',
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      SizedBox(
                        height: 48,

                        child:
                            OutlinedButton(
                          onPressed:
                              _recordAgain,

                          child:
                              const Text(
                            'Record Again',
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        height: 48,

                        child:
                            OutlinedButton(
                          onPressed:
                              _cancelRecording,

                          child:
                              const Text(
                            'Cancel',
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        height: 48,

                        child:
                            ElevatedButton(
                          onPressed:
                              _useRecording,

                          child:
                              const Text(
                            'Use Recording',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}