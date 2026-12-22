import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../domain/entities/wallet_models.dart';

/// Short SnackBar message for actions without a built screen.
void showWalletInfo(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Loads async wallet data and shows a spinner or a retry message.
///
/// [builder] receives the loaded data and a `reload` callback. Call `reload`
/// after a transfer or purchase to show the new balances.
class WalletLoader<T> extends StatefulWidget {
  const WalletLoader({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, VoidCallback reload)
      builder;

  @override
  State<WalletLoader<T>> createState() => _WalletLoaderState<T>();
}

class _WalletLoaderState<T> extends State<WalletLoader<T>> {
  late Future<T> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  void _reload() {
    setState(() {
      _future = widget.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const WalletShell(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 120),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.blue),
                ),
              ),
            ],
          );
        }

        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is ApiException
              ? error.message
              : 'Could not load wallet data. Check your connection and try again.';
          return WalletShell(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 0),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 42,
                      color: AppColors.hint,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.body,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Try Again',
                      expand: false,
                      onPressed: _reload,
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        return widget.builder(context, snapshot.data as T, _reload);
      },
    );
  }
}

/// Shared layout for the wallet frames: top bar, scroll body and bottom nav.
class WalletShell extends StatelessWidget {
  const WalletShell({super.key, required this.children, this.onSearch});

  final List<Widget> children;
  final VoidCallback? onSearch;

  void _openMoreSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.mail_outline_rounded,
                  color: AppColors.blue,
                ),
                title: const Text('Messages'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.messages);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.people_outline_rounded,
                  color: AppColors.blue,
                ),
                title: const Text('Following'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.following);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.music_note_rounded,
                  color: AppColors.blue,
                ),
                title: const Text('Music'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.music);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: AppColors.blue,
                ),
                title: const Text('Wallet'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.wallet);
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 10, bottom: 24),
                children: [
                  _WalletHeader(
                    onSearch: onSearch ??
                        () => showWalletInfo(
                              context,
                              'Search is not connected yet.',
                            ),
                    onBell: () => context.push(AppRoutes.messages),
                    onAvatar: () => context.push(AppRoutes.music),
                  ),
                  ...children,
                ],
              ),
            ),
            AppBottomNav(
              activeIndex: 4,
              onHome: () => context.go(AppRoutes.home),
              onDiscover: () => context.go(AppRoutes.home),
              onCreate: () => context.push(AppRoutes.createPost),
              onContests: () =>
                  showWalletInfo(context, 'Contests are not built yet.'),
              onMore: () => _openMoreSheet(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletHeader extends StatelessWidget {
  const _WalletHeader({
    required this.onSearch,
    required this.onBell,
    required this.onAvatar,
  });

  final VoidCallback onSearch;
  final VoidCallback onBell;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.blueSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const AppLogo(size: 32),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vocalhive',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.blue,
                    height: 1.1,
                  ),
                ),
                Text(
                  '…unmute the future',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.hint,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          AppCircleIconButton(
            icon: Icons.search_rounded,
            background: Colors.white,
            size: 34,
            onTap: onSearch,
          ),
          const SizedBox(width: 8),
          AppCircleIconButton(
            icon: Icons.notifications_rounded,
            background: Colors.white,
            size: 34,
            badgeCount: '4',
            onTap: onBell,
          ),
          const SizedBox(width: 10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAvatar,
            child: const AppAvatar(
              size: 36,
              initials: 'AV',
              ringColor: AppColors.warmRing,
              ringWidth: 2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Page title and subtitle under the top bar.
class WalletPageTitle extends StatelessWidget {
  const WalletPageTitle({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: AppColors.body,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

/// Colourful action tile used on My Wallet and Vocalhive Coins.
class WalletActionTile extends StatelessWidget {
  const WalletActionTile({
    super.key,
    required this.label,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 20, color: Colors.white),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Soft blue pill button, the second action next to `AppButton`.
class WalletSoftButton extends StatelessWidget {
  const WalletSoftButton({
    super.key,
    required this.label,
    required this.onTap,
    this.height = 54,
  });

  final String label;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.blueSoft,
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.blue,
          ),
        ),
      ),
    );
  }
}

/// Amber pill button used inside dark cards.
class WalletAmberButton extends StatelessWidget {
  const WalletAmberButton({
    super.key,
    required this.label,
    required this.onTap,
    this.textColor = AppColors.ink,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
  });

  final String label;
  final VoidCallback onTap;
  final Color textColor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.amber,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            color: textColor,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}

/// Gold Vocalhive Coin badge.
class WalletCoinBadge extends StatelessWidget {
  const WalletCoinBadge({
    super.key,
    this.size = 34,
    this.label = 'VH',
  });

  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFD75E), Color(0xFFF5A614)],
        ),
        border: Border.all(color: const Color(0xFFFFE9A8), width: 2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF5A614).withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: size * 0.3,
          fontWeight: FontWeight.w900,
          color: const Color(0xFF7A4A00),
          height: 1,
        ),
      ),
    );
  }
}

