// 08 · Create Post — Figma frame 6:170 ("Vocalhive · Create Post", caption 6:282).
// Text composer, media slot (post-dj.jpg demo), hashtag chips, audience selector, "Post".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../data/home_seed.dart';
import '../providers/feed_controller.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _text = TextEditingController();
  bool _attachImage = true;
  String _audience = 'Community';
  final Set<String> _hashtags = {'#VocalhiveFamily'};

  static const _audiences = ['Community', 'Followers', 'Only me'];
  static const _suggested = ['#VocalhiveFamily', '#NewMusic', '#Vibes', '#VRContest'];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _post() {
    if (_text.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write something before you post.')),
      );
      return;
    }
    ref.read(feedControllerProvider.notifier).addPost(
          text: _text.text,
          imageAsset: _attachImage ? HomeSeed.djHero : null,
          audience: _audience,
          hashtags: _hashtags.toList(),
        );
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'Create Post'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              const VhAvatar(image: HomeSeed.userAvatar, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Vocalhive Member', style: VhTypography.cardTitle(vh.textPrimary)),
                    Text('Posting to $_audience', style: VhTypography.caption(vh.textSecondary)),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Audience',
                initialValue: _audience,
                onSelected: (v) => setState(() => _audience = v),
                itemBuilder: (_) => [
                  for (final a in _audiences) PopupMenuItem(value: a, child: Text(a)),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: vh.bgSurfaceBlue,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.public, size: 14, color: vh.brandBlue),
                      const SizedBox(width: 4),
                      Text(_audience, style: VhTypography.caption(vh.brandBlue)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          VhTextField(
            controller: _text,
            hint: 'Share your vibe with the community...',
            maxLines: 5,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => setState(() => _attachImage = !_attachImage),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                color: vh.bgSurfaceBlue,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _attachImage ? vh.brandBlue : vh.border),
              ),
              child: _attachImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.asset(
                        HomeSeed.djHero,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Center(
                          child: Icon(Icons.image_outlined, color: vh.brandBlue, size: 32),
                        ),
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_outlined, color: vh.brandBlue),
                        const SizedBox(height: 4),
                        Text('Add a photo (demo media)', style: VhTypography.caption(vh.textSecondary)),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Suggested hashtags', style: VhTypography.label(vh.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in _suggested)
                VhChip(
                  label: tag,
                  compact: true,
                  selected: _hashtags.contains(tag),
                  onTap: () => setState(() {
                    if (!_hashtags.remove(tag)) _hashtags.add(tag);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 24),
          VhPrimaryButton(
            label: 'Post',
            icon: Icons.send_rounded,
            onPressed: _post,
          ),
        ],
      ),
    );
  }
}
