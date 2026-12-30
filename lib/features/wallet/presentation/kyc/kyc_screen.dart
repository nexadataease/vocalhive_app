// KYC onboarding flow — frames W01 (230:22919), W02, W62, W03-W09, W10-W13 pending/success/failed.
// Multi-step form state lives in kycControllerProvider; back preserves data.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_misc.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../data/wallet_seed.dart';
import '../providers/wallet_controller.dart';

class KycScreen extends ConsumerStatefulWidget {
  const KycScreen({super.key});

  @override
  ConsumerState<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends ConsumerState<KycScreen> {
  final _fullName = TextEditingController();
  final _dob = TextEditingController();
  final _bvn = TextEditingController();
  final _otp = TextEditingController();
  final _nin = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  String _gender = '';
  String _stateName = '';
  bool _liveness = false;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(kycControllerProvider).data;
    _fullName.text = saved.fullName;
    _dob.text = saved.dateOfBirth;
    _bvn.text = saved.bvn;
    _otp.text = saved.bvnOtp;
    _nin.text = saved.nin;
    _address.text = saved.address;
    _city.text = saved.city;
    _gender = saved.gender;
    _stateName = saved.state;
    _liveness = saved.livenessDone;
  }

  @override
  void dispose() {
    for (final c in [_fullName, _dob, _bvn, _otp, _nin, _address, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, String> get _draft => {
        'fullName': _fullName.text,
        'dob': _dob.text,
        'gender': _gender,
        'bvn': _bvn.text,
        'bvnOtp': _otp.text,
        'nin': _nin.text,
        'livenessDone': _liveness ? 'true' : 'false',
        'address': _address.text,
        'city': _city.text,
        'state': _stateName,
      };

  void _next() {
    final controller = ref.read(kycControllerProvider.notifier);
    final ok = controller.next(_draft);
    if (!ok) return;
    final step = ref.read(kycControllerProvider).step;
    if (step >= KycController.stepCount) {
      controller.submit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final kyc = ref.watch(kycControllerProvider);
    final total = KycController.stepCount;
    if (kyc.submitted || kyc.step >= total) {
      return _KycDone(step: kyc.step, onReset: () {
        ref.read(kycControllerProvider.notifier).reset();
        setState(() {});
      });
    }
    final error = kyc.errors;

    return Scaffold(
      appBar: VhTopBar(
        title: 'KYC Verification',
        subtitle: 'Step ${kyc.step + 1} of $total · ${WalletSeed.kycSteps[kyc.step]}',
        onBack: () {
          if (kyc.step == 0) {
            Navigator.of(context).maybePop();
          } else {
            ref.read(kycControllerProvider.notifier).back();
          }
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: VhProgress(value: (kyc.step + 1) / total),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _stepBody(kyc.step, error, vh),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  if (kyc.step > 0) ...[
                    Expanded(
                      child: VhSecondaryButton(
                        label: 'Back',
                        height: 48,
                        onPressed: () => ref.read(kycControllerProvider.notifier).back(),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 2,
                    child: VhPrimaryButton(
                      label: kyc.step == total - 1 ? 'Submit for review' : 'Continue',
                      height: 48,
                      onPressed: _next,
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

  Widget _stepBody(int step, Map<String, String> errors, VhColors vh) {
    switch (step) {
      case 0: // W01 · First-Time Wallet Welcome
        return const _Intro(
          code: 'W01',
          title: 'Welcome to your Vocalhive Wallet',
          body:
              'Send and receive money, buy V-Coins, pay bills and get paid for your music. Verify your identity to unlock every wallet feature.',
          points: [
            'Hold cash and V-Coins in one place',
            'Pay for airtime, data, electricity and more',
            'Send gifts to creators and withdraw earnings',
          ],
          highlight: 'Step 1 of 8',
        );
      case 1: // W02 · Wallet KYC Introduction
        return const _Intro(
          code: 'W02',
          title: 'Why we ask for your details',
          body:
              'Vocalhive must confirm who you are before you hold or move money. Your BVN and NIN are checked against the national databases and never shown to other users.',
          points: [
            'Level 2 verification raises your wallet limit',
            'Your data is encrypted and stays private',
          ],
          highlight: 'Takes about 3 minutes',
        );
      case 2: // W62 · KYC Verification Levels
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _FrameTag(code: 'W62 · KYC Verification Levels'),
            const SizedBox(height: 8),
            Text('Choose your verification level', style: VhTypography.h2(vh.textPrimary)),
            const SizedBox(height: 4),
            Text('You can upgrade later from the wallet.', style: VhTypography.body(vh.textSecondary)),
            const SizedBox(height: 14),
            for (final level in WalletSeed.kycLevels)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VhCard(
                  radius: 16,
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: vh.bgSurfaceBlue, shape: BoxShape.circle),
                        child: Icon(Icons.verified_user_outlined, color: vh.brandBlue, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(level.$1, style: VhTypography.bodyStrong(vh.textPrimary)),
                            Text(level.$2, style: VhTypography.caption(vh.textSecondary)),
                          ],
                        ),
                      ),
                      Text('₦${level.$3 ~/ 1000}K limit', style: VhTypography.caption(vh.brandBlue)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Text('Personal information', style: VhTypography.cardTitle(vh.textPrimary)),
            const SizedBox(height: 8),
            VhTextField(
              controller: _fullName,
              label: 'Full name',
              hint: 'As shown on your ID',
              errorText: errors['fullName'],
            ),
            const SizedBox(height: 12),
            VhTextField(
              controller: _dob,
              label: 'Date of birth',
              hint: 'DD/MM/YYYY',
              keyboardType: TextInputType.datetime,
              errorText: errors['dob'],
            ),
            const SizedBox(height: 12),
            Text('Gender', style: VhTypography.label(vh.textSecondary)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final g in ['Female', 'Male', 'Other'])
                  VhChip(
                    label: g,
                    selected: _gender == g,
                    onTap: () => setState(() => _gender = g),
                  ),
              ],
            ),
            if (errors['gender'] != null) ...[
              const SizedBox(height: 6),
              Text(errors['gender']!, style: VhTypography.caption(vh.liveRed)),
            ],
          ],
        );
      case 3: // W03-W05 · Personal info + BVN + OTP
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _FrameTag(code: 'W03 · W04 · W05 · Personal info, BVN and OTP'),
            const SizedBox(height: 8),
            Text('Personal information', style: VhTypography.h2(vh.textPrimary)),
            const SizedBox(height: 12),
            VhTextField(
              controller: _fullName,
              label: 'Full name',
              hint: 'As shown on your ID',
              errorText: errors['fullName'],
            ),
            const SizedBox(height: 12),
            VhTextField(
              controller: _dob,
              label: 'Date of birth',
              hint: 'DD/MM/YYYY',
              keyboardType: TextInputType.datetime,
              errorText: errors['dob'],
            ),
            const SizedBox(height: 12),
            Text('Gender', style: VhTypography.label(vh.textSecondary)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final g in ['Female', 'Male', 'Other'])
                  VhChip(
                    label: g,
                    selected: _gender == g,
                    onTap: () => setState(() => _gender = g),
                  ),
              ],
            ),
            if (errors['gender'] != null) ...[
              const SizedBox(height: 6),
              Text(errors['gender']!, style: VhTypography.caption(vh.liveRed)),
            ],
            const SizedBox(height: 18),
            Text('BVN verification', style: VhTypography.cardTitle(vh.textPrimary)),
            const SizedBox(height: 8),
            VhTextField(
              controller: _bvn,
              label: 'Bank Verification Number (BVN)',
              hint: '11 digits',
              keyboardType: TextInputType.number,
              maxLength: 11,
              errorText: errors['bvn'],
            ),
            const SizedBox(height: 12),
            VhTextField(
              controller: _otp,
              label: 'OTP sent to your bank phone',
              hint: '6-digit code',
              keyboardType: TextInputType.number,
              maxLength: 6,
              errorText: errors['bvnOtp'],
            ),
          ],
        );
      case 4: // W06 · NIN
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _FrameTag(code: 'W06 · KYC · NIN Verification'),
            const SizedBox(height: 8),
            Text('NIN verification', style: VhTypography.h2(vh.textPrimary)),
            const SizedBox(height: 4),
            Text('Enter your National Identification Number.', style: VhTypography.body(vh.textSecondary)),
            const SizedBox(height: 12),
            VhTextField(
              controller: _nin,
              label: 'National Identification Number (NIN)',
              hint: '11 digits',
              keyboardType: TextInputType.number,
              maxLength: 11,
              errorText: errors['nin'],
            ),
          ],
        );
      case 5: // W07 · Liveness
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _FrameTag(code: 'W07 · KYC · Facial Verification / Liveness'),
            const SizedBox(height: 8),
            Text('Facial verification', style: VhTypography.h2(vh.textPrimary)),
            const SizedBox(height: 4),
            Text(
              'Look at the camera and follow the circle. This demo marks the check as complete without a camera.',
              style: VhTypography.body(vh.textSecondary),
            ),
            const SizedBox(height: 16),
            VhCard(
              radius: 20,
              child: Column(
                children: [
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: vh.bgSurfaceBlue,
                      border: Border.all(
                        color: _liveness ? vh.successGreen : vh.brandBlue,
                        width: 3,
                      ),
                    ),
                    child: Icon(
                      _liveness ? Icons.check_circle : Icons.face_retouching_natural,
                      size: 64,
                      color: _liveness ? vh.successGreen : vh.brandBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  VhPrimaryButton(
                    label: _liveness ? 'Liveness check complete' : 'Start check',
                    height: 44,
                    icon: _liveness ? Icons.check : Icons.camera_alt_outlined,
                    onPressed: () => setState(() => _liveness = true),
                  ),
                ],
              ),
            ),
            if (errors['liveness'] != null) ...[
              const SizedBox(height: 8),
              Text(errors['liveness']!, style: VhTypography.caption(vh.liveRed)),
            ],
          ],
        );
      case 6: // W08 · Address
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _FrameTag(code: 'W08 · KYC · Residential Address Verification'),
            const SizedBox(height: 8),
            Text('Residential address', style: VhTypography.h2(vh.textPrimary)),
            const SizedBox(height: 12),
            VhTextField(
              controller: _address,
              label: 'Street address',
              hint: '12 Adeola Odeku Street',
              errorText: errors['address'],
            ),
            const SizedBox(height: 12),
            VhTextField(
              controller: _city,
              label: 'City',
              hint: 'Victoria Island',
              errorText: errors['city'],
            ),
            const SizedBox(height: 12),
            Text('State', style: VhTypography.label(vh.textSecondary)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _stateName.isEmpty ? null : _stateName,
              isExpanded: true,
              decoration: const InputDecoration(hintText: 'Select your state'),
              items: [
                for (final s in WalletSeed.states)
                  DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: (v) => setState(() => _stateName = v ?? ''),
            ),
            if (errors['state'] != null) ...[
              const SizedBox(height: 6),
              Text(errors['state']!, style: VhTypography.caption(vh.liveRed)),
            ],
          ],
        );
      default: // W09 · Review
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _FrameTag(code: 'W09 · KYC · Review Your Details'),
            const SizedBox(height: 8),
            Text('Review your details', style: VhTypography.h2(vh.textPrimary)),
            const SizedBox(height: 4),
            Text('Check that everything is correct before you submit.', style: VhTypography.body(vh.textSecondary)),
            const SizedBox(height: 12),
            VhCard(
              child: Column(
                children: [
                  _ReviewRow(label: 'Full name', value: _fullName.text),
                  _ReviewRow(label: 'Date of birth', value: _dob.text),
                  _ReviewRow(label: 'Gender', value: _gender),
                  _ReviewRow(label: 'BVN', value: _bvn.text.isEmpty ? '-' : '••••${_bvn.text.substring(_bvn.text.length - 4 > 0 ? _bvn.text.length - 4 : 0)}'),
                  _ReviewRow(label: 'NIN', value: _nin.text.isEmpty ? '-' : '••••${_nin.text.substring(_nin.text.length - 4 > 0 ? _nin.text.length - 4 : 0)}'),
                  _ReviewRow(label: 'Liveness', value: _liveness ? 'Completed' : 'Not done'),
                  _ReviewRow(label: 'Address', value: '$_address, $_city, $_stateName'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'The backend has no KYC endpoint yet. This submission is stored as local demo state only.',
              style: VhTypography.caption(vh.textMuted),
            ),
          ],
        );
    }
  }
}

