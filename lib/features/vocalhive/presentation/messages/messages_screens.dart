// Messages — Figma frame 25:2278 — and the chat page with gifts (G17, G18),
// also used for a gift that was received (G19).
import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../gifting/domain/gift.dart';
import '../../../gifting/presentation/gallery/gift_sheets.dart';
import '../../../gifting/presentation/gallery/gift_widgets.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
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

/// One line of a chat: a message, or a gift that was just sent.
class _Entry {
  const _Entry.message(ChatMessage this.message)
      : gift = null,
        time = '';
  const _Entry.gift(SentGift this.gift, this.time) : message = null;

  final ChatMessage? message;
  final SentGift? gift;
  final String time;
}

/// "10:42 AM".
String _clock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  return '$hour:${time.minute.toString().padLeft(2, '0')} '
      '${time.hour < 12 ? 'AM' : 'PM'}';
}

// G18 · Chat (390 x 844). The gift buttons open the G17 sheet.
// G19 · With [received], the chat opens on the gift that arrived.
class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({super.key, required this.id, this.received});
  final String id;
  final ReceivedGift? received;

  @override
  ConsumerState<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  late final List<_Entry> _entries = [
    if (widget.received == null)
      for (final message in HomeSeed.chatSeed) _Entry.message(message),
  ];
  Timer? _reply;

  /// G19 · The quick replies go away once the person has answered.
  var _answered = false;

  @override
  void dispose() {
    _reply?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _add(_Entry entry) {
    setState(() => _entries.add(entry));
    // The list is upside down, so 0 is the newest message.
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  void _addMessage(String text, {required bool isMe, String sender = 'You'}) {
    final now = DateTime.now();
    _add(
      _Entry.message(
        ChatMessage(
          id: 'local-${now.microsecondsSinceEpoch}',
          sender: sender,
          text: text,
          time: _clock(now),
          isMe: isMe,
        ),
      ),
    );
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _addMessage(text, isMe: true);
    _input.clear();
    _answered = true;
  }

  void _quickReply(String text) {
    _answered = true;
    _addMessage(text, isMe: true);
  }

  Widget _giftBack(Conversation chat) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_answered) ...[
            Text(
              'Send a quick reply',
              style: giftText(vh.textPrimary, 9, FontWeight.w700),
            ),
            const SizedBox(height: 11),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final text in const [
                  'Thank you!',
                  "You're the best!",
                  'Love it!',
                ])
                  Material(
                    color: vh.bgBase,
                    shape: StadiumBorder(side: BorderSide(color: vh.border)),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _quickReply(text),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Text(
                          text,
                          style:
                              giftText(vh.textPrimary, 9, FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          GiftWideButton(
            label: 'Send a Gift Back',
            gradient: giftGoldGradient,
            color: const Color(0xFF0B1B3F),
            onPressed: () => _sendGift(chat),
          ),
        ],
      ),
    );
  }

  Future<void> _sendGift(Conversation chat) async {
    final sent = await showGiftSheet(
      context,
      to: GiftPerson(chat.name, photo: chat.avatarAsset),
      category: widget.received == null ? 'Signature Collection' : 'All',
      giftId: widget.received == null ? 'si1' : 'g1',
    );
    if (sent == null || !mounted) return;
    _answered = true;
    _add(_Entry.gift(sent, _clock(DateTime.now())));
    // SAMPLE reply, so the demo chat looks alive. Remove it with the real chat.
    _reply?.cancel();
    _reply = Timer(const Duration(seconds: 2), () {
      if (!mounted || ref.read(walletControllerProvider).isLive) return;
      _addMessage('I love it! Thank you!', isMe: false, sender: chat.name);
    });
  }

  void _openMenu(String name) {
    final vh = context.vh;
    showVhSheet<void>(
      context: context,
      builder: (sheet) => VhSheet(
        title: 'Chat options',
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (icon, label, route) in [
                (
                  Icons.person_outline,
                  'View profile',
                  '${Routes.creatorGifts}?name=${Uri.encodeQueryComponent(name)}',
                ),
                (Icons.card_giftcard, 'Gift history', Routes.giftHistory),
              ])
                ListTile(
                  leading: Icon(icon, color: vh.brandBlue),
                  title: Text(
                    label,
                    style: giftText(vh.textPrimary, 14, FontWeight.w600),
                  ),
                  onTap: () {
                    Navigator.of(sheet).pop();
                    context.push(route);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final look = GiftLook.of(context);
    final conversations = ref.watch(conversationsProvider);
    final received = widget.received;
    final chat = received == null
        ? conversations.firstWhere(
            (c) => c.id == widget.id,
            orElse: () => conversations.first,
          )
        : Conversation(
            id: widget.id,
            name: received.from.name,
            lastMessage: '',
            time: '',
            unread: 0,
            avatarAsset: received.from.photo,
            online: true,
          );
    final hasGift = _entries.any((entry) => entry.gift != null);

    return Scaffold(
      backgroundColor: vh.bgSurface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 16, 12),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(Routes.messages),
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints.tightFor(width: 36, height: 38),
                    icon: Icon(
                      CupertinoIcons.chevron_left,
                      size: 20,
                      color: vh.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  GiftFace(
                    person: GiftPerson(chat.name, photo: chat.avatarAsset),
                    size: 38,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: giftText(vh.textPrimary, 14, FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          chat.online ? 'Online · replies fast' : 'Offline',
                          style:
                              giftText(vh.textSecondary, 8.8, FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  RoundGiftButton(
                    icon: Icons.menu_rounded,
                    label: 'Chat options',
                    look: look,
                    size: 34,
                    onTap: () => _openMenu(chat.name),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: vh.border),
            Expanded(
              // Short chats start at the top, long ones stay on the newest.
              child: Align(
                alignment: Alignment.topCenter,
                child: ListView(
                  controller: _scroll,
                  reverse: true,
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  children: [
                    if (received != null)
                      const _CoinNote(
                        'Coins from gifts are never cash. Gifts are virtual '
                        'items.',
                        height: 40,
                      )
                    else if (hasGift)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _SendAgain(onTap: () => _sendGift(chat)),
                      ),
                    for (final entry in _entries.reversed)
                      if (entry.gift case final gift?)
                        _GiftBubble(sent: gift, time: entry.time)
                      else if (entry.message case final message?)
                        if (message.isGift)
                          _GiftLine(
                            message,
                            onTap: () => context.push(
                              '${Routes.receivedGift}?gift=vh4&from='
                              '${Uri.encodeQueryComponent(chat.name)}',
                            ),
                          )
                        else
                          _MessageBubble(
                            message,
                            showDelivered: received != null,
                          ),
                    if (received != null) ...[
                      if (received.note.isNotEmpty)
                        _MessageBubble(
                          ChatMessage(
                            id: 'note',
                            sender: chat.name,
                            text: received.note,
                            time: '',
                            isMe: false,
                          ),
                        ),
                      _ReceivedCard(received),
                    ],
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: vh.bgSurfaceBlue,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          'Today',
                          style: giftText(vh.textSecondary, 8.5, FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (received == null)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: _CoinNote('Coins are never cash. Gifts stay in chat.'),
              )
            else
              _giftBack(chat),
            _inputBar(chat),
          ],
        ),
      ),
    );
  }

  Widget _inputBar(Conversation chat) {
    final vh = context.vh;
    final edge = OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(color: vh.border),
    );
    Widget round(
      IconData icon,
      String label,
      Gradient gradient,
      Color color,
      VoidCallback onTap,
    ) =>
        Semantics(
          button: true,
          label: label,
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              width: 44,
              height: 44,
              decoration:
                  BoxDecoration(gradient: gradient, shape: BoxShape.circle),
              child: InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: Icon(icon, size: 22, color: color),
              ),
            ),
          ),
        );

    return Container(
      decoration: BoxDecoration(
        color: vh.bgBase,
        border: Border(top: BorderSide(color: vh.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.send,
                  style: giftText(vh.textPrimary, 12, FontWeight.w400),
                  decoration: InputDecoration(
                    hintText: 'Message ${chat.name.split(' ').first}...',
                    hintStyle: giftText(vh.textMuted, 11.5, FontWeight.w400),
                    filled: true,
                    fillColor: vh.bgSurface,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: edge,
                    enabledBorder: edge,
                    focusedBorder: edge.copyWith(
                      borderSide: BorderSide(color: vh.brandBlue, width: 1.5),
                    ),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 12),
              round(
                CupertinoIcons.gift_fill,
                'Send a gift',
                giftGoldGradient,
                const Color(0xFF0B1B3F),
                () => _sendGift(chat),
              ),
              const SizedBox(width: 10),
              round(
                Icons.send_rounded,
                'Send message',
                giftBlueGradient,
                Colors.white,
                _send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble(this.message, {this.showDelivered = false});
  final ChatMessage message;

  /// "Delivered 10:44 AM" under the person's own messages.
  final bool showDelivered;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final mine = message.isMe;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
            mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 270, minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: mine ? null : vh.bgBase,
              gradient: mine ? giftBlueGradient : null,
              borderRadius: BorderRadius.circular(16),
              border: mine ? null : Border.all(color: vh.border),
            ),
            child: Text(
              message.text,
              style: giftText(
                mine ? Colors.white : vh.textPrimary,
                10.8,
                FontWeight.w500,
              ).copyWith(height: 1.35),
            ),
          ),
          if (message.time.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              mine && showDelivered
                  ? 'Delivered ${message.time}'
                  : message.time,
              style: giftText(vh.textSecondary, 8.5, FontWeight.w400),
            ),
          ],
        ],
      ),
    );
  }
}

