// 31a · Transaction Details — Figma frame 49:7900 (screen 390 x 844).
// The transaction comes from transactionDetailIdProvider + the wallet history.
// Back goes to 31 · Transaction History. Download Receipt, Share Receipt and
// Share are not built yet, so they show a snackbar.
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
const _cardBorder = Color(0xFFE3E9F5);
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

bool _isConversion(WalletTransaction t) =>
    t.category == 'Convert' ||
    (t.category == 'V-Coin' && t.title.startsWith('Converted'));

/// "VH-TXN-8842010" style id, stable for the same transaction id.
int _seedOf(String id) {
  var h = 17;
  for (final r in id.codeUnits) {
    h = (h * 31 + r) & 0x7fffffff;
  }
  return h;
}

String _txnId(WalletTransaction t) =>
    'VH-TXN-${1000000 + _seedOf(t.id) % 9000000}';

/// The stored payment reference, or a stable "VH-REF-######" code.
String _reference(WalletTransaction t) => t.reference.isNotEmpty
    ? t.reference
    : 'VH-REF-${100000 + _seedOf('ref:${t.id}') % 900000}';

/// "+₦50,000.00", "-₦2,000.00" or "+10,000 Coins".
String _signedAmount(WalletTransaction t, CurrencyInfo ngn) {
  final sign = t.isCredit ? '+' : '-';
  if (t.category == 'V-Coin') return '$sign${coinCoins(t.amount)}';
  return '$sign${coinMoney(ngn, t.amount)}';
}

/// "₦50,000.00" or "10,000 Coins".
String _plainAmount(WalletTransaction t, CurrencyInfo ngn) =>
    t.category == 'V-Coin'
        ? coinCoins(t.amount)
        : coinMoney(ngn, t.amount);

String _kind(WalletTransaction t) {
  if (_isConversion(t) || t.title == 'Coins to Cash') return 'Conversion';
  if (t.category == 'Transfer') return 'Transfer';
  if (t.title == 'Withdrawal') return 'Withdrawal';
  if (t.category == 'Bills') return 'Bill payment';
  if (t.title.startsWith('Purchase')) return 'Purchase';
  if (t.title.startsWith('Gift')) return 'Gift';
  if (t.title.startsWith('Contest')) return 'Contest reward';
  return t.isCredit ? 'Funding' : 'Payment';
}

/// "Cash Wallet · Funding" or "Coin Wallet · Conversion".
String _typeText(WalletTransaction t) =>
    '${t.category == 'V-Coin' ? 'Coin Wallet' : 'Cash Wallet'} · ${_kind(t)}';

