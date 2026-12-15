import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Botón reutilizable de dictado por voz a texto (nativo Android, costo $0).
class VoiceMicButton extends StatefulWidget {
  final TextEditingController controller;
  final String tooltip;

  const VoiceMicButton({
    super.key,
    required this.controller,
    this.tooltip = 'Dictar por voz',
  });

  @override
  State<VoiceMicButton> createState() => _VoiceMicButtonState();
}

class _VoiceMicButtonState extends State<VoiceMicButton> {
  final SpeechToText _speech = SpeechToText();
  bool _listening = false;
  String _baseText = '';

  @override
  void dispose() {
    if (_listening) {
      _speech.stop();
    }
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }

    final available = await _speech.initialize(
      onStatus: (status) {
        if ((status == 'done' || status == 'notListening') && mounted) {
          setState(() => _listening = false);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _listening = false);
      },
    );

    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reconocimiento de voz no disponible en este dispositivo.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    _baseText = widget.controller.text.trim();
    setState(() => _listening = true);

    await _speech.listen(
      listenOptions: SpeechListenOptions(localeId: 'es_CO'),
      onResult: (result) {
        final spoken = result.recognizedWords.trim();
        if (spoken.isEmpty) return;
        final combined = _baseText.isEmpty ? spoken : '$_baseText $spoken';
        widget.controller.text = combined;
        widget.controller.selection = TextSelection.fromPosition(
          TextPosition(offset: combined.length),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return IconButton(
      tooltip: _listening ? 'Detener dictado' : widget.tooltip,
      onPressed: _toggleListening,
      icon: Icon(
        _listening ? Icons.mic_rounded : Icons.mic_none_rounded,
        color: _listening ? Colors.red : primary,
      ),
    );
  }
}
