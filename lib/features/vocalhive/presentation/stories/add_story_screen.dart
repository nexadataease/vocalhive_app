// 06 · Add Story — Figma frame 6:17 (inventory: "Vocalhive · Add Story", caption 6:90).
// Media picker placeholder, caption, "Share to Story". Local session state only: no upload.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../data/home_seed.dart';
import '../providers/feed_controller.dart';

class AddStoryScreen extends ConsumerStatefulWidget {
  const AddStoryScreen({super.key});

  @override
  ConsumerState<AddStoryScreen> createState() => _AddStoryScreenState();
}

class _AddStoryScreenState extends ConsumerState<AddStoryScreen> {
  final _caption = TextEditingController();
  String? _selectedMedia;

  static const _media = <(String, String, IconData)>[
    ('post-dj.jpg', 'Camera', Icons.camera_alt_outlined),
    ('welcome-singer.jpg', 'Gallery', Icons.photo_library_outlined),
    ('avatar-ada.jpg', 'Text card', Icons.text_fields_rounded),
  ];

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  void _share() {
    ref.read(storiesProvider.notifier).addStory(_caption.text);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Story added to your story row (this session only).')),
    );
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'Add Story', subtitle: 'Local preview · no upload'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: vh.bgSurfaceBlue,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: vh.border),
            ),
            child: _selectedMedia == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate_outlined, size: 44, color: vh.brandBlue),
                      const SizedBox(height: 8),
                      Text('Pick media for your story', style: VhTypography.cardTitle(vh.textPrimary)),
                      const SizedBox(height: 4),
                      Text(
                        'Camera, gallery or text card',
                        style: VhTypography.caption(vh.textSecondary),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/$_selectedMedia',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Center(
                        child: Icon(Icons.image_outlined, size: 40, color: vh.brandBlue),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final m in _media) ...[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _selectedMedia = m.$1),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 72,
                        decoration: BoxDecoration(
                          color: _selectedMedia == m.$1 ? vh.brandBlue : vh.bgSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _selectedMedia == m.$1 ? vh.brandBlue : vh.border,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              m.$3,
                              color: _selectedMedia == m.$1 ? vh.white : vh.brandBlue,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              m.$2,
                              style: VhTypography.caption(
                                _selectedMedia == m.$1 ? vh.white : vh.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          VhTextField(
            controller: _caption,
            label: 'Caption',
            hint: 'Say something about this moment...',
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const VhAvatar(image: HomeSeed.userAvatar, size: 34),
              const SizedBox(width: 8),
              Text('Sharing to My Story', style: VhTypography.caption(vh.textSecondary)),
            ],
          ),
          const SizedBox(height: 20),
          VhPrimaryButton(
            label: 'Share to Story',
            icon: Icons.send_rounded,
            onPressed: _share,
          ),
        ],
      ),
    );
  }
}
