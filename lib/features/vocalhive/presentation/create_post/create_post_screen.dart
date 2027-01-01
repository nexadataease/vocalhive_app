// 08 · Create Post — Figma frame 6:170 (390 x 844).
// Composer, attach row, media preview, post settings, Publish and Save Draft.
// Local session state only: no upload.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../data/home_seed.dart';
import '../providers/feed_controller.dart';

/// The concert photo from Figma, also used by Add Story.
const _concertPhoto = 'assets/images/story-concert.png';

/// Sample photos to pick from until the real gallery is connected.
const _samplePhotos = [
  _concertPhoto,
  HomeSeed.welcomeSinger,
  HomeSeed.djHero,
  HomeSeed.musicLifeAvatar,
];

/// Inter at an exact Figma size, with the variable font's weight axis set.
TextStyle _inter(
  Color color,
  double size,
  FontWeight weight, {
  double height = 1.21,
}) =>
    TextStyle(
      fontFamily: VhTypography.family,
      color: color,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: height,
      letterSpacing: 0,
    );

class _PostDraft {
  const _PostDraft({
    this.text = '',
    this.audience = 'Everyone',
    this.media = const [_concertPhoto, _concertPhoto],
    this.people = '',
    this.location = '',
    this.allowComments = true,
    this.allowSharing = true,
    this.showAudience = true,
  });

  final String text;
  final String audience;
  final List<String> media;
  final String people;
  final String location;
  final bool allowComments;
  final bool allowSharing;
  final bool showAudience;
}

/// The unfinished post. Kept until it is published or the app is closed.
final _draftProvider = NotifierProvider<_DraftController, _PostDraft?>(
  _DraftController.new,
);

class _DraftController extends Notifier<_PostDraft?> {
  @override
  _PostDraft? build() => null;

