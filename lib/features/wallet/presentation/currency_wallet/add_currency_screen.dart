// 27a · Add Currency — Figma frame 49:6803 (screen 390 x 844).
// A bottom sheet over 27 · Multi-Currency Wallet. The four supported
// currencies already hold a demo wallet, so "Add" tells the user that the
// wallet exists. GHS is listed as not available yet.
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

const _white = Colors.white;
const _handle = Color(0xFFD5DCEC);
const _gold = Color(0xFFFFD76A);
const _noteBg = Color(0xFFFFF4E0);
const _noteText = Color(0xFF8A5A00);
const _linkBlue = Color(0xFF1558E8);

/// GHS is shown on 27a but is not in [WalletSeed.currencies] yet.
const _ghs = CurrencyInfo(
  code: 'GHS',
  name: 'Ghanaian Cedi',
  symbol: '₵',
  colorValue: 0xFFF0293A,
  rateToUsd: 0,
);

/// Service line for each row on 27a.
const _services = <String, String>{
  'NGN': 'Funding · Withdrawal · Transfer · Convert',
  'USD': 'Funding · Transfer · Convert',
  'GBP': 'Transfer · Convert only',
  'EUR': 'Convert only',
};

class AddCurrencyScreen extends ConsumerWidget {
  const AddCurrencyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void close() => context.go(Routes.multiCurrencyWallet);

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
          child: SizedBox.expand(
            child: Stack(
              children: [
                // Header of the screen behind, dimmed under the backdrop.
                Positioned(
                  top: 7,
                  left: 16,
                  right: 16,
                  child: IgnorePointer(
                    child: ExcludeSemantics(child: CoinHeader(unread: unread)),
                  ),
                ),
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: close,
                    child: const ColoredBox(
                      color: Color.fromRGBO(11, 31, 75, 0.82),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final height = constraints.maxHeight < 564
                        ? constraints.maxHeight
                        : 564.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _AddCurrencySheet(
                          height: height,
                          onClose: close,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddCurrencySheet extends StatelessWidget {
  const _AddCurrencySheet({required this.height, required this.onClose});

  /// Visible sheet height. Keeps the snackbar above the sheet.
  final double height;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final noteColor = dark ? _gold : _noteText;
    final link = dark ? vh.brandElectric : _linkBlue;
    final rows = [
      for (final c in WalletSeed.currencies) (c, _services[c.code] ?? '', true),
      (_ghs, 'Not available yet', false),
    ];

    void add(CurrencyInfo c) {
      // The sheet covers the default snackbar spot, so float the message
      // just above the sheet.
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, height + 8),
          content: Text('${c.name} wallet is already added.'),
        ),
      );
    }

    return Material(
      color: vh.bgBase,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: dark ? vh.border : _handle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Add Currency Wallet',
                            style: coinInter(
                              vh.textPrimary,
                              16,
                              FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Choose a currency to add to your wallet.',
                            style: coinInter(
                              vh.textSecondary,
                              8.5,
                              FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: 'Close',
                    child: InkWell(
                      onTap: onClose,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: 8,
                          right: 2,
                          bottom: 10,
                        ),
                        child: Transform.translate(
                          offset: const Offset(0, -2),
                          child: Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: vh.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _CurrencyRow(
                  currency: rows[i].$1,
                  services: rows[i].$2,
                  available: rows[i].$3,
                  link: link,
                  onAdd: () => add(rows[i].$1),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                height: 44,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: dark ? _gold.withValues(alpha: 0.16) : _noteBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 14,
                      top: 11,
                      width: 170,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Service availability varies by currency.',
                          style: coinInter(noteColor, 8, FontWeight.w600),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 14,
                      top: 12,
                      width: 138,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Set by payment partners',
                          style: coinInter(noteColor, 7.5, FontWeight.w400),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: _SheetButton(
                      label: 'Cancel',
                      background:
                          dark ? vh.bgSurface : const Color(0xFFF4F7FD),
                      foreground:
                          dark ? vh.textPrimary : const Color(0xFF0B1F4B),
                      onTap: onClose,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SheetButton(
                      label: 'Done',
                      background: vh.brandBlue,
                      foreground: _white,
                      onTap: onClose,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- Row

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow({
    required this.currency,
    required this.services,
    required this.available,
    required this.link,
    required this.onAdd,
  });

  final CurrencyInfo currency;
  final String services;
  final bool available;
  final Color link;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final text = coinInter(vh.textSecondary, 7.5, FontWeight.w400);
    final content = SizedBox(
      height: 58,
      child: Stack(
        children: [
          Positioned(
            left: 10,
            top: 14,
            child: Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Color(currency.colorValue),
                shape: BoxShape.circle,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  currency.symbol,
                  style: coinInter(_white, 12, FontWeight.w700),
                ),
              ),
            ),
          ),
          Positioned(
            left: 52,
            top: 9,
            width: 28,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                currency.code,
                style: coinInter(vh.textPrimary, 9.5, FontWeight.w700),
              ),
            ),
          ),
          Positioned(
            left: 84,
            top: 11,
            right: available ? 74 : 12,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                currency.name,
                style: coinInter(vh.textSecondary, 8, FontWeight.w400),
              ),
            ),
          ),
          Positioned(
            left: 52,
            top: 27,
            right: available ? 74 : 12,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(services, style: text),
            ),
          ),
          if (available)
            Positioned(
              right: 12,
              top: 16,
              child: Container(
                width: 54,
                height: 26,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: vh.bgSurfaceBlue,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Add',
                    style: coinInter(link, 8.5, FontWeight.w600),
                  ),
                ),
              ),
            )
          else
            Positioned(
              right: 12,
              top: 22,
              width: 68,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  'Soon',
                  style: coinInter(vh.textSecondary, 7.5, FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
    if (!available) {
      return Container(
        height: 58,
        decoration: BoxDecoration(
          color: vh.bgSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: vh.border),
        ),
        child: content,
      );
    }
    // The whole row is the tap target, so the small pill is easy to hit.
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: 'Add ${currency.name}',
      onTap: onAdd,
      child: Material(
        color: vh.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: vh.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onAdd, child: content),
      ),
    );
  }
}

// ---------------------------------------------------------------- Buttons

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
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
          child: SizedBox(
            height: 46,
            width: double.infinity,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: coinInter(foreground, 10, FontWeight.w600),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
