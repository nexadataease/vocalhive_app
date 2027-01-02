// Music Distribution D01-D31: landing, wizard steps, payment, releases.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../studio/data/studio_seed.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';

class ReleaseRecord {
  const ReleaseRecord({
    required this.id,
    required this.title,
    required this.artist,
    required this.platforms,
    required this.releaseDate,
    required this.status,
    required this.fee,
  });

  final String id;
  final String title;
  final String artist;
  final List<String> platforms;
  final String releaseDate;
  final String status;
  final num fee;
}

class DistributionDraft {
  const DistributionDraft({
    this.step = 0,
    this.trackId,
    this.title = '',
    this.artworkId,
    this.artist = '',
    this.featuring = '',
    this.genre = '',
    this.platforms = const {},
    this.releaseDate = '',
    this.copyright = false,
    this.ownership = false,
  });

  final int step;
  final String? trackId;
  final String title;
  final String? artworkId;
  final String artist;
  final String featuring;
  final String genre;
  final Set<String> platforms;
  final String releaseDate;
  final bool copyright;
  final bool ownership;

  DistributionDraft copyWith({
    int? step,
    String? trackId,
    String? title,
    String? artworkId,
    String? artist,
    String? featuring,
    String? genre,
    Set<String>? platforms,
    String? releaseDate,
    bool? copyright,
    bool? ownership,
  }) {
    return DistributionDraft(
      step: step ?? this.step,
      trackId: trackId ?? this.trackId,
      title: title ?? this.title,
      artworkId: artworkId ?? this.artworkId,
      artist: artist ?? this.artist,
      featuring: featuring ?? this.featuring,
      genre: genre ?? this.genre,
      platforms: platforms ?? this.platforms,
      releaseDate: releaseDate ?? this.releaseDate,
      copyright: copyright ?? this.copyright,
      ownership: ownership ?? this.ownership,
    );
  }
}

enum DistributionStatus { editing, payment, published, insufficient }

class DistributionState {
  const DistributionState({
    this.draft = const DistributionDraft(),
    this.errors = const {},
    this.status = DistributionStatus.editing,
    this.releases = const [],
  });

  final DistributionDraft draft;
  final Map<String, String> errors;
  final DistributionStatus status;
  final List<ReleaseRecord> releases;

  DistributionState copyWith({
    DistributionDraft? draft,
    Map<String, String>? errors,
    DistributionStatus? status,
    List<ReleaseRecord>? releases,
  }) {
    return DistributionState(
      draft: draft ?? this.draft,
      errors: errors ?? this.errors,
      status: status ?? this.status,
      releases: releases ?? this.releases,
    );
  }
}

final distributionControllerProvider =
    NotifierProvider<DistributionController, DistributionState>(
  DistributionController.new,
);

class DistributionController extends Notifier<DistributionState> {
  static const stepTitles = <String>[
    'Select music',
    'Metadata',
    'Artist info',
    'Cover artwork',
    'Platforms',
    'Release date',
    'Copyright',
    'Review',
  ];

  static const platforms = <String>[
    'Vocalhive',
    'Spotify',
    'Apple Music',
    'YouTube Music',
    'Audiomack',
    'Boomplay',
  ];

  static const genres = <String>['Afrobeat', 'Pop', 'R&B', 'Gospel', 'Hip-Hop', 'Amapiano', 'Highlife'];
  static const artworks = <String>['art-blue', 'art-orange', 'art-navy', 'art-green'];
  static const releaseFee = 5000;

  @override
  DistributionState build() => const DistributionState();

  void setDraft(DistributionDraft draft) {
    state = state.copyWith(draft: draft, errors: const {});
  }

  /// Validates one wizard step. Returns field -> message.
  static Map<String, String> validateStep(int step, DistributionDraft d) {
    final errors = <String, String>{};
    switch (step) {
      case 0:
        if (d.trackId == null) errors['track'] = 'Select the music you want to distribute.';
      case 1:
        if (d.title.trim().length < 2) errors['title'] = 'Enter a song title.';
        if (d.genre.trim().isEmpty) errors['genre'] = 'Select a genre.';
      case 2:
        if (d.artist.trim().length < 2) errors['artist'] = 'Enter the artist name.';
      case 3:
        if (d.artworkId == null) errors['artwork'] = 'Choose cover artwork.';
      case 4:
        if (d.platforms.isEmpty) errors['platforms'] = 'Select at least one platform.';
      case 5:
        if (d.releaseDate.trim().isEmpty) errors['releaseDate'] = 'Choose a release date.';
      case 6:
        if (!d.copyright) errors['copyright'] = 'Confirm you own the rights.';
        if (!d.ownership) errors['ownership'] = 'Confirm the recording is original.';
    }
    return errors;
  }

  /// Advances to the next step. Returns false when validation fails.
  bool next() {
    final step = state.draft.step;
    final errors = validateStep(step, state.draft);
    if (errors.isNotEmpty) {
      state = state.copyWith(errors: errors);
      return false;
    }
    if (step >= stepTitles.length - 1) {
      // Review reached: move to payment confirmation.
      state = state.copyWith(errors: const {}, status: DistributionStatus.payment);
      return true;
    }
    state = state.copyWith(
      errors: const {},
      draft: state.draft.copyWith(step: step + 1),
    );
    return true;
  }

  void back() {
    if (state.status == DistributionStatus.payment) {
      state = state.copyWith(status: DistributionStatus.editing);
      return;
    }
    if (state.status == DistributionStatus.published || state.status == DistributionStatus.insufficient) {
      state = state.copyWith(status: DistributionStatus.editing);
      return;
    }
    if (state.draft.step > 0) {
      state = state.copyWith(draft: state.draft.copyWith(step: state.draft.step - 1), errors: const {});
    }
  }

  /// Pays the release fee from wallet cash and submits the release.
  bool publish() {
    final wallet = ref.read(walletControllerProvider.notifier);
    if (wallet.refuseWhenLive()) return false;
    final ok = wallet.purchaseBill(
      amount: releaseFee,
      title: 'Music distribution fee',
      subtitle: state.draft.title,
    );
    if (!ok) {
      state = state.copyWith(status: DistributionStatus.insufficient);
      return false;
    }
    final d = state.draft;
    final record = ReleaseRecord(
      id: 'rel-${DateTime.now().millisecondsSinceEpoch}',
      title: d.title,
      artist: d.artist,
      platforms: d.platforms.toList(growable: false),
      releaseDate: d.releaseDate,
      status: 'Submitted · under review',
      fee: releaseFee,
    );
    state = state.copyWith(
      status: DistributionStatus.published,
      releases: [record, ...state.releases],
    );
    return true;
  }

  void reset() => state = DistributionState(releases: state.releases, draft: const DistributionDraft());

  static String trackTitle(String id) {
    final t = StudioSeed.library.where((p) => p.id == id);
    return t.isEmpty ? id : t.first.title;
  }
}
