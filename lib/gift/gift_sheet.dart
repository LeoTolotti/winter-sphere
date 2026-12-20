import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../scenes/city_scene.dart';
import '../theme/palette.dart';
import 'gift_link.dart';

/// Lets the user write a short message and copy a link that opens the globe
/// on the current city with that message.
Future<void> showGiftSheet(BuildContext context, CityScene scene) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Palette.deepNight.withValues(alpha: 0.97),
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _GiftSheet(scene: scene),
  );
}

class _GiftSheet extends StatefulWidget {
  const _GiftSheet({required this.scene});

  final CityScene scene;

  @override
  State<_GiftSheet> createState() => _GiftSheetState();
}

class _GiftSheetState extends State<_GiftSheet> {
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    final link = GiftLink.build(widget.scene.id, _message.text);
    await Clipboard.setData(ClipboardData(text: link.toString()));
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Link copied. Paste it in a message.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      // Keeps the field above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Send ${widget.scene.city} to someone',
                style: text.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'They open the link and get this globe with your message.',
                style: text.bodySmall?.copyWith(color: Palette.iceBlue),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _message,
                autofocus: true,
                maxLength: GiftLink.maxMessageLength,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Your message',
                  hintText: 'Merry Christmas from Rome!',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _copy,
                icon: const Icon(Icons.link),
                label: const Text('Copy link'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
