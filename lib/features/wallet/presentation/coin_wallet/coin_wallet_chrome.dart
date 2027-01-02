// Shared chrome for the Coin Wallet flow: 21 · Vocalhive Coin Wallet,
// 21a · Buy Coins – Coin Packages, 21b · Coin Categories & Eligibility and
// 23 · Convert Coins to Cash, 23a · Coins to Cash Confirmation,
// 23b · Coins to Cash Success, 24 · Send Coins and
// 24a · Send Coins – Confirm & Authenticate and
// 24b · Coins Sent Successfully, 25 · Send Money – Cash Transfer,
// 25a · Send Money – Confirmation and 25b · Send Money – Success,
// 26 · Currency Converter (same header, bottom nav and coin disc).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../vocalhive/data/home_seed.dart';
import '../../domain/wallet_models.dart';

const _white = Colors.white;
const _amber = Color(0xFFF5A623);
const _yellow = Color(0xFFFFD76B);
const _brown = Color(0xFF6B3F00);
const _red = Color(0xFFF0293A);
const _muted = Color(0xFF8E9AAD);

/// Inter at an exact Figma size, with the variable font's weight axis set.
TextStyle coinInter(Color color, double size, FontWeight weight) => TextStyle(
      fontFamily: VhTypography.family,
      color: color,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: 1.21,
      letterSpacing: 0,
    );

/// 2000 -> "2,000 Coins"
String coinCoins(num value) => '${VhFormat.thousands(value)} Coins';

/// 1881 -> "₦1,881.00"
String coinNaira(num value) {
  final cents = (value * 100).round();
  final rest = (cents % 100).toString().padLeft(2, '0');
  return '₦${VhFormat.thousands(cents ~/ 100)}.$rest';
}

/// 0.95 -> "0.95"
String coinRate(num value) => value.toStringAsFixed(2);

/// 1.0 -> "1"
String coinFeePercent(double value) =>
    value == value.roundToDouble() ? value.round().toString() : '$value';

/// Currency amount with 2 decimals: 125750 -> "₦125,750.00",
/// 33.4125 -> "$33.41".
String coinMoney(CurrencyInfo currency, num value) {
  final cents = (value * 100).round();
  final rest = (cents.abs() % 100).toString().padLeft(2, '0');
  final sign = cents < 0 ? '-' : '';
  return '$sign${currency.symbol}${VhFormat.thousands(cents.abs() ~/ 100)}.$rest';
}

/// Six dots, shown in place of a balance when 28's hide-balance toggle is on.
const String coinDots = '••••••';

/// "₦••••••": the hidden form of an amount in [currency].
String coinHidden(CurrencyInfo currency) => '${currency.symbol}$coinDots';

/// Rate with up to 6 decimals: 0.000675 -> "0.000675",
/// 1481.481481 -> "1,481.481481".
String coinCurrencyRate(num rate) {
  var text = rate.toStringAsFixed(6);
  text = text.replaceFirst(RegExp(r'0+$'), '');
  if (text.endsWith('.')) text = text.substring(0, text.length - 1);
  final parts = text.split('.');
  final whole = VhFormat.thousands(int.parse(parts[0]));
  return parts.length == 1 ? whole : '$whole.${parts[1]}';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Dec 21, 2026 · 11:05"
String coinReceiptDate(DateTime d) {
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '${_months[d.month - 1]} ${d.day}, ${d.year} · $hh:$mm';
}

// ------------------------------------------------------------------- Header

class CoinHeader extends StatelessWidget {
  const CoinHeader({super.key, required this.unread});
  final int unread;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset(
              'assets/images/vocalhive-logo-official.png',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vocalhive',
                    style: coinInter(vh.brandBlue, 20, FontWeight.w700),
                  ),
                  Text(
                    '...unmute the future',
                    style: coinInter(vh.textSecondary, 8.5, FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          Semantics(
            button: true,
            label: 'Search',
            child: InkWell(
              onTap: () => context.push(Routes.search),
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 26,
                height: 42,
                child: Icon(Icons.search, size: 24, color: vh.textPrimary),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Notifications, $unread unread',
            excludeSemantics: true,
            onTap: () => context.push(Routes.notifications),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push(Routes.notifications),
              child: SizedBox(
                width: 32,
                height: 32,
                child: Stack(
                  children: [
                    Positioned(
                      left: 5,
                      top: 5,
                      child: Icon(Icons.notifications, size: 22,
                          color: vh.textPrimary),
                    ),
                    if (unread > 0)
                      Positioned(
                        top: 1,
                        right: 0,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 13),
                          height: 13,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: const BoxDecoration(
                            color: _red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            unread > 9 ? '9+' : '$unread',
                            textScaler: TextScaler.noScaling,
                            style: coinInter(_white, 7.5, FontWeight.w700),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'My profile',
            child: GestureDetector(
              onTap: () => context.push(Routes.profile),
              child: Container(
                width: 38,
                height: 38,
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: _amber,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/profile-ada.jpg',
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => Image.asset(
                      HomeSeed.userAvatar,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) =>
                          ColoredBox(color: vh.bgSurfaceBlue),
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

// ----------------------------------------------------------------- Coin disc

/// Gold VH coin: yellow rim, amber face and optional "VH" label.
class CoinDisc extends StatelessWidget {
  const CoinDisc({
    super.key,
    required this.size,
    required this.inset,
    this.label,
    this.labelSize = 12,
  });
  final double size;
  final double inset;
  final String? label;
  final double labelSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: _yellow, shape: BoxShape.circle),
      child: Container(
        margin: EdgeInsets.all(inset),
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: _amber, shape: BoxShape.circle),
        child: label == null
            ? null
            : Text(label!, style: coinInter(_brown, labelSize, FontWeight.w700)),
      ),
    );
  }
}

// ------------------------------------------------------------- Bottom nav

class CoinBottomNav extends StatelessWidget {
  const CoinBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onCreate,
  });

  /// 0 Home, 1 Discover, 2 Contests, 3 More.
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      decoration: BoxDecoration(
        color: vh.bgBase,
        border: Border(top: BorderSide(color: vh.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 80,
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  active: currentIndex == 0,
                  onTap: () => onTap(0),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.search,
                  label: 'Discover',
                  active: currentIndex == 1,
                  onTap: () => onTap(1),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Semantics(
                      button: true,
                      label: 'Create',
                      child: Material(
                        color: vh.brandBlue,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: onCreate,
                          child: const SizedBox(
                            width: 48,
                            height: 48,
                            child: Icon(Icons.add, color: _white, size: 24),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.emoji_events,
                  label: 'Contests',
                  active: currentIndex == 2,
                  onTap: () => onTap(2),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.menu,
                  label: 'More',
                  active: currentIndex == 3,
                  onTap: () => onTap(3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final color = active ? vh.brandBlue : _muted;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 80,
          child: Column(
            children: [
              const SizedBox(height: 14),
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: coinInter(
                  color,
                  9,
                  active ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keeps only digits in a coin amount field and adds thousand separators.
class CoinAmountFormatter extends TextInputFormatter {
  const CoinAmountFormatter();

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }
    if (digits.length > 12) return oldValue;
    final text = VhFormat.thousands(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Field decoration with no outline, for fields inside their own box.
InputDecoration coinPlainField({
  String? hintText,
  TextStyle? hintStyle,
  String? counterText,
}) =>
    InputDecoration(
      isCollapsed: true,
      filled: false,
      counterText: counterText,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      hintText: hintText,
      hintStyle: hintStyle,
      contentPadding: EdgeInsets.zero,
    );
