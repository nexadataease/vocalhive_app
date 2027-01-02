// 31 · Transaction History — Figma frame 49:7757 (screen 390 x 844).
// Rows come from walletControllerProvider.transactions. Search text, filter
// tab, date and status filters, sort order and page size live in
// transactionHistoryProvider. The Filters link and the Date, Status and Type
// chips open the filter sheet.
// Tapping a row opens 31a · Transaction Details with that transaction.
// Back goes to 19 · Main Wallet Dashboard.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../data/wallet_seed.dart';
import '../../domain/wallet_models.dart';
import '../coin_wallet/coin_wallet_chrome.dart';
import '../providers/wallet_controller.dart';

const _linkBlue = Color(0xFF1558E8);
const _card = Color(0xFFF4F7FD);
const _softBlue = Color(0xFFE7EFFF);
const _green = Color(0xFF16A34A);
const _greenDark = Color(0xFF4ADE80);
const _greenBg = Color(0xFFE7F7EE);
const _amber = Color(0xFFF5A623);
const _amberBg = Color(0xFFFFF4E0);
const _purple = Color(0xFF6D28D9);
const _purpleDark = Color(0xFFB794F6);
const _purpleBg = Color(0xFFF3ECFF);
const _red = Color(0xFFF0293A);
const _redBg = Color(0xFFFFE9EC);

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

bool _isConversion(WalletTransaction t) =>
    t.category == 'Convert' ||
    (t.category == 'V-Coin' && t.title.startsWith('Converted'));

/// "Cash", "Coins", "Transfer", "Conversion" or "Bills".
String _typeLabel(WalletTransaction t) {
  if (_isConversion(t)) return 'Conversion';
  return switch (t.category) {
    'V-Coin' => 'Coins',
    'Transfer' => 'Transfer',
    'Bills' => 'Bills',
    _ => 'Cash',
  };
}

/// "+₦50,000.00" or "+2,000 Coins".
String _amount(WalletTransaction t, CurrencyInfo ngn) {
  final sign = t.isCredit ? '+' : '-';
  if (t.category == 'V-Coin') return '$sign${coinCoins(t.amount)}';
  return '$sign${coinMoney(ngn, t.amount)}';
}

