// 06 · Add Story — Figma frame 6:17 (390 x 844).
// Full-screen photo with a header, and a navy panel with audience, tools,
// Share Story and Save as Draft. Local session state only: no upload.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/home_seed.dart';
import '../providers/feed_controller.dart';

/// Export "story-media" from Figma and save it here.
const _storyPhoto = 'assets/images/story-concert.png';

// This screen looks the same in light and dark mode, so its colours are fixed.
const _white = Colors.white;
const _panel = Color(0xFF0B1F4B);
const _toolbar = Color(0xFF132A5C);
const _control = Color(0xFF1F3D7A);
const _blue = Color(0xFF1558E8);
const _muted = Color(0xFF98A4BD);

/// Inter at an exact Figma size, with the variable font's weight axis set.
TextStyle _inter(Color color, double size, FontWeight weight) => TextStyle(
      fontFamily: VhTypography.family,
      color: color,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: 1.21,
      letterSpacing: 0,
    );

typedef _Draft = ({String caption, String audience});

/// The unfinished story. Kept until it is shared or the app is closed.
final _draftProvider = NotifierProvider<_DraftController, _Draft?>(
  _DraftController.new,
);

class _DraftController extends Notifier<_Draft?> {
  @override
  _Draft? build() => null;

  void save(_Draft draft) => state = draft;
  void clear() => state = null;
}

class AddStoryScreen extends ConsumerStatefulWidget {
  const AddStoryScreen({super.key});

  @override
  ConsumerState<AddStoryScreen> createState() => _AddStoryScreenState();
}

class _AddStoryScreenState extends ConsumerState<AddStoryScreen> {
  static const _audiences = ['Everyone', 'Followers', 'Only me'];

  late String _caption;
  late String _audience;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(_draftProvider);
    _caption = draft?.caption ?? '';
    _audience = draft?.audience ?? _audiences.first;
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(Routes.home);

  void _share() {
    ref.read(storiesProvider.notifier).addStory(_caption);
    ref.read(_draftProvider.notifier).clear();
    _notify('Story added to your story row (this session only).');
    context.go(Routes.discover);
  }

  void _saveDraft() {
    ref
        .read(_draftProvider.notifier)
        .save((caption: _caption, audience: _audience));
    _notify('Draft kept until you close the app.');
    context.go(Routes.discover);
  }