class TransactionDetailsScreen extends ConsumerWidget {
  const TransactionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wallet = ref.watch(walletControllerProvider);
    final id = ref.watch(transactionDetailIdProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    final ngn = WalletSeed.currencies.first;
    final link = dark ? vh.brandElectric : _linkBlue;
    final green = dark ? _greenDark : _green;
    final red = dark ? vh.liveRed : _red;
    final purple = dark ? _purpleDark : _purple;
    final cardColor = dark ? vh.bgSurface : _card;
    final borderColor = dark ? vh.border : _cardBorder;

    WalletTransaction? tx;
    for (final t in wallet.transactions) {
      if (t.id == id) {
        tx = t;
        break;
      }
    }

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void back() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.walletHistory);
      }
    }

    void message(String text) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

    if (tx == null) {
      // Nothing picked (or the row is gone): go back to 31 · History.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.walletHistory);
      });
      return Scaffold(
        backgroundColor: vh.bgBase,
        body: const SizedBox.expand(),
      );
    }

    final t = tx;
    final pending = t.status == 'Pending';
    final statusColor = pending ? _amber : green;
    final chipBg = pending
        ? (dark ? _amber.withValues(alpha: 0.16) : _amberBg)
        : (dark ? green.withValues(alpha: 0.16) : _greenBg);
    final walletName =
        t.category == 'V-Coin' ? 'Vocalhive V-Coin Wallet' : 'Vocalhive NGN Wallet';
    final conversion = _isConversion(t) || t.title == 'Coins to Cash';
    // Coins bought with cash: the NGN wallet pays and the coin wallet receives.
    final buyingCoins = t.category == 'V-Coin' &&
        t.isCredit &&
        t.title.startsWith('Converted to');
    final String sender;
    if (t.isCredit) {
      sender = buyingCoins ? 'Vocalhive NGN Wallet' : t.subtitle;
    } else {
      sender = walletName;
    }
    final String recipient;
    if (t.isCredit) {
      recipient = walletName;
    } else if (t.title.startsWith('Purchase')) {
      recipient = 'Vocalhive V-Coin Wallet';
    } else if (t.category == 'Convert' && t.title.startsWith('Converted to ')) {
      recipient = '${t.title.substring('Converted to '.length)} wallet';
    } else {
      final raw = t.subtitle;
      recipient = raw.startsWith('To ') ? raw.substring(3) : raw;
    }

    final icon = t.category == 'Transfer'
        ? Icons.send_rounded
        : conversion
            ? Icons.swap_horiz_rounded
            : t.category == 'V-Coin'
                ? Icons.paid_rounded
                : t.isCredit
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded;
    final iconColor = t.category == 'Transfer'
        ? link
        : conversion
            ? purple
            : t.category == 'V-Coin'
                ? _amber
                : t.isCredit
                    ? green
                    : red;
    final iconBg = t.category == 'Transfer'
        ? (dark ? link.withValues(alpha: 0.18) : _softBlue)
        : conversion
            ? (dark ? purple.withValues(alpha: 0.2) : _purpleBg)
            : t.category == 'V-Coin'
                ? (dark ? _amber.withValues(alpha: 0.16) : _amberBg)
                : t.isCredit
                    ? (dark ? green.withValues(alpha: 0.16) : _greenBg)
                    : (dark ? red.withValues(alpha: 0.16) : _redBg);

    final rows = <_DetailRow>[
      _DetailRow('Transaction ID', _txnId(t)),
      _DetailRow('Transaction Type', _typeText(t)),
      _DetailRow('Amount', _plainAmount(t, ngn), bold: true),
      _DetailRow('Currency', t.category == 'V-Coin' ? 'V-Coins' : 'NGN'),
      const _DetailRow('Exchange Rate', 'Not applicable', muted: true),
      _DetailRow('Fee', coinMoney(ngn, 0)),
      _DetailRow('Sender', sender),
      _DetailRow('Recipient', recipient),
      _DetailRow('Date', t.time),
      _DetailRow('Status', t.status, bold: true, color: statusColor),
      _DetailRow('Reference', _reference(t)),
    ];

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
              // Back button, title and Share link (Figma y78, height 32).
              px(
                SizedBox(
                  height: 32,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        width: 32,
                        height: 32,
                        child: Semantics(
                          container: true,
                          button: true,
                          excludeSemantics: true,
                          label: 'Back',
                          onTap: back,
                          child: Material(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(10),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: back,
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 14,
                                color: vh.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 42,
                        top: 4,
                        right: 60,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Transaction Details',
                            style: coinInter(
                              vh.textPrimary,
                              16,
                              FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: Semantics(
                          container: true,
                          button: true,
                          excludeSemantics: true,
                          label: 'Share',
                          onTap: () =>
                              message('Receipt sharing is coming soon.'),
                          child: InkWell(
                            onTap: () =>
                                message('Receipt sharing is coming soon.'),
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Center(
                                child: Text(
                                  'Share',
                                  style: coinInter(link, 9, FontWeight.w600),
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
              const SizedBox(height: 12),
              // Hero card (Figma y122, 358 x 112).
              px(
                Container(
                  height: 112,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 18,
                        top: 22,
                        child: Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: iconBg,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, size: 20, color: iconColor),
                        ),
                      ),
                      Positioned(
                        left: 78,
                        top: 17,
                        width: 96,
                        height: 15,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            t.title,
                            style: coinInter(
                              vh.textPrimary,
                              12,
                              FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 78,
                        top: 40,
                        child: Container(
                          height: 20,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: chipBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            t.status,
                            style: coinInter(
                              statusColor,
                              7.5,
                              FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 174,
                        right: 16,
                        top: 10,
                        height: 24,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              _signedAmount(t, ngn),
                              style: coinInter(
                                t.isCredit ? green : vh.textPrimary,
                                20,
                                FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 174,
                        right: 16,
                        top: 38,
                        height: 10,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              t.category == 'V-Coin' ? 'V-Coins' : 'NGN',
                              style: coinInter(
                                vh.textSecondary,
                                8,
                                FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Detail card (Figma y248, 358 x 268): 11 rows, pitch 24.
              px(
                Container(
                  height: 268,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < rows.length; i++) ...[
                        if (i > 0) const SizedBox(height: 14),
                        _DetailRowView(row: rows[i]),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Download Receipt and Share Receipt (Figma y532, 173 x 44).
              px(
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          label: 'Download Receipt',
                          icon: Icons.download_rounded,
                          background: link,
                          foreground: Colors.white,
                          onTap: () =>
                              message('Receipt download is coming soon.'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionButton(
                          label: 'Share Receipt',
                          icon: Icons.share_rounded,
                          background: dark ? vh.bgSurfaceBlue : _softBlue,
                          foreground: link,
                          onTap: () =>
                              message('Receipt sharing is coming soon.'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Help card (Figma y592, 358 x 56).
              px(
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 12,
                        top: 20,
                        child: Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: vh.textSecondary,
                        ),
                      ),
                      Positioned(
                        left: 36,
                        top: 10,
                        right: 12,
                        height: 10,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Something wrong with this transaction?',
                            style: coinInter(
                              vh.textPrimary,
                              8.5,
                              FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 36,
                        top: 25,
                        right: 12,
                        height: 9,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Contact Vocalhive Support with your reference.',
                            style: coinInter(
                              vh.textSecondary,
                              7.5,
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

// ----------------------------------------------------------------- Detail row

class _DetailRow {
  const _DetailRow(
    this.label,
    this.value, {
    this.bold = false,
    this.muted = false,
    this.color,
  });

  final String label;
  final String value;
  final bool bold;
  final bool muted;
  final Color? color;
}

class _DetailRowView extends StatelessWidget {
  const _DetailRowView({required this.row});

  final _DetailRow row;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final weight = row.bold
        ? FontWeight.w700
        : row.muted
            ? FontWeight.w400
            : FontWeight.w600;
    final color = row.muted ? vh.textSecondary : (row.color ?? vh.textPrimary);
    return SizedBox(
      height: 10,
      child: Row(
        children: [
          SizedBox(
            width: 98,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                row.label,
                style: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                row.value,
                style: coinInter(color, 8.5, weight),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- Action button

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: label,
      onTap: onTap,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: foreground),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: coinInter(foreground, 9.5, FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