/// Balance stat used in "Wallet Breakdown" on My Wallet.
class WalletBalanceStat extends StatelessWidget {
  const WalletBalanceStat({
    super.key,
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 8, color: AppColors.body),
          ),
        ],
      ),
    );
  }
}

/// Transaction / activity row used on the wallet screens.
class WalletTransactionRow extends StatelessWidget {
  const WalletTransactionRow({super.key, required this.transaction});

  final WalletTransaction transaction;

  IconData get _icon => switch (transaction.kind) {
        WalletTransactionKind.giftReceived => Icons.card_giftcard_rounded,
        WalletTransactionKind.contestPrize => Icons.emoji_events_rounded,
        WalletTransactionKind.coinPurchase => Icons.paid_rounded,
        WalletTransactionKind.cashAdded => Icons.arrow_downward_rounded,
        WalletTransactionKind.withdrawal => Icons.arrow_upward_rounded,
        WalletTransactionKind.coinsEarned => Icons.emoji_events_rounded,
        WalletTransactionKind.coinsSent => Icons.send_rounded,
        WalletTransactionKind.cashToCoins => Icons.swap_horiz_rounded,
      };

  Color get _iconColor => switch (transaction.kind) {
        WalletTransactionKind.giftReceived => AppColors.green,
        WalletTransactionKind.contestPrize => AppColors.purple,
        WalletTransactionKind.coinPurchase => AppColors.orange,
        WalletTransactionKind.cashAdded => AppColors.green,
        WalletTransactionKind.withdrawal => AppColors.danger,
        WalletTransactionKind.coinsEarned => AppColors.green,
        WalletTransactionKind.coinsSent => AppColors.purple,
        WalletTransactionKind.cashToCoins => AppColors.blue,
      };

  Color get _iconBackground => switch (transaction.kind) {
        WalletTransactionKind.giftReceived => AppColors.greenSoft,
        WalletTransactionKind.contestPrize => AppColors.blueSoft,
        WalletTransactionKind.coinPurchase => AppColors.orangeSoft,
        WalletTransactionKind.cashAdded => AppColors.greenSoft,
        WalletTransactionKind.withdrawal => AppColors.redSoft,
        WalletTransactionKind.coinsEarned => AppColors.greenSoft,
        WalletTransactionKind.coinsSent => AppColors.blueSoft,
        WalletTransactionKind.cashToCoins => AppColors.blueSoft,
      };

  Color get _amountColor => switch (transaction.tone) {
        WalletAmountTone.positive => AppColors.green,
        WalletAmountTone.negative => AppColors.danger,
        WalletAmountTone.neutral => AppColors.ink,
        WalletAmountTone.coin => AppColors.orange,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(_icon, size: 17, color: _iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  transaction.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8.5,
                    color: AppColors.hint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                transaction.amountText,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: _amountColor,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                transaction.status,
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w600,
                  color: transaction.tone == WalletAmountTone.positive
                      ? AppColors.green
                      : transaction.tone == WalletAmountTone.negative
                          ? AppColors.danger
                          : AppColors.body,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