  void save(_PostDraft draft) => state = draft;
  void clear() => state = null;
}

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  static const _audiences = ['Everyone', 'Followers', 'Only me'];

  late final TextEditingController _text;
  late final List<String> _media;
  late String _audience;
  late String _people;
  late String _location;
  late bool _allowComments;
  late bool _allowSharing;
  late bool _showAudience;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(_draftProvider) ?? const _PostDraft();
    _text = TextEditingController(text: draft.text);
    _media = [...draft.media];
    _audience = draft.audience;
    _people = draft.people;
    _location = draft.location;
    _allowComments = draft.allowComments;
    _allowSharing = draft.allowSharing;
    _showAudience = draft.showAudience;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _back() => context.canPop() ? context.pop() : context.go(Routes.home);

  void _publish() {
    final text = _text.text.trim();
    if (text.isEmpty) {
      _notify('Write something before you publish.');
      return;
    }
    final details = [
      if (_people.isNotEmpty) 'with $_people',
      if (_location.isNotEmpty) 'at $_location',
    ].join(' ');
    ref.read(feedControllerProvider.notifier).addPost(
          text: details.isEmpty ? text : '$text\n— $details',
          imageAsset: _media.isEmpty ? null : _media.first,
          audience: _audience,
        );
    ref.read(_draftProvider.notifier).clear();
    context.go(Routes.discover);
  }

  void _saveDraft() {
    ref.read(_draftProvider.notifier).save(
          _PostDraft(
            text: _text.text,
            audience: _audience,
            media: List.unmodifiable(_media),
            people: _people,
            location: _location,
            allowComments: _allowComments,
            allowSharing: _allowSharing,
            showAudience: _showAudience,
          ),
        );
    _notify('Draft kept until you close the app.');
    context.go(Routes.discover);
  }

  Future<void> _addPhoto() async {
    FocusScope.of(context).unfocus();
    final photo = await showVhSheet<String>(
      context: context,
      builder: (_) => const _PhotoSheet(),
    );
    if (photo == null || !mounted) return;
    setState(() => _media.add(photo));
  }

  Future<void> _editPeople() async {
    final value = await _ask('Tag people', 'e.g. DJ King Zino', _people);
    if (value != null && mounted) setState(() => _people = value);
  }

  Future<void> _editLocation() async {
    final value = await _ask('Add location', 'e.g. Abuja, Nigeria', _location);
    if (value != null && mounted) setState(() => _location = value);
  }

  Future<String?> _ask(String title, String hint, String initial) =>
      showDialog<String>(
        context: context,
        builder: (_) => _InputDialog(title: title, hint: hint, initial: initial),
      );

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      backgroundColor: vh.bgBase,
      body: SafeArea(
        child: Column(
          children: [
            _Header(onBack: _back, onPublish: _publish),
            Divider(height: 1, thickness: 1, color: vh.border),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                children: [
                  _AuthorRow(
                    audience: _audience,
                    audiences: _audiences,
                    onAudience: (v) => setState(() => _audience = v),
                  ),
                  const SizedBox(height: 22),
                  _Composer(controller: _text),
                  const _SectionTitle('Attach'),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _AttachButton(
                        label: 'Photo/Video',
                        icon: CupertinoIcons.photo_fill_on_rectangle_fill,
                        onTap: _addPhoto,
                      ),
                      _AttachButton(
                        label: 'Music',
                        icon: CupertinoIcons.music_note_2,
                        onTap: () => _notify('Music is coming soon.'),
                      ),
                      _AttachButton(
                        label: 'Live',
                        icon: CupertinoIcons.dot_radiowaves_left_right,
                        onTap: () => context.push(Routes.live),
                      ),
                      _AttachButton(
                        label: 'Location',
                        icon: Icons.location_on,
                        onTap: _editLocation,
                      ),
                      _AttachButton(
                        label: 'Tag',
                        icon: Icons.person_add,
                        onTap: _editPeople,
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  const _SectionTitle('Media Preview'),
                  const SizedBox(height: 5),
                  SizedBox(
                    height: 92,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (var i = 0; i < _media.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _MediaTile(
                              asset: _media[i],
                              onRemove: () =>
                                  setState(() => _media.removeAt(i)),
                            ),
                          ),
                        _AddMediaTile(onTap: _addPhoto),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  const _SectionTitle('Post Settings'),
                  const SizedBox(height: 1),
                  _SettingRow(
                    label: 'Allow comments',
                    value: _allowComments,
                    onChanged: (v) => setState(() => _allowComments = v),
                  ),
                  _SettingRow(
                    label: 'Allow sharing',
                    value: _allowSharing,
                    onChanged: (v) => setState(() => _allowSharing = v),
                  ),
                  _SettingRow(
                    label: 'Audience visibility',
                    value: _showAudience,
                    onChanged: (v) => setState(() => _showAudience = v),
                  ),
                  _SettingRow(
                    label: 'Tag people',
                    detail: _people,
                    value: _people.isNotEmpty,
                    onChanged: (on) =>
                        on ? _editPeople() : setState(() => _people = ''),
                  ),
                  _SettingRow(
                    label: 'Add location',
                    detail: _location,
                    value: _location.isNotEmpty,
                    onChanged: (on) =>
                        on ? _editLocation() : setState(() => _location = ''),
                    last: true,
                  ),
                ],
              ),
            ),
            // Hidden while typing so the text box has room. The header's
            // Publish button stays on screen.
            if (!keyboardOpen) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: _BlueButton(
                    label: 'Publish Post',
                    fontSize: 15,
                    onTap: _publish,
                  ),
                ),
              ),
              SizedBox(
                height: 40,
                child: TextButton(
                  onPressed: _saveDraft,
                  child: Text(
                    'Save Draft',
                    style: _inter(vh.textSecondary, 13, FontWeight.w500),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack, required this.onPublish});
  final VoidCallback onBack;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        height: 36,
        child: Row(
          children: [
            Semantics(
              button: true,
              label: 'Back',
              child: Material(
                color: vh.bgSurfaceBlue,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onBack,
                  child: SizedBox.square(
                    dimension: 36,
                    child: Icon(
                      Icons.chevron_left_rounded,
                      size: 24,
                      color: vh.brandBlue,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                'Create Post',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _inter(vh.textPrimary, 17, FontWeight.w700),
              ),
            ),
            _BlueButton(label: 'Publish', fontSize: 13, onTap: onPublish),
          ],
        ),
      ),
    );
  }
}

/// Solid blue pill. Fills its parent when given a tight size.
class _BlueButton extends StatelessWidget {
  const _BlueButton({
    required this.label,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: vh.brandBlue,
        foregroundColor: vh.white,
        minimumSize: const Size(80, 36),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
      ),
      onPressed: onTap,
      child: Text(label, style: _inter(vh.white, fontSize, FontWeight.w700)),
    );
  }
}

class _AuthorRow extends StatelessWidget {
  const _AuthorRow({
    required this.audience,
    required this.audiences,
    required this.onAudience,
  });

