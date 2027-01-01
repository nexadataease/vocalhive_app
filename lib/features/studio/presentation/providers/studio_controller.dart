// Vocal Studio state: lyrics generator, music generation, beat generation, library.
// No AI provider is called. Results are demo placeholders; V-Coins are debited locally.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/studio_seed.dart';

enum LyricsStatus { idle, generating, result }

class LyricsState {
  const LyricsState({
    this.prompt = '',
    this.style = 'Afrobeat',
    this.tone = 'Uplifting',
    this.userEmail = '',
    this.topic = '',
    this.status = LyricsStatus.idle,
    this.title = '',
    this.lines = const [],
    this.versions = const [],
    this.assistantReply = '',
  });

  final String prompt;
  final String style;
  final String tone;
  final String userEmail;
  final String topic;
  final LyricsStatus status;
  final String title;
  final List<String> lines;
  final List<String> versions;
  final String assistantReply;

  String get lyricsText => lines.join('\n');

  LyricsState copyWith({
    String? prompt,
    String? style,
    String? tone,
    String? userEmail,
    String? topic,
    LyricsStatus? status,
    String? title,
    List<String>? lines,
    List<String>? versions,
    String? assistantReply,
  }) {
    return LyricsState(
      prompt: prompt ?? this.prompt,
      style: style ?? this.style,
      tone: tone ?? this.tone,
      userEmail: userEmail ?? this.userEmail,
      topic: topic ?? this.topic,
      status: status ?? this.status,
      title: title ?? this.title,
      lines: lines ?? this.lines,
      versions: versions ?? this.versions,
      assistantReply: assistantReply ?? this.assistantReply,
    );
  }
}

final lyricsControllerProvider =
    NotifierProvider<LyricsController, LyricsState>(LyricsController.new);

class LyricsController extends Notifier<LyricsState> {
  @override
  LyricsState build() => const LyricsState();

  void setPrompt(String value) => state = state.copyWith(prompt: value);
  void setEmail(String value) => state = state.copyWith(userEmail: value);
  void setTopic(String value) => state = state.copyWith(topic: value);
  void setStyle(String value) => state = state.copyWith(style: value);
  void setTone(String value) => state = state.copyWith(tone: value);

  /// Generates demo lyrics from the prompt, style and tone.
  /// Returns false when the prompt is empty.
  bool generate() {
    final prompt = state.prompt.trim();
    if (prompt.isEmpty) {
      state = state.copyWith(assistantReply: 'Write a short prompt first, for example: a song about hope.');
      return false;
    }
    final base = _templateFor(prompt);
    final theme = _titleFrom(prompt);
    final lines = <String>[
      '[Intro · ${state.style}, ${state.tone}]',
      '${state.tone} ${state.style.toLowerCase()} in the morning air,',
      ...base,
      '[$theme] — $prompt',
      '[Outro · ${state.style}, ${state.tone}]',
    ];
    final versions = [
      ...state.versions,
      '[${state.versions.length + 1}] $theme · ${state.style} · ${state.tone}',
    ];
    state = state.copyWith(
      status: LyricsStatus.result,
      title: theme,
      lines: lines,
      versions: versions,
      assistantReply: '',
    );
    return true;
  }

  List<String> _templateFor(String prompt) {
    final p = prompt.toLowerCase();
    if (p.contains('love') || p.contains('heart')) {
      return StudioSeed.lyricsTemplates['Love Song']!;
    }
    if (p.contains('god') || p.contains('praise') || p.contains('gospel') || p.contains('hope')) {
      return StudioSeed.lyricsTemplates['Gospel Praise']!;
    }
    return StudioSeed.lyricsTemplates['default']!;
  }

  String _titleFrom(String prompt) {
    final words = prompt.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(3).toList();
    final title = words.map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
    return title.isEmpty ? 'Untitled Song' : title;
  }

  void applyAssistant(String instruction) {
    final current = List<String>.from(state.lines);
    if (current.isEmpty) {
      state = state.copyWith(assistantReply: 'Generate lyrics first, then ask the assistant to change them.');
      return;
    }
    // Simple demo edit: append a bridge line that follows the instruction.
    current.insert(current.length - 1, '[Bridge · ${instruction.trim()}]');
    final versions = [
      ...state.versions,
      '[${state.versions.length + 1}] Assistant edit: ${instruction.trim()}',
    ];
    state = state.copyWith(lines: current, versions: versions, assistantReply: 'Lyrics updated.');
  }

