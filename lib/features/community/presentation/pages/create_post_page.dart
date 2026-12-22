import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_back_button.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_media_cover.dart';
import '../../../../shared/widgets/app_toggle.dart';
import '../../data/repositories/community_repository_impl.dart';

/// Figma frame "Create Post" (node 6:166).
class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _text = TextEditingController();
  final List<String> _media = [
    CommunityRepositoryImpl.storyAsset,
    CommunityRepositoryImpl.heroAsset,
  ];

  String _audience = 'Everyone';
  bool _allowComments = true;
  bool _allowSharing = true;
  bool _audienceVisible = true;
  bool _tagPeople = false;
  bool _addLocation = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _showInfo(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  void _publish() {
    if (_text.text.trim().isEmpty && _media.isEmpty) {
      _showInfo('Write something or add media first.');
      return;
    }
    _showInfo('Post published.');
    _close();
  }

  void _pickAudience() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in ['Everyone', 'Followers', 'Only Me'])
              ListTile(
                title: Text(option, style: const TextStyle(fontSize: 13)),
                trailing: option == _audience
                    ? const Icon(Icons.check_rounded, color: AppColors.blue)
                    : null,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  setState(() => _audience = option);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _onAttach(int index) {
    if (index == 0) {
      if (_media.length >= 4) {
        _showInfo('You can add up to 4 items.');
        return;
      }
      setState(() => _media.add(CommunityRepositoryImpl.storyAsset));
      return;
    }
    const labels = ['Photo/Video', 'Music', 'Live', 'Location', 'Tag'];
    _showInfo('${labels[index]} picker is not built yet.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Row(
                children: [
                  AppBackButton(
                    key: const Key('create_post_back_button'),
                    onPressed: _close,
                  ),
                  const Expanded(
                    child: Text(
                      'Create Post',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _publish,
                    child: Container(
                      width: 68,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.blue,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: const Text(
                        'Publish',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AppAvatar(size: 44, initials: 'AV'),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ada Vibes',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _pickAudience,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.blueSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Audience: $_audience',
                                      style: const TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.blue,
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 13,
                                      color: AppColors.blue,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const Key('create_post_text_field'),
                      controller: _text,
                      maxLines: 4,
                      minLines: 4,
                      cursorColor: AppColors.blue,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.ink,
                        height: 1.5,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText:
                            "What's happening? Share your vibe with the community...",
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: AppColors.hint,
                          height: 1.5,
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Attach',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.body,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _AttachAction(
                          icon: Icons.image_outlined,
                          label: 'Photo/Video',
                          onTap: () => _onAttach(0),
                        ),
                        _AttachAction(
                          icon: Icons.music_note_rounded,
                          label: 'Music',
                          onTap: () => _onAttach(1),
                        ),
                        _AttachAction(
                          icon: Icons.sensors_rounded,
                          label: 'Live',
                          onTap: () => _onAttach(2),
                        ),
                        _AttachAction(
                          icon: Icons.location_on_outlined,
                          label: 'Location',
                          onTap: () => _onAttach(3),
                        ),
                        _AttachAction(
                          icon: Icons.person_add_alt_1_rounded,
                          label: 'Tag',
                          onTap: () => _onAttach(4),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Media Preview',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.body,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < _media.length; i++)
                          _MediaThumb(
                            asset: _media[i],
                            onRemove: () => setState(() => _media.removeAt(i)),
                          ),
                        if (_media.length < 4)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _onAttach(0),
                            child: Container(
                              width: 82,
                              height: 82,
                              decoration: BoxDecoration(
                                color: AppColors.blueSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                color: AppColors.blue,
                                size: 26,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Post Settings',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.body,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _SwitchRow(
                      label: 'Allow comments',
                      value: _allowComments,
                      onChanged: (v) => setState(() => _allowComments = v),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _SwitchRow(
                      label: 'Allow sharing',
                      value: _allowSharing,
                      onChanged: (v) => setState(() => _allowSharing = v),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _SwitchRow(
                      label: 'Audience visibility',
                      value: _audienceVisible,
                      onChanged: (v) => setState(() => _audienceVisible = v),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _SwitchRow(
                      label: 'Tag people',
                      value: _tagPeople,
                      onChanged: (v) => setState(() => _tagPeople = v),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _SwitchRow(
                      label: 'Add location',
                      value: _addLocation,
                      onChanged: (v) => setState(() => _addLocation = v),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      key: const Key('create_post_publish_button'),
                      label: 'Publish Post',
                      onPressed: _publish,
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          _showInfo('Saved as draft.');
                          _close();
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            'Save Draft',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.body,
                            ),
                          ),
                        ),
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

class _AttachAction extends StatelessWidget {
  const _AttachAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.mist,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.blue, size: 20),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w500,
                color: AppColors.body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaThumb extends StatelessWidget {
  const _MediaThumb({required this.asset, required this.onRemove});

  final String asset;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      height: 82,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AppMediaCover(
            asset: asset,
            width: 82,
            height: 82,
            radius: 12,
          ),
          Positioned(
            right: 4,
            top: 4,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRemove,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: AppColors.danger,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AppColors.ink,
              ),
            ),
          ),
          AppToggle(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
