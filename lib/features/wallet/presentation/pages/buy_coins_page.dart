import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_format.dart';
import '../../domain/entities/wallet_models.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../widgets/wallet_widgets.dart';

/// Figma frame "Buy Coins" (node 49:4802).
class BuyCoinsPage extends StatelessWidget {
  const BuyCoinsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return WalletLoader<({CoinStore store, WalletSummary summary})>(
      load: () async {
        final repo = sl<WalletRepository>();
        final summary = await repo.getSummary();
        final store = await repo.getCoinStore();
        return (store: store, summary: summary);
      },
      builder: (context, data, reload) => _BuyCoinsView(
        store: data.store,
        summary: data.summary,
        onReload: reload,
      ),
    );
  }
}

class _BuyCoinsView extends StatefulWidget {
  const _BuyCoinsView({
    required this.store,
    required this.summary,
    required this.onReload,
  });

  final CoinStore store;
  final WalletSummary summary;
  final VoidCallback onReload;

  @override
  State<_BuyCoinsView> createState() => _BuyCoinsViewState();
}

class _BuyCoinsViewState extends State<_BuyCoinsView> {
  int _packageIndex = 0;
  String? _methodId;
  bool _isPaying = false;

  @override
  void initState() {
    super.initState();
    final packages = widget.store.packages;
    final popularIndex = packages.indexWhere((item) => item.popular);
    _packageIndex = popularIndex >= 0
        ? popularIndex
        : (packages.isNotEmpty ? 0 : -1);
    final methods = widget.store.paymentMethods;
    _methodId = methods.isNotEmpty ? methods.first.id : null;
  }

  Future<void> _buy(CoinPackage package) async {
    if (_isPaying) return;
    final methodId = _methodId;
    if (methodId == null) {
      showWalletInfo(context, 'Choose a payment method.');
      return;
    }

    setState(() => _isPaying = true);
    try {
      final result = await sl<WalletRepository>().purchaseCoins(
        packageId: package.id,
        paymentMethodId: methodId,
      );
      if (!mounted) return;
      showWalletInfo(
        context,
        'Purchase successful. '
        '${formatGrouped(result.coinsAdded)} coins added.',
      );
      widget.onReload();
    } on ApiException catch (error) {
      if (!mounted) return;
      showWalletInfo(context, error.message);
    } catch (_) {
      if (!mounted) return;
      showWalletInfo(context, 'Could not complete the purchase. Try again.');
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final summary = widget.summary;
    final packages = store.packages;
    final methods = store.paymentMethods;
    final selectedPackage =
        _packageIndex >= 0 && _packageIndex < packages.length
            ? packages[_packageIndex]
            : null;

    return WalletShell(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WalletPageTitle(
                title: 'Buy Coins',
                subtitle: 'Top up your coin balance instantly.',
              ),
              const SizedBox(height: 12),
              const _BuyHeroCard(),
              const SizedBox(height: 10),
              _BalanceStrip(summary: summary),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Coin Packages',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  Text(
                    'Bonus +${store.bonusPercent}% today',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (packages.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No coin packages are available right now.',
                      style: TextStyle(fontSize: 11, color: AppColors.hint),
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 160,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount: packages.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, index) => _PackageCard(
                      package: packages[index],
                      selected: index == _packageIndex,
                      onTap: () => setState(() => _packageIndex = index),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              const _SecureBanner(),
              const SizedBox(height: 14),
              const Text(
                'Select Payment Method',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.7,
                children: [
                  for (final method in methods)
                    _PaymentChip(
                      method: method,
                      selected: method.id == _methodId,
                      onTap: () => setState(() => _methodId = method.id),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.mist,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Instant Top-Up · 100% Secure · 24/7 Support',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.hint,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _ProceedButton(
                price: selectedPackage?.priceLabel ?? '₦0',
                isLoading: _isPaying,
                onTap: selectedPackage == null
                    ? null
                    : () => _buy(selectedPackage),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BuyHeroCard extends StatelessWidget {
  const _BuyHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B72FF), AppColors.blue, Color(0xFF0B3BB5)],
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Buy Vocalhive Coins',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Power your creativity. Unlock more features!',
                  style: TextStyle(fontSize: 9, color: Colors.white70),
                ),
              ],
            ),
          ),
          SizedBox(width: 10),
          WalletCoinBadge(size: 46, label: 'VH'),
        ],
      ),
    );
  }
}

class _BalanceStrip extends StatelessWidget {
  const _BalanceStrip({required this.summary});

  final WalletSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Current Balance',
                  style: TextStyle(fontSize: 8.5, color: AppColors.body),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.paid_rounded,
                      size: 16,
                      color: AppColors.amber,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${summary.coinBalanceText} Coins',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(width: 1, height: 30, color: AppColors.border),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Special Bonus',
                  style: TextStyle(fontSize: 8.5, color: AppColors.body),
                ),
                SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      '+10%',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.orange,
                      ),
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'on all packages',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8,
                          color: AppColors.body,
                        ),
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

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.package,
    required this.selected,
    required this.onTap,
  });

  final CoinPackage package;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 82,
        padding: const EdgeInsets.fromLTRB(7, 6, 7, 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF9EE) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.orange : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            if (package.popular)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.amber,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Popular',
                  style: TextStyle(
                    fontSize: 6.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              )
            else
              const SizedBox(height: 11),
            const SizedBox(height: 6),
            const Icon(
              Icons.paid_rounded,
              size: 30,
              color: AppColors.amber,
            ),
            const SizedBox(height: 4),
            Text(
              package.coinsLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              package.priceLabel,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const Spacer(),
            Container(
              height: 24,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: selected ? AppColors.blue : AppColors.blueSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Buy Now',
                style: TextStyle(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.blue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecureBanner extends StatelessWidget {
  const _SecureBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF0B1F4B), Color(0xFF1558E8)],
        ),
      ),
      child: const Row(
        children: [
          Icon(Icons.verified_user_rounded, size: 22, color: Colors.white),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Secure Payment Gateway',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Your transactions are safe and secure with us.',
                  style: TextStyle(fontSize: 8.5, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentChip extends StatelessWidget {
  const _PaymentChip({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.blueSoft : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.blue : AppColors.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(left: 2),
              decoration: BoxDecoration(
                color: Color(method.colorValue),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                method.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.blue : AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProceedButton extends StatelessWidget {
  const _ProceedButton({
    required this.price,
    required this.onTap,
    this.isLoading = false,
  });

  final String price;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isLoading ? null : onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [AppColors.orange, AppColors.amber],
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.lock_rounded, size: 17, color: AppColors.ink),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isLoading ? 'Processing...' : 'Proceed to Pay $price',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
            if (isLoading)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.ink,
                ),
              )
            else
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.ink,
              ),
          ],
        ),
      ),
    );
  }
}
