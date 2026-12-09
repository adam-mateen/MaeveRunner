import 'package:material_ui/material_ui.dart';

import '../../app/audio_service.dart';
import '../../app/theme.dart';
import 'toy_button.dart';

/// Shared top bar, pastel gradient background, and audio controls for all games.
class GameScaffold extends StatelessWidget {
  const GameScaffold({
    super.key,
    required this.title,
    required this.accentColor,
    required this.body,
    this.actions,
    this.maxWidth = 820,
  });

  final String title;
  final Color accentColor;
  final Widget body;
  final List<Widget>? actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(6),
          child: Semantics(
            label: 'Back to Home',
            button: true,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                key: const Key('back_home_button'),
                customBorder: const CircleBorder(),
                onTap: () {
                  AudioService.instance.playTap();
                  Navigator.of(context).pop();
                },
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: MaeveTheme.ink,
                  size: 28,
                ),
              ),
            ),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 4),
            child: AudioControlsBar(),
          ),
          ...?actions,
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              MaeveTheme.background,
              accentColor.withValues(alpha: 0.08),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: body,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