/// "... sent you a gift". Opens the gift.
class _GiftLine extends StatelessWidget {
  const _GiftLine(this.message, {required this.onTap});
  final ChatMessage message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: vh.brandGold.withValues(alpha: 0.16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: vh.brandGold.withValues(alpha: 0.5)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                '${message.text} · View',
                textAlign: TextAlign.center,
                style: giftText(vh.textPrimary, 10.5, FontWeight.w500),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pale box with the (i) sign.
class _CoinNote extends StatelessWidget {
  const _CoinNote(this.text, {this.height = 32});
  final String text;
  final double height;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: vh.bgSurfaceBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_rounded, size: 13, color: vh.brandBlue),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: giftText(vh.textSecondary, 8.8, FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }
}

/// G19 · The large card of a gift that arrived.
class _ReceivedCard extends StatelessWidget {
  const _ReceivedCard(this.received);
  final ReceivedGift received;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final look = GiftLook.of(context);
    final gift = received.gift;
    final count = received.quantity;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 278,
        constraints: const BoxConstraints(minHeight: 252),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: vh.bgBase,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: vh.border),
        ),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 27, 16, 18),
              child: Column(
                children: [
                  GiftOrb(gift, size: 96, ring: 8, gold: true),
                  const SizedBox(height: 6),
                  Text(
                    count == 1 ? gift.name : '${gift.name} ×$count',
                    textAlign: TextAlign.center,
                    style: giftText(vh.textPrimary, 15, FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'From ${received.from.name}',
                    textAlign: TextAlign.center,
                    style: giftText(vh.textSecondary, 9.3, FontWeight.w400),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: giftGold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CoinDot(8),
                        const SizedBox(width: 4),
                        Text(
                          coinText(gift.coins * count),
                          style: giftText(look.price, 8.4, FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Virtual gift · never cash',
                    style: giftText(vh.textSecondary, 8.4, FontWeight.w400),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 11,
              right: 9,
              child: Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: giftGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A gift in the chat, with what it cost.
class _GiftBubble extends StatelessWidget {
  const _GiftBubble({required this.sent, required this.time});
  final SentGift sent;
  final String time;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final look = GiftLook.of(context);
    final gift = sent.gift;
    return Padding(
      padding: const EdgeInsets.only(left: 14, bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 13),
            decoration: BoxDecoration(
              color: vh.bgBase,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: vh.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GiftOrb(gift, size: 60, ring: 8),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            gift.name,
                            style:
                                giftText(vh.textPrimary, 14, FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: giftGold.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CoinDot(8),
                                const SizedBox(width: 5),
                                Text(
                                  coinText(sent.cost),
                                  style: giftText(
                                    look.price,
                                    8.8,
                                    FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            'Virtual gift · never cash',
                            style: giftText(
                              vh.textSecondary,
                              8.5,
                              FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(height: 1, thickness: 1, color: vh.border),
                const SizedBox(height: 10),
                Text(
                  'From your Coin Wallet · ${coinText(sent.after)} left',
                  style: giftText(vh.textSecondary, 8.8, FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Delivered $time',
            style: giftText(vh.textSecondary, 8.5, FontWeight.w400),
          ),
        ],
      ),
    );
  }
}

class _SendAgain extends StatelessWidget {
  const _SendAgain({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Material(
      color: vh.bgSurfaceBlue,
      borderRadius: BorderRadius.circular(17),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(CupertinoIcons.gift_fill, size: 14, color: vh.brandBlue),
              const SizedBox(width: 7),
              Text(
                'Send another gift',
                style: giftText(vh.brandBlue, 9.8, FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
