import 'package:material_ui/material_ui.dart';
import '../../app/player_state.dart';
import '../../app/progress_service.dart';
import '../../app/theme.dart';

/// Compact live Star Coin counter pill.
class StarCoinPill extends StatelessWidget {
  const StarCoinPill({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PlayerState>(
      valueListenable: ProgressService.instance.state,
      builder: (context, playerState, _) {
        return Container(
          key: const Key('star_coin_pill'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF3B0), MaeveTheme.sunny],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE0A800),
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star_rounded,
                color: Color(0xFFD97706),
                size: 20,
              ),
              const SizedBox(width: 4),
              Text(
                '${playerState.starCoins}',
                key: const Key('star_coin_count'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: MaeveTheme.ink,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
