// Messages — Figma frame 25:2278 area (caption "Messages", 25:2289 mockup) and gift entry
// from frame 88:13309 ("Messaging Gift Gallery").
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../data/home_seed.dart';
import '../../domain/models.dart';
import '../providers/feed_controller.dart';

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final conversations = ref.watch(conversationsProvider);
    return Scaffold(
      appBar: const VhTopBar(title: 'Messages'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhSearchBar(
            hint: 'Search messages...',
            onChanged: (_) {},
          ),
          const SizedBox(height: 12),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final c in conversations)
                  VhListTile(
                    leading: VhAvatar(
                      image: c.avatarAsset,
                      initials: c.name,
                      size: 44,
                      badge: c.online
                          ? Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 11,
                                height: 11,
                                decoration: BoxDecoration(
                                  color: vh.successGreen,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: vh.bgBase, width: 2),
                                ),
                              ),
                            )
                          : null,
                    ),
                    title: c.name,
                    subtitle: '${c.lastMessage} · ${c.time}',
                    trailing: c.unread > 0
                        ? VhBadge(count: c.unread)
                        : null,
                    onTap: () => context.push('/messages/${c.id}'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen> {
  final _input = TextEditingController();
  late final List<ChatMessage> _messages = List<ChatMessage>.from(HomeSeed.chatSeed);

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(
        ChatMessage(
          id: 'local-${DateTime.now().microsecondsSinceEpoch}',
          sender: 'You',
          text: text,
          time: 'now',
          isMe: true,
        ),
      );
      _input.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final conversations = ref.watch(conversationsProvider);
    final conversation = conversations.firstWhere(
      (c) => c.id == widget.id,
      orElse: () => conversations.first,
    );
    return Scaffold(
      appBar: VhTopBar(
        title: conversation.name,
        subtitle: conversation.online ? 'Online' : 'Offline',
        actions: [
          VhIconButton(
            icon: Icons.card_giftcard,
            filled: false,
            semanticLabel: 'Send gift',
            onPressed: () => context.push('/gifts/send/g1'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, i) {
                final m = _messages[i];
                if (m.isGift) {
                  return Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: vh.brandGold.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: vh.brandGold.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.card_giftcard, size: 18, color: vh.brandOrange),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              m.text,
                              style: VhTypography.caption(vh.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Align(
                  alignment: m.isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints: const BoxConstraints(maxWidth: 270),
                    decoration: BoxDecoration(
                      color: m.isMe ? vh.brandBlue : vh.bgSurfaceBlue,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(m.isMe ? 16 : 4),
                        bottomRight: Radius.circular(m.isMe ? 4 : 16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.text,
                          style: VhTypography.body(m.isMe ? vh.white : vh.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          m.time,
                          style: VhTypography.caption(
                            m.isMe ? vh.white.withValues(alpha: 0.75) : vh.textMuted,
                          ).copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [
                  VhIconButton(
                    icon: Icons.card_giftcard,
                    onPressed: () => context.push('/gifts/send/g1'),
                    semanticLabel: 'Send gift',
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _input,
                      style: VhTypography.body(vh.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: vh.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: vh.border),
                        ),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  VhIconButton(
                    icon: Icons.send_rounded,
                    color: vh.white,
                    onPressed: _send,
                    semanticLabel: 'Send message',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
