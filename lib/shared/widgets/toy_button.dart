import 'package:material_ui/material_ui.dart';

import '../../app/audio_service.dart';
import '../../app/theme.dart';

/// Tactile 3D "Toy Pop" container with gradient face and chunky bottom lip.
class ToyCard extends StatefulWidget {
  const ToyCard({
    super.key,
    required this.color,
    required this.child,
    this.onTap,
    this.tapKey,
    this.borderRadius = 24,
    this.depth = 6,
    this.padding = EdgeInsets.zero,
  });

  final Color color;
  final Widget child;
  final VoidCallback? onTap;
  final Key? tapKey;
  final double borderRadius;
  final double depth;
  final EdgeInsetsGeometry padding;

  @override
  State<ToyCard> createState() => _ToyCardState();
}

class _ToyCardState extends State<ToyCard> {
  bool _pressed = false;

  Color _darken(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  Color _lighten(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }

  @override
  Widget build(BuildContext context) {
    final topColor = _lighten(widget.color, 0.06);
    final bottomLip = _darken(widget.color, 0.14);
    final offset = _pressed ? widget.depth * 0.65 : 0.0;

    return GestureDetector(
      key: widget.tapKey,
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap!();
            },
      onTapCancel: widget.onTap == null
          ? null
          : () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(0, offset, 0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [topColor, widget.color],
          ),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: bottomLip,
              offset: Offset(0, _pressed ? 2 : widget.depth),
              blurRadius: 0,
            ),
            BoxShadow(
              color: widget.color.withValues(alpha: 0.25),
              offset: const Offset(0, 8),
              blurRadius: 14,
            ),
          ],
        ),
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );
  }
}

/// Compact Mute/Unmute and Music Track Switcher controls.
class AudioControlsBar extends StatelessWidget {
  const AudioControlsBar({super.key, this.showTrackLabel = false});

  final bool showTrackLabel;

  @override
  Widget build(BuildContext context) {
    final audio = AudioService.instance;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ValueListenableBuilder<int>(
          valueListenable: audio.currentTrackIndex,
          builder: (context, index, _) {
            final track = AudioService.tracks[index];
            return Tooltip(
              message: 'Switch Music (${track.title})',
              child: InkWell(
                key: const Key('music_track_button'),
                borderRadius: BorderRadius.circular(18),
                onTap: () => audio.nextTrack(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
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
                        Icons.music_note_rounded,
                        color: MaeveTheme.purple,
                        size: 20,
                      ),
                      if (showTrackLabel) ...[
                        const SizedBox(width: 4),
                        Text(
                          track.title,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: MaeveTheme.ink,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(width: 8),
        ValueListenableBuilder<bool>(
          valueListenable: audio.isMuted,
          builder: (context, muted, _) {
            return Tooltip(
              message: muted ? 'Unmute Sound' : 'Mute Sound',
              child: InkWell(
                key: const Key('audio_mute_button'),
                customBorder: const CircleBorder(),
                onTap: () => audio.toggleMute(),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    color: muted ? Colors.grey : MaeveTheme.primary,
                    size: 22,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
