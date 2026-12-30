// DJ Academy — frames S68-S74 (page Mixhive 155:40914).
// S68 DJ Academy, S69 Course Discovery, S70 Course Details, S71 My Learning,
// S72 Lesson Player, S73 Lesson Quiz, S74 Certificate.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_misc.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../data/mixhive_seed.dart';
import '../providers/mixhive_controllers.dart';

class MixhiveAcademyScreen extends ConsumerWidget {
  const MixhiveAcademyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final quiz = ref.watch(quizControllerProvider);
    final controller = ref.read(quizControllerProvider.notifier);
    final total = MixhiveSeed.quizQuestions.length;

    return Scaffold(
      appBar: const VhTopBar(title: 'DJ Academy', subtitle: 'S68-S74 · Courses, lessons, quiz, certificate'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('S69 · Course Discovery', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          for (final c in MixhiveSeed.courses)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VhCard(
                radius: 16,
                onTap: () => context.push('/mixhive/screen/S70'),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(colors: c.enrolled ? vh.groupBlue : vh.groupOrange),
                      ),
                      child: Icon(Icons.school_outlined, color: vh.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('S70 · ${c.title}', style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text('${c.level} · ${c.lessons} lessons · ${c.minutes} min', style: VhTypography.caption(vh.textSecondary)),
                          if (c.enrolled) ...[
                            const SizedBox(height: 6),
                            const VhProgress(value: 0.4),
                          ],
                        ],
                      ),
                    ),
                    if (c.enrolled)
                      Text('S71 · 40%', style: VhTypography.caption(vh.brandBlue))
                    else
                      Icon(Icons.chevron_right, color: vh.textMuted),
                  ],
                ),
              ),
            ),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'My Learning', subtitle: 'S71 · enrolled courses', icon: Icons.play_lesson_outlined, onTap: () => context.push('/mixhive/screen/S72')),
                VhListTile(title: 'Certificate', subtitle: 'S74 · pass the quiz to unlock', icon: Icons.workspace_premium_outlined, onTap: () => context.push('/mixhive/screen/S74')),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('S73 · Lesson Quiz', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          if (quiz.finished)
            VhCard(
              radius: 18,
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: (quiz.certificate ? vh.successGreen : vh.brandOrange).withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      quiz.certificate ? Icons.workspace_premium : Icons.school_outlined,
                      color: quiz.certificate ? vh.successGreen : vh.brandOrange,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('Quiz complete', style: VhTypography.h2(vh.textPrimary)),
                  const SizedBox(height: 4),
                  Text(
                    'Score: ${quiz.correct} / $total',
                    style: VhTypography.title(vh.brandBlue),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    quiz.certificate
                        ? 'S74 · Certificate unlocked. You passed the quiz.'
                        : 'Pass mark is ${(total / 2).ceil()} / $total. Try again to unlock the certificate.',
                    textAlign: TextAlign.center,
                    style: VhTypography.body(vh.textSecondary),
                  ),
                  const SizedBox(height: 14),
                  VhPrimaryButton(label: 'Retake quiz', onPressed: controller.restart),
                ],
              ),
            )
          else
            VhCard(
              radius: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Question ${quiz.index + 1} of $total', style: VhTypography.caption(vh.textSecondary)),
                  const SizedBox(height: 6),
                  Text(MixhiveSeed.quizQuestions[quiz.index].$1, style: VhTypography.cardTitle(vh.textPrimary)),
                  const SizedBox(height: 10),
                  for (var i = 0; i < MixhiveSeed.quizQuestions[quiz.index].$2.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: VhCard(
                        radius: 14,
                        padding: const EdgeInsets.all(12),
                        onTap: () => controller.select(i),
                        child: Row(
                          children: [
                            Icon(
                              quiz.selected == i ? Icons.radio_button_checked : Icons.radio_button_off,
                              color: quiz.selected == i ? vh.brandBlue : vh.textMuted,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(MixhiveSeed.quizQuestions[quiz.index].$2[i], style: VhTypography.body(vh.textPrimary))),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 6),
                  VhPrimaryButton(
                    label: 'Next question',
                    onPressed: quiz.selected == null ? null : controller.next,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          VhSecondaryButton(
            label: 'Back to Mixhive',
            onPressed: () => context.go(Routes.mixhiveHome),
          ),
        ],
      ),
    );
  }
}

class MixhiveMarketplaceScreen extends ConsumerWidget {
  const MixhiveMarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final cart = ref.watch(cartControllerProvider);
    final controller = ref.read(cartControllerProvider.notifier);
    final formatter = _naira;

    return Scaffold(
      appBar: const VhTopBar(title: 'Equipment Marketplace', subtitle: 'S75-S81 · Gear, cart & checkout'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('S76 · Equipment Listings', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          for (final p in MixhiveSeed.products)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VhCard(
                radius: 16,
                padding: const EdgeInsets.all(12),
                onTap: () => context.push('/mixhive/screen/S77'),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(colors: vh.groupNavy),
                      ),
                      child: Icon(Icons.speaker_group_outlined, color: vh.white, size: 24),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text('${p.category} · ${p.seller} · ★ ${p.rating}', style: VhTypography.caption(vh.textSecondary)),
                          Text(formatter(p.price), style: VhTypography.label(vh.brandBlue).copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    VhSecondaryButton(
                      label: 'Add',
                      height: 36,
                      fullWidth: false,
                      onPressed: () => controller.add(p.id),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Text('S78 · Cart & Checkout', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhCard(
            radius: 18,
            child: cart.quantities.isEmpty
                ? Row(
                    children: [
                      Icon(Icons.shopping_cart_outlined, color: vh.textMuted),
                      const SizedBox(width: 10),
                      Expanded(child: Text('Your cart is empty.', style: VhTypography.caption(vh.textSecondary))),
                    ],
                  )
                : Column(
                    children: [
                      for (final entry in cart.quantities.entries)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(MixhiveSeed.productById(entry.key).name, style: VhTypography.bodyStrong(vh.textPrimary)),
                                    Text(
                                      '${entry.value} × ${formatter(MixhiveSeed.productById(entry.key).price)}',
                                      style: VhTypography.caption(vh.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                              VhIconButton(
                                icon: Icons.remove,
                                size: 32,
                                iconSize: 16,
                                onPressed: () => controller.remove(entry.key),
                                semanticLabel: 'Remove one',
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 16),
                      _totalRow(vh, 'Subtotal', formatter(cart.subtotal)),
                      _totalRow(vh, 'Delivery', formatter(cart.deliveryFee)),
                      _totalRow(vh, 'Total (${cart.itemCount} items)', formatter(cart.total), bold: true),
                      const SizedBox(height: 10),
                      VhPrimaryButton(
                        label: 'Checkout · ${formatter(cart.total)}',
                        onPressed: () {
                          controller.clear();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('S79 · Order Confirmed (demo). Track it in S80 · Order Tracking.')),
                          );
                        },
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Order tracking', subtitle: 'S80', icon: Icons.local_shipping_outlined, onTap: () => context.push('/mixhive/screen/S80')),
                VhListTile(title: 'Seller dashboard', subtitle: 'S81', icon: Icons.storefront_outlined, onTap: () => context.push('/mixhive/screen/S81')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _naira(num value) {
    final s = value.round().toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return '₦$b';
  }

  Widget _totalRow(VhColors vh, String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: bold ? VhTypography.bodyStrong(vh.textPrimary) : VhTypography.caption(vh.textSecondary))),
          Text(value, style: bold ? VhTypography.cardTitle(vh.brandBlue) : VhTypography.label(vh.textPrimary)),
        ],
      ),
    );
  }
}
