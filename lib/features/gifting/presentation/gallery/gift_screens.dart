// Gifting pages — Figma: gallery G02 to G09, Selected Gift G10 (with the G11 and
// G12 popups), Successful Delivery G13 and Gift Leaderboard.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/gift_seed.dart';
import '../../domain/gift.dart';
import '../providers/gifting_controller.dart';
import 'gift_sheets.dart';
import 'gift_widgets.dart';

/// The bottom bar of the gift pages.
Widget giftBottomBar(BuildContext context) => VhBottomNav(
      currentIndex: 0,
      onTap: (index) => context.go(
        const [
          Routes.home,
          Routes.discover,
          Routes.contests,
          Routes.more,
        ][index],
      ),
      onCreate: () => showCreateSheet(context),
    );

// G02 to G09 · Gift Gallery (390 x 844). One page for all eight categories.
class GiftGalleryScreen extends ConsumerStatefulWidget {
  const GiftGalleryScreen({super.key});

  @override
  ConsumerState<GiftGalleryScreen> createState() => _GiftGalleryScreenState();
}

class _GiftGalleryScreenState extends ConsumerState<GiftGalleryScreen> {
  final _search = TextEditingController();
  var _searching = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(VhGift gift) => context.push('/gifts/send/${gift.id}');

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    final category =
        ref.watch(giftingControllerProvider.select((s) => s.category));
    final info = GiftSeed.info[category]!;
    final query = _searching ? _search.text.trim() : '';
    final gifts =
        query.isEmpty ? GiftSeed.inCategory(category) : GiftSeed.search(query);

    return Scaffold(
      backgroundColor: look.background,
      bottomNavigationBar: giftBottomBar(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  RoundGiftButton(
                    icon: Icons.chevron_left_rounded,
                    label: 'Back',
                    look: look,
                    size: 34,
                    onTap: () => context.canPop()
                        ? context.pop()
                        : context.go(Routes.home),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gift Gallery',
                          style: giftText(look.text, 17, FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Vocalhive Gifts · send with Coins',
                          style: giftText(look.subText, 9.2, FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  RoundGiftButton(
                    icon: _searching
                        ? Icons.search_off_rounded
                        : Icons.search_rounded,
                    label: _searching ? 'Stop searching' : 'Search gifts',
                    look: look,
                    onTap: () {
                      _search.clear();
                      setState(() => _searching = !_searching);
                    },
                  ),
                  const SizedBox(width: 8),
                  RoundGiftButton(
                    icon: Icons.close_rounded,
                    label: 'Close gifts',
                    look: look,
                    onTap: () => context.go(Routes.home),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                children: [
                  GiftWalletCard(
                    goldButton: true,
                    onAdd: () => context.push(Routes.wallet),
                  ),
                  const SizedBox(height: 14),
                  if (_searching)
                    _SearchField(controller: _search, look: look)
                  else
                    GiftTabs(
                      look: look,
                      selected: category,
                      onSelected: ref
                          .read(giftingControllerProvider.notifier)
                          .selectCategory,
                    ),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          query.isEmpty ? info.title : 'Results',
                          style: giftText(look.text, 13, FontWeight.w700),
                        ),
                      ),
                      Text(
                        query.isEmpty
                            ? '${gifts.length} ${info.count}'
                            : '${gifts.length} found',
                        style: giftText(look.subText, 8.8, FontWeight.w400),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ),
                  const SizedBox(height: 7),
                  if (gifts.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'No gifts found. Try another name.',
                        textAlign: TextAlign.center,
                        style: giftText(look.subText, 10.5, FontWeight.w400),
                      ),
                    )
                  else
                    GiftGrid(look: look, gifts: gifts, onTap: _open),
                  if (query.isEmpty) ...[
                    const SizedBox(height: 26),
                    _PickOfTheDay(
                      title: info.pickTitle,
                      gift: GiftSeed.byId(info.pickId),
                      festive: category == 'Celebration',
                      onSend: _open,
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const SizedBox(width: 4),
                      Icon(Icons.info_rounded, size: 12, color: look.subText),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          info.note,
                          style: giftText(look.subText, 8.3, FontWeight.w400),
                        ),
                      ),
                    ],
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

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.look});
  final TextEditingController controller;
  final GiftLook look;

  @override
  Widget build(BuildContext context) {
    final edge = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: look.border),
    );
    return TextField(
      controller: controller,
      autofocus: true,
      textInputAction: TextInputAction.search,
      style: giftText(look.text, 12, FontWeight.w500),
      decoration: InputDecoration(
        hintText: 'Search every gift…',
        hintStyle: giftText(look.subText, 12, FontWeight.w400),
        prefixIcon: Icon(Icons.search_rounded, size: 18, color: look.subText),
        isDense: true,
        filled: false,
        contentPadding: const EdgeInsets.symmetric(vertical: 11),
        border: edge,
        enabledBorder: edge,
        focusedBorder: edge.copyWith(
          borderSide: BorderSide(color: look.accent, width: 1.5),
        ),
      ),
    );
  }
}