class _FrameTag extends StatelessWidget {
  const _FrameTag({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: vh.bgSurfaceBlue,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(code, style: VhTypography.badge(vh.brandBlue)),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.code,
    required this.title,
    required this.body,
    required this.points,
    required this.highlight,
  });

  final String code;
  final String title;
  final String body;
  final List<String> points;
  final String highlight;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FrameTag(code: code),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(colors: vh.groupNavy),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: vh.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(highlight, style: VhTypography.badge(vh.brandGold)),
              ),
              const SizedBox(height: 12),
              Text(title, style: VhTypography.h2(vh.white)),
              const SizedBox(height: 8),
              Text(body, style: VhTypography.body(vh.white.withValues(alpha: 0.85))),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final p in points)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle, color: vh.successGreen, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(p, style: VhTypography.body(vh.textPrimary))),
              ],
            ),
          ),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: VhTypography.caption(vh.textSecondary)),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: VhTypography.label(vh.textPrimary).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _KycDone extends StatelessWidget {
  const _KycDone({required this.step, required this.onReset});
  final int step;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'KYC Verification', showBack: false),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: vh.successGreen.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.verified, color: vh.successGreen, size: 44),
              ),
              const SizedBox(height: 16),
              Text('Verification submitted', style: VhTypography.h2(vh.textPrimary)),
              const SizedBox(height: 6),
              Text(
                'W10-W13 states (pending, successful, failed, more info) come from the backend when a KYC endpoint exists. This run stored your details as local demo state only.',
                textAlign: TextAlign.center,
                style: VhTypography.body(vh.textSecondary),
              ),
              const SizedBox(height: 20),
              VhPrimaryButton(
                label: 'Back to wallet',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 10),
              VhSecondaryButton(label: 'Restart demo', onPressed: onReset),
            ],
          ),
        ),
      ),
    );
  }
}