  final String audience;
  final List<String> audiences;
  final ValueChanged<String> onAudience;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      children: [
        const VhAvatar(image: HomeSeed.userAvatar, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Vocalhive Member',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _inter(vh.textPrimary, 15, FontWeight.w700),
              ),
              const SizedBox(height: 2),
              PopupMenuButton<String>(
                tooltip: 'Choose who can see this post',
                initialValue: audience,
                onSelected: onAudience,
                itemBuilder: (_) => [
                  for (final option in audiences)
                    PopupMenuItem(value: option, child: Text(option)),
                ],
                child: Container(
                  constraints: const BoxConstraints(minHeight: 24),
                  padding: const EdgeInsets.fromLTRB(8, 0, 5, 0),
                  decoration: BoxDecoration(
                    color: vh.bgSurfaceBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Audience: $audience',
                        style: _inter(vh.brandBlue, 11, FontWeight.w500),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 14,
                        color: vh.brandBlue,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: TextField(
        controller: controller,
        minLines: 6,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        cursorColor: vh.brandBlue,
        style: _inter(vh.textPrimary, 15, FontWeight.w400, height: 22 / 15),
        decoration: InputDecoration(
          hintText: "What's happening? Share your vibe with the community...",
          hintMaxLines: 2,
          hintStyle: _inter(vh.textMuted, 15, FontWeight.w400, height: 22 / 15),
          isDense: true,
          filled: false,
          contentPadding: EdgeInsets.zero,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        label,
        style: _inter(context.vh.textSecondary, 12, FontWeight.w600),
      ),
    );
  }
}

class _AttachButton extends StatelessWidget {
  const _AttachButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Flexible(
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: SizedBox(
          width: 62,
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: vh.bgSurfaceBlue,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 22, color: vh.brandBlue),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: _inter(vh.textSecondary, 9, FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(this.asset);
  final String asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: 92,
      height: 92,
      cacheWidth: 368,
      fit: BoxFit.cover,
      errorBuilder: (context, _, _) => ColoredBox(
        color: context.vh.bgSurfaceBlue,
        child: SizedBox.square(
          dimension: 92,
          child: Icon(Icons.image_outlined, color: context.vh.brandBlue),
        ),
      ),
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.asset, required this.onRemove});
  final String asset;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          _Photo(asset),
          Positioned(
            top: 0,
            right: 0,
            child: Semantics(
              button: true,
              label: 'Remove photo',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                child: Padding(
                  // Makes the 20 px badge easier to tap.
                  padding: const EdgeInsets.fromLTRB(14, 4, 2, 14),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: vh.liveRed,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close_rounded, size: 11, color: vh.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddMediaTile extends StatelessWidget {
  const _AddMediaTile({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: 'Add photo',
      child: Material(
        color: vh.bgSurfaceBlue,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 92,
            child: Icon(Icons.add_rounded, size: 24, color: vh.brandBlue),
          ),
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.detail = '',
    this.last = false,
  });

  final String label;
  final String detail;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      toggled: value,
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Container(
          constraints: BoxConstraints(minHeight: last ? 44 : 45),
          decoration: last
              ? null
              : BoxDecoration(
                  border: Border(bottom: BorderSide(color: vh.border)),
                ),
          child: Row(
            children: [
              Text(
                label,
                style: _inter(vh.textPrimary, 14, FontWeight.w400),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  detail,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(vh.textSecondary, 12, FontWeight.w500),
                ),
              ),
              const SizedBox(width: 12),
              _Toggle(on: value),
            ],
          ),
        ),
      ),
    );
  }
}

/// 40 x 22 switch. The whole row handles the tap.
class _Toggle extends StatelessWidget {
  const _Toggle({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 40,
      height: 22,
      padding: const EdgeInsets.all(3),
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: on
            ? vh.brandBlue
            : (isDark ? vh.border : const Color(0xFFC9D3E8)),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(color: vh.white, shape: BoxShape.circle),
      ),
    );
  }
}

class _PhotoSheet extends StatelessWidget {
  const _PhotoSheet();

  @override
  Widget build(BuildContext context) {
    return VhSheet(
      title: 'Add a photo',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final asset in _samplePhotos)
            GestureDetector(
              onTap: () => Navigator.of(context).pop(asset),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _Photo(asset),
              ),
            ),
        ],
      ),
    );
  }
}

class _InputDialog extends StatefulWidget {
  const _InputDialog({
    required this.title,
    required this.hint,
    required this.initial,
  });

  final String title;
  final String hint;
  final String initial;

  @override
  State<_InputDialog> createState() => _InputDialogState();
}

class _InputDialogState extends State<_InputDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_controller.text.trim());

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 60,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(hintText: widget.hint),
        onSubmitted: (_) => _done(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _done, child: const Text('Done')),
      ],
    );
  }
}