class _PickOfTheDay extends StatelessWidget {
  const _PickOfTheDay({
    required this.title,
    required this.gift,
    required this.festive,
    required this.onSend,
  });
  final String title;
  final VhGift gift;

  /// Celebration has a pink and orange banner.
  final bool festive;
  final ValueChanged<VhGift> onSend;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: dark && !festive ? vh.bgSurfaceBlue : null,
        gradient: festive
            ? const LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [Color(0xFFD61A5F), Color(0xFFFF8A3D)],
              )
            : dark
                ? null
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFEDF3FF), Color(0xFFDDE8FE)],
                  ),
      ),
      child: Row(
        children: [
          if (festive)
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFFFE9DF),
                shape: BoxShape.circle,
              ),
              child: GiftSymbol(gift, size: 21, color: gift.style.dark),
            )
          else
            GiftOrb(gift, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: giftText(
                    festive
                        ? Colors.white
                        : dark
                            ? gift.style.light
                            : gift.style.label,
                    7.3,
                    FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${gift.name} · ${coinText(gift.coins)}',
                  style: giftText(
                    festive ? Colors.white : vh.textPrimary,
                    10.3,
                    FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: BoxDecoration(
                color: festive ? Colors.white : null,
                gradient: festive ? null : giftBlueGradient,
                borderRadius: BorderRadius.circular(13),
              ),
              child: InkWell(
                onTap: () => onSend(gift),
                borderRadius: BorderRadius.circular(13),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 17, vertical: 8),
                  child: Text(
                    'Send',
                    style: giftText(
                      festive ? const Color(0xFFBE1857) : Colors.white,
                      9,
                      FontWeight.w700,
                    ),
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

// G10 · Selected Gift (390 x 844), then G13 once the gift is sent.
class SendGiftScreen extends ConsumerStatefulWidget {
  const SendGiftScreen({super.key, required this.giftId, this.recipient});
  final String giftId;

  /// Name of the person who gets the gift. The page lets people change it.
  final String? recipient;

  @override
  ConsumerState<SendGiftScreen> createState() => _SendGiftScreenState();
}

class _SendGiftScreenState extends ConsumerState<SendGiftScreen> {
  final _note = TextEditingController();
  late final _gift = GiftSeed.byId(widget.giftId);
  late var _to = GiftSeed.person(widget.recipient);
  var _quantity = 1;
  var _busy = false;
  SentGift? _sent;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(Routes.gifting);

  Future<void> _continue() async {
    if (_busy) return;
    _busy = true;
    FocusScope.of(context).unfocus();
    await _send();
    _busy = false;
  }

  Future<void> _send() async {
    final cost = _gift.coins * _quantity;
    final balance = ref.read(walletControllerProvider).coins;
    if (cost > balance) return _lowCoins(balance, cost);
    final sure = await confirmGift(
      context,
      gift: _gift,
      quantity: _quantity,
      to: _to,
      balance: balance,
    );
    if (!sure || !mounted) return;
    final (result, sent) = sendGiftNow(
      ref,
      gift: _gift,
      to: _to,
      quantity: _quantity,
      note: _note.text.trim(),
    );
    switch (result) {
      case GiftResult.sent:
        setState(() => _sent = sent);
      case GiftResult.needCoins:
        await _lowCoins(ref.read(walletControllerProvider).coins, cost);
      case GiftResult.refused:
        break; // The app shows why at the bottom of the page.
    }
  }

  Future<void> _lowCoins(num balance, int cost) async {
    final choice = await showLowCoins(context, balance: balance, cost: cost);
    if (!mounted || choice == null) return;
    switch (choice) {
      case LowCoinsChoice.addCoins:
        context.push(Routes.wallet);
      case LowCoinsChoice.anotherGift:
        context.pushReplacement(Routes.gifting);
    }
  }

  Future<void> _changePerson() async {
    final people = [
      if (!GiftSeed.people.any((p) => p.name == _to.name)) _to,
      ...GiftSeed.people,
    ];
    final choice = await showVhSheet<GiftPerson>(
      context: context,
      builder: (sheet) => VhSheet(
        title: 'Send to',
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final person in people)
                ListTile(
                  leading: GiftFace(person: person, size: 38),
                  title: Text(
                    person.name,
                    style: giftText(
                      sheet.vh.textPrimary,
                      13,
                      FontWeight.w700,
                    ),
                  ),
                  subtitle: person.handle.isEmpty
                      ? null
                      : Text(
                          person.handle,
                          style: giftText(
                            sheet.vh.textSecondary,
                            11,
                            FontWeight.w400,
                          ),
                        ),
                  trailing: person.name == _to.name
                      ? Icon(Icons.check_rounded, color: sheet.vh.brandBlue)
                      : null,
                  onTap: () => Navigator.of(sheet).pop(person),
                ),
            ],
          ),
        ),
      ),
    );
    if (choice != null && mounted) setState(() => _to = choice);
  }

  @override
  Widget build(BuildContext context) {
    final sent = _sent;
    if (sent != null) return _GiftSentPage(sent);

    final look = GiftLook.of(context);
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final coins = ref.watch(walletControllerProvider.select((w) => w.coins));
    final cost = _gift.coins * _quantity;
    final after = coins - cost;
    final field = dark ? vh.bgSurface : const Color(0xFFF7F9FE);
    final box = BoxDecoration(
      color: field,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: look.border),
    );
    final personLine = [
      if (_to.handle.isNotEmpty) _to.handle,
      if (_to.details.isNotEmpty) _to.details,
    ].join(' · ');

    return Scaffold(
      backgroundColor: const Color(0xFF0B2B80),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF1A4099), Color(0xFF061B6B)],
            stops: [0, 0.35],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
                child: Row(
                  children: [
                    GiftFace(person: _to, size: 46),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _to.name,
                            style: giftText(Colors.white, 13, FontWeight.w700),
                          ),
                          if (personLine.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              personLine,
                              style: giftText(
                                const Color(0xFFB9C7EE),
                                9,
                                FontWeight.w400,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Material(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: IconButton(
                        tooltip: 'Back',
                        onPressed: _back,
                        constraints: const BoxConstraints.tightFor(
                          width: 34,
                          height: 34,
                        ),
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: look.background,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: look.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Send a Gift',
                                  style: giftText(
                                    look.text,
                                    17,
                                    FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  "Make someone's moment special.",
                                  style: giftText(
                                    look.subText,
                                    9.2,
                                    FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          RoundGiftButton(
                            icon: Icons.close_rounded,
                            label: 'Close',
                            look: look,
                            onTap: _back,
                          ),
                        ],
                      ),
                      const SizedBox(height: 11),
                      _GiftHero(_gift),
                      const SizedBox(height: 14),
                      _label('Recipient', look),
                      Container(
                        decoration: box,
                        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                        child: Row(
                          children: [
                            GiftFace(person: _to, size: 32),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _to.name,
                                style:
                                    giftText(look.text, 10.8, FontWeight.w700),
                              ),
                            ),
                            Material(
                              color: look.round,
                              borderRadius: BorderRadius.circular(13),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: _changePerson,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    'Change',
                                    style: giftText(
                                      look.accent,
                                      8.8,
                                      FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Quantity',
                                  style:
                                      giftText(look.text, 9.8, FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Max ${GiftingController.maxQuantity} per '
                                  'gift order',
                                  style: giftText(
                                    look.subText,
                                    8.5,
                                    FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _QuantityButton(
                            icon: Icons.remove_rounded,
                            label: 'One less',
                            onTap: _quantity > 1
                                ? () => setState(() => _quantity--)
                                : null,
                          ),
                          Container(
                            width: 44,
                            height: 32,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: field,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: look.border),
                            ),
                            child: Text(
                              '$_quantity',
                              style: giftText(look.text, 13, FontWeight.w700),
                            ),
                          ),
                          _QuantityButton(
                            icon: Icons.add_rounded,
                            label: 'One more',
                            filled: true,
                            onTap: _quantity < GiftingController.maxQuantity
                                ? () => setState(() => _quantity++)
                                : null,
                          ),
                          const SizedBox(width: 18),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _label('Add a message', look)),
                          Text(
                            'Optional',
                            style: giftText(look.subText, 8.5, FontWeight.w400),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ),
                      Container(
                        decoration: box,
                        padding: const EdgeInsets.fromLTRB(14, 11, 11, 8),
                        child: TextField(
                          controller: _note,
                          maxLength: 100,
                          minLines: 1,
                          maxLines: 3,
                          textCapitalization: TextCapitalization.sentences,
                          style: giftText(look.text, 10.3, FontWeight.w500),
                          decoration: InputDecoration(
                            hintText: 'Hope this makes your day!',
                            hintStyle:
                                giftText(look.subText, 10.3, FontWeight.w400),
                            counterStyle:
                                giftText(look.subText, 8, FontWeight.w400),
                            isDense: true,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        decoration: box,
                        padding: const EdgeInsets.fromLTRB(14, 10, 18, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sum(
                              '${_gift.name} × $_quantity',
                              coinText(cost),
                              look.text,
                              look,
                            ),
                            const SizedBox(height: 8),
                            _sum(
                              'Wallet balance',
                              after < 0
                                  ? coinText(coins)
                                  : '${coinText(coins).split(' ').first} → '
                                      '${coinText(after)}',
                              after < 0 ? giftRed : look.accent,
                              look,
                            ),
                            const SizedBox(height: 9),
                            Text(
                              'No Coins are deducted until you confirm.',
                              style:
                                  giftText(look.subText, 8, FontWeight.w400),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      GiftWideButton(
                        label: 'Continue · ${coinText(cost)}',
                        onPressed: _continue,
                      ),
                      TextButton(
                        onPressed: _back,
                        child: Text(
                          'Cancel',
                          style: giftText(look.subText, 9.8, FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text, GiftLook look) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(text, style: giftText(look.text, 9.5, FontWeight.w700)),
      );

  Widget _sum(String name, String value, Color color, GiftLook look) => Row(
        children: [
          Text(name, style: giftText(look.subText, 9.5, FontWeight.w400)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: giftText(color, 9.8, FontWeight.w700),
            ),
          ),
        ],
      );
}

/// Large picture of the chosen gift.
class _GiftHero extends StatelessWidget {
  const _GiftHero(this.gift);
  final VhGift gift;

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final style = gift.style;
    final details = gift.category == 'Popular'
        ? gift.id == 'g1'
            ? 'All Gifts · Most loved gift'
            : 'All Gifts'
        : gift.category;
    return Container(
      constraints: const BoxConstraints(minHeight: 132),
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      decoration: BoxDecoration(
        color: dark ? context.vh.bgSurface : style.glow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: style == GiftStyle.gold
              ? const Color(0xFFFFE7B8)
              : style.light.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          GiftOrb(
            gift,
            size: 84,
            ring: 8,
            ringColor: style.light.withValues(alpha: 0.28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gift.name,
                  style: giftText(look.text, 17, FontWeight.w700),
                ),
                const SizedBox(height: 7),
                Container(
                  constraints: const BoxConstraints(minWidth: 76),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: style.light.withValues(alpha: dark ? 0.2 : 0.45),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    gift.tag,
                    textAlign: TextAlign.center,
                    style: giftText(
                      dark ? style.light : style.label,
                      7,
                      FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  details,
                  style: giftText(look.subText, 9, FontWeight.w400),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const CoinDot(12),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${coinText(gift.coins)} each',
                        style: giftText(look.price, 10.5, FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });
  final IconData icon;
  final String label;

  /// Null when the limit is reached.
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: Material(
        color: filled ? vh.brandBlue : vh.bgSurfaceBlue,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: label,
          onPressed: onTap,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 32, height: 32),
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: Icon(
            icon,
            size: 17,
            color: filled ? Colors.white : vh.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Opens G13 over the current page, for gifts that were sent from a story.
Future<void> showGiftSent(BuildContext context, SentGift sent) async {
  final again = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(
      builder: (page) => _GiftSentPage(
        sent,
        onDone: () => Navigator.of(page).pop(false),
        onAgain: () => Navigator.of(page).pop(true),
      ),
    ),
  );
  if (again == true && context.mounted) await context.push(Routes.gifting);
}

// G13 · Successful Delivery (390 x 844).
class _GiftSentPage extends StatelessWidget {
  const _GiftSentPage(this.sent, {this.onDone, this.onAgain});
  final SentGift sent;

  /// Set when the page was opened with [showGiftSent].
  final VoidCallback? onDone;
  final VoidCallback? onAgain;

  @override
  Widget build(BuildContext context) {
    final look = GiftLook.of(context);
    final vh = context.vh;
    final gift = sent.gift;
    final count = '${gift.name} × ${sent.quantity}';

    return Scaffold(
      backgroundColor: vh.bgSurface,
      bottomNavigationBar: giftBottomBar(context),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 46, 16, 18),
          children: [
            SizedBox(
              height: 216,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  const Positioned.fill(
                    child: CustomPaint(painter: _ConfettiPainter()),
                  ),
                  Positioned(
                    top: 24,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.6, end: 1),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (_, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: SizedBox(
                        width: 168,
                        height: 168,
                        child: Stack(
                          children: [
                            Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: giftGold.withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                              ),
                              child: GiftOrb(
                                gift,
                                size: 100,
                                ring: 16,
                                ringColor: giftGold.withValues(alpha: 0.24),
                              ),
                            ),
                            Positioned(
                              right: 23,
                              bottom: 34,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: giftGreen,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 3),
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 17,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Your ${gift.name} has been sent successfully!',
                textAlign: TextAlign.center,
                style: giftText(look.text, 14.5, FontWeight.w700)
                    .copyWith(height: 1.38),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${sent.to.name} will see it in chat right away.',
              textAlign: TextAlign.center,
              style: giftText(look.subText, 9.5, FontWeight.w400),
            ),
            const SizedBox(height: 17),
            _walletCard(count),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              decoration: BoxDecoration(
                color: look.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: look.border),
              ),
              child: GiftLines(
                look: look,
                rows: [
                  ('Gift', count, null, false),
                  ('Sent to', sent.to.name, null, false),
                  if (sent.note.isNotEmpty) ('Message', sent.note, null, false),
                  ('Status', 'Delivered', giftGreen, false),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GiftWideButton(
              label: 'Done',
              onPressed: onDone ??
                  () => context.canPop()
                      ? context.pop()
                      : context.go(Routes.home),
            ),
            const SizedBox(height: 12),
            GiftPlainButton(
              label: 'Send Another Gift',
              look: look,
              outlined: true,
              height: 46,
              onPressed:
                  onAgain ?? () => context.pushReplacement(Routes.gifting),
            ),
            const SizedBox(height: 14),
            Text(
              'Coins are never cash. Gifts are virtual.',
              textAlign: TextAlign.center,
              style: giftText(look.subText, 8.5, FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _walletCard(String count) => Container(
        height: 104,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [Color(0xFF0B36CC), Color(0xFF1558E8)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: 22,
              top: 8,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: 28,
              top: 40,
              child: Container(
                constraints: const BoxConstraints(minWidth: 74),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '−${coinText(sent.cost).split(' ').first}',
                  textAlign: TextAlign.center,
                  style: giftText(giftRed, 9.8, FontWeight.w700),
                ),
              ),
            ),
            Positioned.fill(
              right: 110,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 0, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Coin Wallet',
                      style: giftText(
                        const Color(0xFFDCE7FF),
                        9,
                        FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const CoinDot(16),
                        const SizedBox(width: 6),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              coinText(sent.after),
                              style:
                                  giftText(Colors.white, 18, FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      '$count · To ${sent.to.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: giftText(
                        const Color(0xFFDCE7FF),
                        9,
                        FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

/// Small coloured dots and squares around the gift.
class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter();

  /// Left and top as parts of the area, size, round (or square) and colour.
  static const _bits = [
    (0.07, 0.03, 10.0, true, Color(0xFFFFD76B)),
    (0.91, 0.11, 8.0, true, Color(0xFF1558E8)),
    (0.13, 0.26, 8.0, false, Color(0xFFF5A624)),
    (0.85, 0.44, 12.0, true, Color(0xFFFF8A3D)),
    (0.04, 0.56, 8.0, false, Color(0xFF9F70FF)),
    (0.94, 0.76, 8.0, true, Color(0xFF22D3EE)),
    (0.09, 0.95, 8.0, false, Color(0xFFFFD76B)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, side, round, color) in _bits) {
      final area = Rect.fromLTWH(x * size.width, y * size.height, side, side);
      final paint = Paint()..color = color;
      round ? canvas.drawOval(area, paint) : canvas.drawRect(area, paint);
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}

/// Everyone on the gift leaderboard.
class GiftLeaderboardScreen extends StatelessWidget {
  const GiftLeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const VhTopBar(
          title: 'Gift Leaderboard',
          subtitle: 'People who sent the most gifts',
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: GiftLeaders(look: GiftLook.of(context)),
        ),
      );
}
