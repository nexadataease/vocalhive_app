// Wallet PIN — frames W14 Create PIN, W15 Confirm, W16 Enter, W17 Incorrect, W18 Forgot,
// W20 Reset, W21 Reset success, W23 Locked. DEMO: the PIN is kept in memory only,
// as a local demo hash state; it is never written to preferences or sent to the API.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../providers/wallet_controller.dart';

class PinScreen extends ConsumerStatefulWidget {
  const PinScreen({super.key});

  @override
  ConsumerState<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends ConsumerState<PinScreen> {
  String _entry = '';
  String? _firstPin;
  String? _message;
  bool _isError = false;

  void _press(String digit) {
    if (_entry.length >= 4) return;
    setState(() {
      _entry += digit;
      _message = null;
    });
    if (_entry.length == 4) _submit();
  }

  void _backspace() {
    if (_entry.isEmpty) return;
    setState(() => _entry = _entry.substring(0, _entry.length - 1));
  }

  void _submit() {
    final controller = ref.read(walletControllerProvider.notifier);
    final wallet = ref.read(walletControllerProvider);
    if (!wallet.hasPin) {
      // Create then confirm (W14, W15).
      if (_firstPin == null) {
        setState(() {
          _firstPin = _entry;
          _entry = '';
          _message = 'Re-enter your PIN to confirm.';
          _isError = false;
        });
        return;
      }
      if (_firstPin != _entry) {
        setState(() {
          _firstPin = null;
          _entry = '';
          _message = 'PINs do not match. Create your PIN again.';
          _isError = true;
        });
        return;
      }
      controller.setPin(_entry);
      setState(() {
        _entry = '';
        _firstPin = null;
        _message = 'Wallet PIN created.';
        _isError = false;
      });
      return;
    }
    // Verify (W16, W17, W23).
    final ok = controller.verifyPin(_entry);
    setState(() {
      _entry = '';
      if (ok) {
        _message = 'PIN correct.';
        _isError = false;
      } else if (ref.read(walletControllerProvider).pinLocked) {
        _message = 'Wallet locked after 3 incorrect attempts. Reset your PIN.';
        _isError = true;
      } else {
        _message = 'Incorrect wallet PIN. Try again.';
        _isError = true;
      }
    });
  }

  void _resetPin() {
    ref.read(walletControllerProvider.notifier).resetPin();
    setState(() {
      _firstPin = null;
      _entry = '';
      _message = 'PIN reset. Create a new 4-digit PIN.';
      _isError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final wallet = ref.watch(walletControllerProvider);
    final title = !wallet.hasPin
        ? (_firstPin == null ? 'W14 · Create Your Wallet PIN' : 'W15 · Confirm Your Wallet PIN')
        : (wallet.pinLocked ? 'W23 · Wallet Locked' : 'W16 · Enter Your Wallet PIN');

    return Scaffold(
      appBar: VhTopBar(
        title: 'Wallet PIN',
        subtitle: title,
        actions: [
          if (wallet.hasPin)
            TextButton(onPressed: _resetPin, child: const Text('Reset PIN')),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          children: [
            Text(
              !wallet.hasPin ? 'Choose a 4-digit wallet PIN' : 'Enter your 4-digit wallet PIN',
              style: VhTypography.h2(vh.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Demo mode: the PIN is stored in memory as a local hash only.',
              style: VhTypography.caption(vh.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 4; i++)
                  Container(
                    width: 18,
                    height: 18,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _entry.length ? vh.brandBlue : vh.bgSurfaceBlue,
                      border: Border.all(color: i < _entry.length ? vh.brandBlue : vh.border, width: 1.5),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VhBanner(message: _message!, isError: _isError),
              ),
            if (wallet.pinLocked)
              VhPrimaryButton(
                label: 'W20 · Reset wallet PIN',
                onPressed: _resetPin,
              )
            else
              Expanded(child: _PinPad(onDigit: _press, onBackspace: _backspace)),
          ],
        ),
      ),
    );
  }
}

class _PinPad extends StatelessWidget {
  const _PinPad({required this.onDigit, required this.onBackspace});
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    Widget key(String label, {VoidCallback? onTap, IconData? icon}) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Material(
            color: vh.bgSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: vh.border),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 56,
                child: Center(
                  child: icon != null
                      ? Icon(icon, color: vh.textPrimary)
                      : Text(label, style: VhTypography.h2(vh.textPrimary)),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(children: [key('1', onTap: () => onDigit('1')), key('2', onTap: () => onDigit('2')), key('3', onTap: () => onDigit('3'))]),
        Row(children: [key('4', onTap: () => onDigit('4')), key('5', onTap: () => onDigit('5')), key('6', onTap: () => onDigit('6'))]),
        Row(children: [key('7', onTap: () => onDigit('7')), key('8', onTap: () => onDigit('8')), key('9', onTap: () => onDigit('9'))]),
        Row(children: [
          const Expanded(child: SizedBox()),
          key('0', onTap: () => onDigit('0')),
          key('', icon: Icons.backspace_outlined, onTap: onBackspace),
        ]),
      ],
    );
  }
}