class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState
    extends ConsumerState<TransactionHistoryScreen> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(
      text: ref.read(transactionHistoryProvider).query,
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wallet = ref.watch(walletControllerProvider);
    final state = ref.watch(transactionHistoryProvider);
    final controller = ref.read(transactionHistoryProvider.notifier);
    final unread = ref.watch(unreadNotificationsProvider);
    final ngn = WalletSeed.currencies.first;
    final link = dark ? vh.brandElectric : _linkBlue;
    final green = dark ? _greenDark : _green;
    final red = dark ? vh.liveRed : _red;
    final purple = dark ? _purpleDark : _purple;

    final rows = transactionHistoryRows(wallet.transactions, state);
    final shown = rows.take(state.limit).toList();
    final hasMore = rows.length > shown.length;
    final countText = rows.length == 1
        ? 'Showing 1 transaction'
        : 'Showing ${rows.length} transactions';
    final sortLabel = state.newestFirst ? 'Newest first' : 'Oldest first';
    final dateLabel = 'Date: ${state.date.label}';
    final statusLabel = 'Status: ${state.status.label}';
    final typeLabel =
        'Type: ${state.tab == TransactionTab.all ? 'All' : state.tab.label}';
    final now = DateTime.now();
    final today =
        'Today · ${_months[now.month - 1]} ${now.day}, ${now.year}';

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void back() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.wallet);
      }
    }

    // Filters link and the Date, Status and Type chips all open this sheet.
    void openFilters() => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => _FilterSheet(
            initial: state,
            onApply: (date, status, tab) =>
                controller.setFilters(date: date, status: status, tab: tab),
          ),
        );

    // A fast double tap must not push 31a twice.
    void openDetails(WalletTransaction t) {
      if (ModalRoute.of(context)?.isCurrent != true) return;
      ref.read(transactionDetailIdProvider.notifier).select(t.id);
      context.push(Routes.walletHistoryDetails);
    }

    Widget px(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: child,
        );

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Scaffold(
        backgroundColor: vh.bgBase,
        bottomNavigationBar: CoinBottomNav(
          currentIndex: 3,
          onTap: openTab,
          onCreate: () => showCreateSheet(context),
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 7, 0, 36),
            children: [
              px(CoinHeader(unread: unread)),
              const SizedBox(height: 29),
              // Title, subtitle and the back hot zone over the title start.
              px(
                SizedBox(
                  height: 36,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        child: Text(
                          'Transaction History',
                          style: coinInter(
                            vh.textPrimary,
                            20,
                            FontWeight.w700,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 24,
                        right: 0,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'All cash and coin activity in one place.',
                            style: coinInter(
                              vh.textSecondary,
                              9,
                              FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                      // Figma link box: Back -> 19, x16 y78, 40 x 36.
                      Positioned(
                        left: 0,
                        top: 0,
                        width: 40,
                        height: 36,
                        child: Semantics(
                          container: true,
                          button: true,
                          excludeSemantics: true,
                          label: 'Back',
                          onTap: back,
                          child: InkWell(
                            onTap: back,
                            borderRadius: BorderRadius.circular(8),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Search box with the Filters link.
              px(
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: dark ? vh.bgSurface : _card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 10,
                        top: 12,
                        child: Icon(
                          Icons.search_rounded,
                          size: 16,
                          color: vh.textSecondary,
                        ),
                      ),
                      Positioned.fill(
                        child: TextField(
                          controller: _search,
                          onChanged: controller.setQuery,
                          textInputAction: TextInputAction.search,
                          maxLines: 1,
                          style: coinInter(vh.textPrimary, 8.5, FontWeight.w500),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: false,
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.fromLTRB(34, 14, 78, 12),
                            hintText: 'Search transactions',
                            hintMaxLines: 1,
                            hintStyle: coinInter(
                              vh.textSecondary,
                              8.5,
                              FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        top: 0,
                        bottom: 0,
                        child: Semantics(
                          container: true,
                          button: true,
                          excludeSemantics: true,
                          label: 'Filters',
                          onTap: openFilters,
                          child: InkWell(
                            onTap: openFilters,
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Center(
                                child: Text(
                                  'Filters',
                                  style: coinInter(link, 8.5, FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Filter tabs; they scroll sideways (Figma cuts Tab 6 at the edge).
              SizedBox(
                height: 28,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 16),
                  itemCount: TransactionTab.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, i) {
                    final tab = TransactionTab.values[i];
                    return _TabChip(
                      label: tab.label,
                      selected: state.tab == tab,
                      dark: dark,
                      link: link,
                      onTap: () => controller.selectTab(tab),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              // Count and sort.
              px(
                SizedBox(
                  height: 18,
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                countText,
                                style: coinInter(
                                  vh.textSecondary,
                                  8,
                                  FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Semantics(
                        container: true,
                        button: true,
                        excludeSemantics: true,
                        label: sortLabel,
                        onTap: controller.toggleSort,
                        child: InkWell(
                          onTap: controller.toggleSort,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              sortLabel,
                              style: coinInter(link, 8, FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              if (rows.isNotEmpty) ...[
                px(
                  SizedBox(
                    height: 10,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        today,
                        style: coinInter(
                          vh.textSecondary,
                          8.5,
                          FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              // List card.
              px(
                shown.isEmpty
                  ? Container(
                    height: 110,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: dark ? vh.bgSurface : _card,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'No transactions found.',
                      style: coinInter(vh.textSecondary, 9, FontWeight.w500),
                    ),
                  )
                  : Material(
                    color: dark ? vh.bgSurface : _card,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 14, 10),
                      child: Column(
                        children: [
                          for (var i = 0; i < shown.length; i++) ...[
                            if (i > 0) const SizedBox(height: 14),
                            _TransactionRow(
                              transaction: shown[i],
                              ngn: ngn,
                              dark: dark,
                              link: link,
                              green: green,
                              red: red,
                              purple: purple,
                              onTap: () => openDetails(shown[i]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ),
              if (hasMore) ...[
                const SizedBox(height: 16),
                px(
                  Semantics(
                    container: true,
                    button: true,
                    excludeSemantics: true,
                    label: 'Load More Transactions',
                    onTap: controller.loadMore,
                    child: InkWell(
                      onTap: controller.loadMore,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: dark ? vh.bgSurfaceBlue : _softBlue,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'Load More Transactions',
                          style: coinInter(link, 9.5, FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              // Date, status and type chips; each one opens the filter sheet.
              // Flex 116 : 112 : 118 gives the Figma widths on 390 and shrinks
              // on narrow screens.
              px(
                Row(
                  children: [
                    Expanded(
                      flex: 116,
                      child: _FilterChip(
                        label: dateLabel,
                        active: state.date != TransactionDateFilter.all,
                        dark: dark,
                        link: link,
                        onTap: openFilters,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 112,
                      child: _FilterChip(
                        label: statusLabel,
                        active: state.status != TransactionStatusFilter.all,
                        dark: dark,
                        link: link,
                        onTap: openFilters,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 118,
                      child: _FilterChip(
                        label: typeLabel,
                        active: state.tab != TransactionTab.all,
                        dark: dark,
                        link: link,
                        onTap: openFilters,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Tip card.
              px(
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: dark ? vh.bgSurface : _card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 12,
                        top: 16,
                        child: Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: vh.textSecondary,
                        ),
                      ),
                      Positioned(
                        left: 36,
                        top: 17,
                        right: 12,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Tap a transaction to view details and download the receipt.',
                            style: coinInter(
                              vh.textSecondary,
                              8,
                              FontWeight.w400,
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
      ),
    );
  }
}

// ------------------------------------------------------------------- Tab chip

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.label,
    required this.selected,
    required this.dark,
    required this.link,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool dark;
  final Color link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: label,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? link
                : (dark ? vh.bgSurface : _card),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            style: coinInter(
              selected ? Colors.white : vh.textSecondary,
              8.5,
              FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Filter chip

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.active,
    required this.dark,
    required this.link,
    required this.onTap,
  });

  final String label;

  /// True when this filter is set to a value other than its default.
  final bool active;
  final bool dark;
  final Color link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: label,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: active
                ? (dark ? vh.bgSurfaceBlue : _softBlue)
                : (dark ? vh.bgSurface : _card),
            borderRadius: BorderRadius.circular(10),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: coinInter(
                active ? link : vh.textPrimary,
                8,
                FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- Filter sheet

/// Bottom sheet with the Date, Status and Type choices. Apply saves the picks
/// to transactionHistoryProvider; Reset puts back the defaults in the sheet.
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial, required this.onApply});

  final TransactionHistoryState initial;
  final void Function(
    TransactionDateFilter date,
    TransactionStatusFilter status,
    TransactionTab tab,
  ) onApply;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late TransactionDateFilter _date;
  late TransactionStatusFilter _status;
  late TransactionTab _tab;

  @override
  void initState() {
    super.initState();
    _date = widget.initial.date;
    _status = widget.initial.status;
    _tab = widget.initial.tab;
  }

  void _reset() => setState(() {
        _date = TransactionDateFilter.all;
        _status = TransactionStatusFilter.all;
        _tab = TransactionTab.all;
      });

  void _apply() {
    widget.onApply(_date, _status, _tab);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final link = dark ? vh.brandElectric : _linkBlue;
    final optionBg = dark ? vh.bgSurface : _card;
    final softBlue = dark ? vh.bgSurfaceBlue : _softBlue;

    Widget section(String title, List<Widget> options) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 12,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: coinInter(vh.textSecondary, 8.5, FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: options),
          ],
        );

    Widget option(String label, bool selected, VoidCallback onTap) =>
        Semantics(
          container: true,
          button: true,
          selected: selected,
          excludeSemantics: true,
          label: label,
          onTap: onTap,
          child: Material(
            color: selected ? link : optionBg,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: coinInter(
                    selected ? Colors.white : vh.textPrimary,
                    9,
                    FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );

    return SafeArea(
      top: false,
      child: Material(
        color: vh.bgBase,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: dark ? vh.border : const Color(0xFFD5DCEC),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filter Transactions',
                      style: coinInter(vh.textPrimary, 16, FontWeight.w700),
                    ),
                  ),
                  Semantics(
                    container: true,
                    button: true,
                    excludeSemantics: true,
                    label: 'Close',
                    onTap: () => Navigator.of(context).pop(),
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 32,
                        height: 32,
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: vh.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              section('Date', [
                for (final d in TransactionDateFilter.values)
                  option(d.label, _date == d, () => setState(() => _date = d)),
              ]),
              const SizedBox(height: 14),
              section('Status', [
                for (final s in TransactionStatusFilter.values)
                  option(
                    s.label,
                    _status == s,
                    () => setState(() => _status = s),
                  ),
              ]),
              const SizedBox(height: 14),
              section('Type', [
                for (final t in TransactionTab.values)
                  option(
                    t == TransactionTab.all ? 'All' : t.label,
                    _tab == t,
                    () => setState(() => _tab = t),
                  ),
              ]),
              const SizedBox(height: 18),
              SizedBox(
                height: 44,
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Semantics(
                        container: true,
                        button: true,
                        excludeSemantics: true,
                        label: 'Reset filters',
                        onTap: _reset,
                        child: Material(
                          color: softBlue,
                          borderRadius: BorderRadius.circular(14),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _reset,
                            child: Center(
                              child: Text(
                                'Reset',
                                style: coinInter(link, 10, FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: Semantics(
                        container: true,
                        button: true,
                        excludeSemantics: true,
                        label: 'Apply filters',
                        onTap: _apply,
                        child: Material(
                          color: link,
                          borderRadius: BorderRadius.circular(14),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _apply,
                            child: Center(
                              child: Text(
                                'Apply Filters',
                                style: coinInter(
                                  Colors.white,
                                  10,
                                  FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- Transaction row

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.transaction,
    required this.ngn,
    required this.dark,
    required this.link,
    required this.green,
    required this.red,
    required this.purple,
    required this.onTap,
  });

  final WalletTransaction transaction;
  final CurrencyInfo ngn;
  final bool dark;
  final Color link;
  final Color green;
  final Color red;
  final Color purple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final t = transaction;
    final IconData icon;
    final Color bg;
    final Color fg;
    if (t.category == 'Transfer') {
      icon = Icons.send_rounded;
      fg = link;
      bg = dark ? link.withValues(alpha: 0.18) : _softBlue;
    } else if (_isConversion(t)) {
      icon = Icons.swap_horiz_rounded;
      fg = purple;
      bg = dark ? purple.withValues(alpha: 0.2) : _purpleBg;
    } else if (t.category == 'V-Coin') {
      icon = Icons.paid_rounded;
      fg = _amber;
      bg = dark ? _amber.withValues(alpha: 0.16) : _amberBg;
    } else if (t.isCredit) {
      icon = Icons.arrow_downward_rounded;
      fg = green;
      bg = dark ? green.withValues(alpha: 0.16) : _greenBg;
    } else {
      icon = Icons.arrow_upward_rounded;
      fg = red;
      bg = dark ? red.withValues(alpha: 0.16) : _redBg;
    }
    final pending = t.status == 'Pending';
    final statusColor = pending ? _amber : green;
    final amount = _amount(t, ngn);
    final sub = '${_typeLabel(t)} · ${t.subtitle} · ${t.time}';

    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: '${t.title}, $amount, ${t.status}',
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 36,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 18, color: fg),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 1),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        t.title,
                        style: coinInter(vh.textPrimary, 9.5, FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        sub,
                        style: coinInter(
                          vh.textSecondary,
                          7.5,
                          FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const SizedBox(height: 1),
                  Text(
                    amount,
                    style: coinInter(
                      t.isCredit ? green : vh.textPrimary,
                      10,
                      FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.status,
                    style: coinInter(statusColor, 7.5, FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
