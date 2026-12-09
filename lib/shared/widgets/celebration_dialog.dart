import 'package:material_ui/material_ui.dart';

import '../../app/audio_service.dart';
import '../../app/player_state.dart';
import '../../app/theme.dart';
import 'confetti_overlay.dart';

/// Kid-friendly celebration dialog with confetti burst shown on win/completion.
Future<void> showCelebrationDialog({
  required BuildContext context,
  required String title,
  required String message,
  required Color accentColor,
  int stars = 3,
  GameReward? reward,
  required VoidCallback onPlayAgain,
  VoidCallback? onHome,
}) {
  AudioService.instance.playWin();
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return Stack(
        children: [
          const ConfettiBurst(),
          Center(
            child: Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              backgroundColor: Colors.white,
              elevation: 10,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final earned = index < stars;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            earned
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: earned
                                ? MaeveTheme.sunny
                                : Colors.grey.shade300,
                            size: 48,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: MaeveTheme.ink,
                      ),
                    ),
                    if (reward != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        key: const Key('celebration_reward_pill'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8DC),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: MaeveTheme.sunny,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFD97706),
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '+${reward.coinsEarned} Stars • ${reward.affinity.label}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: MaeveTheme.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          key: const Key('celebration_home_button'),
                          onPressed: () {
                            AudioService.instance.playTap();
                            Navigator.of(dialogContext).pop();
                            if (onHome != null) {
                              onHome();
                            } else {
                              Navigator.of(context).pop();
                            }
                          },
                          icon: const Icon(Icons.home_rounded),
                          label: const Text('Home'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(120, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                        ElevatedButton.icon(
                          key: const Key('celebration_play_again_button'),
                          onPressed: () {
                            AudioService.instance.playTap();
                            Navigator.of(dialogContext).pop();
                            onPlayAgain();
                          },
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Play Again'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(140, 50),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