  void restoreVersion(int index) {
    if (index < 0 || index >= state.versions.length) return;
    final v = state.versions[index];
    state = state.copyWith(
      versions: state.versions.sublist(0, index + 1),
      title: v.replaceFirst(RegExp(r'^\[\d+\] '), ''),
    );
  }

  void reset() => state = const LyricsState();
}

enum GenStep { settings, confirmation, insufficient, progress, results, failed }

class MusicGenState {
  const MusicGenState({
    this.step = GenStep.settings,
    this.provider = 'Mureka',
    this.instrumental = false,
    this.durationSec = 60,
    this.cost = 600,
    this.error,
    this.generatedIds = const [],
  });

  final GenStep step;
  final String provider;
  final bool instrumental;
  final int durationSec;
  final int cost;
  final String? error;
  final List<String> generatedIds;

  MusicGenState copyWith({
    GenStep? step,
    String? provider,
    bool? instrumental,
    int? durationSec,
    int? cost,
    String? error,
    bool clearError = false,
    List<String>? generatedIds,
  }) {
    return MusicGenState(
      step: step ?? this.step,
      provider: provider ?? this.provider,
      instrumental: instrumental ?? this.instrumental,
      durationSec: durationSec ?? this.durationSec,
      cost: cost ?? this.cost,
      error: clearError ? null : (error ?? this.error),
      generatedIds: generatedIds ?? this.generatedIds,
    );
  }
}

final musicGenControllerProvider =
    NotifierProvider<MusicGenController, MusicGenState>(MusicGenController.new);

class MusicGenController extends Notifier<MusicGenState> {
  @override
  MusicGenState build() => const MusicGenState();

  void setDuration(int seconds) {
    final cost = 300 + seconds * 5;
    state = state.copyWith(durationSec: seconds, cost: cost);
  }

  void setInstrumental(bool value) => state = state.copyWith(instrumental: value);

  /// Suno is awaiting access: selecting it does nothing.
  bool setProvider(String provider) {
    if (provider == 'Suno') return false;
    state = state.copyWith(provider: provider);
    return true;
  }

  void review() => state = state.copyWith(step: GenStep.confirmation, clearError: true);

  /// Settings -> confirmation (S19). Blocks with insufficient coins (S20).
  bool confirm() {
    final coins = ref.read(walletControllerProvider).coins;
    if (coins < state.cost) {
      state = state.copyWith(
        step: GenStep.insufficient,
        error: 'Not enough V-Coins. This generation costs ${state.cost} V-Coins and you have $coins.',
      );
      return false;
    }
    if (!ref.read(walletControllerProvider.notifier).spendCoins(state.cost, reason: 'Music generation')) return false;
    state = state.copyWith(step: GenStep.progress, clearError: true);
    return true;
  }

  void complete() {
    final id = 'gen-${DateTime.now().millisecondsSinceEpoch}';
    state = state.copyWith(
      step: GenStep.results,
      generatedIds: [id, ...state.generatedIds],
      clearError: true,
    );
  }

  void fail() {
    ref.read(walletControllerProvider.notifier).creditCoins(state.cost, reason: 'Refund · failed generation');
    state = state.copyWith(
      step: GenStep.failed,
      error: 'Generation failed. ${state.cost} V-Coins were refunded (S23).',
    );
  }

  void backToSettings() => state = state.copyWith(step: GenStep.settings, clearError: true);
}

/// Beat generation (S55-S56).
class BeatState {
  const BeatState({this.style = 'Afrobeat Bounce', this.bpm = 104, this.generated = false});
  final String style;
  final int bpm;
  final bool generated;

  BeatState copyWith({String? style, int? bpm, bool? generated}) =>
      BeatState(style: style ?? this.style, bpm: bpm ?? this.bpm, generated: generated ?? this.generated);
}

final beatControllerProvider = NotifierProvider<BeatController, BeatState>(BeatController.new);

class BeatController extends Notifier<BeatState> {
  @override
  BeatState build() => const BeatState();

  void setStyle(String style) => state = state.copyWith(style: style, generated: false);
  void setBpm(int bpm) => state = state.copyWith(bpm: bpm.clamp(60, 180), generated: false);

  bool generateBeat() {
    final wallet = ref.read(walletControllerProvider.notifier);
    if (!wallet.spendCoins(StudioSeed.beatCost, reason: 'Beat generation · ${state.style}')) {
      return false;
    }
    state = state.copyWith(generated: true);
    return true;
  }
}