  Future<void> _editCaption({String suffix = ''}) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _CaptionDialog(initial: '$_caption$suffix'),
    );
    if (result == null || !mounted) return;
    setState(() => _caption = result.trim());
  }

  void _onTool(_Tool tool) {
    switch (tool) {
      case _Tool.text:
        _editCaption();
      case _Tool.mention:
        _editCaption(suffix: _caption.isEmpty ? '@' : ' @');
      default:
        _notify('${tool.label} is coming soon.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _panel,
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    _storyPhoto,
                    fit: BoxFit.fitHeight,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, _, _) => Image.asset(
                      HomeSeed.welcomeSinger,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  if (_caption.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.fromLTRB(24, safe.top + 112, 24, 24),
                      child: Center(
                        child: GestureDetector(
                          onTap: _editCaption,
                          child: Text(
                            _caption,
                            textAlign: TextAlign.center,
                            maxLines: 6,
                            overflow: TextOverflow.ellipsis,
                            style: _inter(_white, 24, FontWeight.w700).copyWith(
                              shadows: const [
                                Shadow(blurRadius: 8, color: Colors.black54),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.32),
                      padding: EdgeInsets.only(top: safe.top + 14, bottom: 58),
                      child: _Header(
                        onBack: _back,
                        onNext: () => context.push(Routes.story),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: _panel,
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                safe.bottom > 6 ? safe.bottom : 6,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        'Share with',
                        style: _inter(_muted, 13, FontWeight.w500),
                      ),
                      const SizedBox(width: 9),
                      _AudiencePill(
                        value: _audience,
                        options: _audiences,
                        onChanged: (v) => setState(() => _audience = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _Toolbar(onTap: _onTool),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _blue,
                        foregroundColor: _white,
                        minimumSize: Size.zero,
                        padding: EdgeInsets.zero,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: _share,
                      child: Text(
                        'Share Story',
                        style: _inter(_white, 15, FontWeight.w700),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: TextButton(
                      style: TextButton.styleFrom(foregroundColor: _muted),
                      onPressed: _saveDraft,
                      child: Text(
                        'Save as Draft',
                        style: _inter(_muted, 13, FontWeight.w500),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack, required this.onNext});
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 36,
        child: Row(
          children: [
            Semantics(
              button: true,
              label: 'Back',
              child: Material(
                color: _white.withValues(alpha: 0.25),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onBack,
                  child: const SizedBox.square(
                    dimension: 36,
                    child: Icon(
                      Icons.chevron_left_rounded,
                      size: 24,
                      color: _white,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                'Add to Your Story',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _inter(_white, 16, FontWeight.w700),
              ),
            ),
            Material(
              color: _blue,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onNext,
                child: Container(
                  height: 36,
                  constraints: const BoxConstraints(minWidth: 72),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  child: Text(
                    'Next',
                    style: _inter(_white, 14, FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AudiencePill extends StatelessWidget {
  const _AudiencePill({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Choose who can see this story',
      initialValue: value,
      color: _control,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final option in options)
          PopupMenuItem(
            value: option,
            child: Text(option, style: _inter(_white, 13, FontWeight.w600)),
          ),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.fromLTRB(12, 0, 9, 0),
        decoration: BoxDecoration(
          color: _control,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value, style: _inter(_white, 13, FontWeight.w600)),
            const SizedBox(width: 6),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 17,
              color: _white,
            ),
          ],
        ),
      ),
    );
  }
}

enum _Tool {
  text('Text', CupertinoIcons.textformat),
  music('Music', CupertinoIcons.music_note_2),
  stickers('Stickers', CupertinoIcons.smiley_fill),
  filters('Filters', null),
  draw('Draw', Icons.brush_rounded),
  effects('Effects', Icons.auto_awesome),
  mention('Mention', Icons.alternate_email_rounded);

  const _Tool(this.label, this.icon);
  final String label;

  /// Null for Filters, which is drawn by [_FiltersIcon].
  final IconData? icon;
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.onTap});
  final ValueChanged<_Tool> onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _toolbar,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Container(
        constraints: const BoxConstraints(minHeight: 74),
        padding: const EdgeInsets.fromLTRB(5, 7, 5, 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final tool in _Tool.values)
              Expanded(
                child: InkResponse(
                  onTap: () => onTap(tool),
                  radius: 30,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: _control,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: tool.icon == null
                            ? const CustomPaint(
                                size: Size.square(18),
                                painter: _FiltersIcon(),
                              )
                            : Icon(tool.icon, size: 18, color: _white),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          tool.label,
                          style: _inter(_muted, 9, FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Three overlapping circles (icon/color-filter), on an 18-unit grid.
class _FiltersIcon extends CustomPainter {
  const _FiltersIcon();

  static const _centres = [Offset(9, 5.9), Offset(5.4, 11.4), Offset(12.6, 11.4)];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 18);
    final fill = Paint()..color = _white;
    final outline = Paint()
      ..color = _control
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    for (final centre in _centres) {
      canvas.drawCircle(centre, 4.4, fill);
    }
    for (final centre in _centres) {
      canvas.drawCircle(centre, 4.1, outline);
    }
  }

  @override
  bool shouldRepaint(covariant _FiltersIcon oldDelegate) => false;
}

class _CaptionDialog extends StatefulWidget {
  const _CaptionDialog({required this.initial});
  final String initial;

  @override
  State<_CaptionDialog> createState() => _CaptionDialogState();
}

class _CaptionDialogState extends State<_CaptionDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add text'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 120,
        minLines: 1,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Say something about this moment...',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Done'),
        ),
      ],
    );
  }
}