// Generic state-variant screen for named Figma frames in a module that do not have a
// dedicated bespoke layout yet. It shows the frame ID, the page, the frame title and
// the full list of sibling frames, so every named frame has a real, reachable route.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/figma_frames.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/vh_navigation.dart';
import '../widgets/vh_surfaces.dart';

class ModuleInfo {
  const ModuleInfo(this.key, this.label, this.backRoute, this.page);
  final String key;
  final String label;
  final String backRoute;
  final String page;
}

const moduleInfos = <String, ModuleInfo>{
  'wallet': ModuleInfo('wallet', 'Wallet, KYC, Bills & VTU', Routes.wallet, 'Vocalhive'),
  'gifts': ModuleInfo('gifts', 'Gifting', Routes.gifting, 'Vocalhive'),
  'contests': ModuleInfo('contests', 'VR Music Contest', Routes.contestHome, 'Vocalhive'),
  'judges': ModuleInfo('judges', "Judges' Module", Routes.judges, 'Vocalhive'),
  'music_video': ModuleInfo('music_video', 'Music Video Generator', Routes.musicVideo, 'Vocalhive'),
  'settings': ModuleInfo('settings', 'General Settings', Routes.settings, 'Vocalhive'),
  'studio': ModuleInfo('studio', 'Vocal Studio', Routes.studio, 'Vocalstudio'),
  'distribution': ModuleInfo('distribution', 'Music Distribution', Routes.distribution, 'Vocalstudio'),
  'mixhive': ModuleInfo('mixhive', 'Mixhive', Routes.mixhiveHome, 'Mixhive'),
  'vocalhive': ModuleInfo('vocalhive', 'Vocalhive Community', Routes.discover, 'Vocalhive'),
};

/// All named frames that belong to a module key.
List<FigmaFrame> framesForModule(String module) {
  if (module == 'gifts') {
    return figmaFrames.where((f) => f.name.startsWith('Vocalhive · ')).toList();
  }
  if (module == 'vocalhive') {
    return figmaFrames
        .where((f) => f.module == 'vocalhive' && !f.name.startsWith('Vocalhive · '))
        .toList();
  }
  return figmaFrames.where((f) => f.module == module).toList();
}

/// Route parameters for a frame inside its module.
String frameParam(FigmaFrame frame) {
  if (frame.name.startsWith('Vocalhive · ')) return frame.id;
  return frame.code;
}

class FigmaCatalogScreen extends StatelessWidget {
  const FigmaCatalogScreen({super.key, required this.module, required this.code});

  final String module;
  final String code;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final info = moduleInfos[module] ?? moduleInfos['vocalhive']!;
    final frames = framesForModule(module);
    FigmaFrame? frame;
    for (final f in frames) {
      if (f.code == code || f.id == code) {
        frame = f;
        break;
      }
    }
    final current = frame ?? (frames.isEmpty ? null : frames.first);
    final siblings = frames.where((f) => f != current).toList();

    return Scaffold(
      appBar: VhTopBar(
        title: current?.title ?? code,
        subtitle: current == null ? info.label : '${info.label} · ${current.code}',
      ),
      body: current == null
          ? const VhEmptyState(
              title: 'Frame not in capture',
              message: 'This screen code is not in the captured Figma inventory.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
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
                        child: Text(
                          current.code,
                          style: VhTypography.badge(vh.white),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(current.title, style: VhTypography.h2(vh.white)),
                      const SizedBox(height: 6),
                      Text(
                        'Figma frame ${current.id} · page ${current.page}',
                        style: VhTypography.caption(vh.white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                VhBanner(
                  isError: false,
                  message:
                      'State-variant screen. The frame is listed in the Figma inventory; use the sibling list below to open other states of ${info.label}.',
                ),
                const SizedBox(height: 18),
                VhCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Column(
                    children: [
                      VhListTile(
                        title: 'Back to ${info.label}',
                        icon: Icons.home_outlined,
                        onTap: () => context.go(info.backRoute),
                      ),
                      VhListTile(
                        title: 'Parent module',
                        subtitle: info.label,
                        icon: Icons.apps,
                        showChevron: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                VhSectionHeader(title: '${info.label} screens (${frames.length})'),
                const SizedBox(height: 6),
                VhCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Column(
                    children: [
                      for (final f in siblings)
                        VhListTile(
                          title: f.title,
                          subtitle: '${f.code} · ${f.id}',
                          leading: Center(
                            child: Text(
                              f.code,
                              style: VhTypography.badge(vh.brandBlue),
                            ),
                          ),
                          onTap: () =>
                              context.push(Routes.catalogPath(module, frameParam(f))),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
