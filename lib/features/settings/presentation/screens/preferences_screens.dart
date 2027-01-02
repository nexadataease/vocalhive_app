// Language and theme pages: GS05 to GS08.
part of 'settings_screens.dart';

/// A language the person can choose.
class AppLanguage {
  const AppLanguage(
    this.code,
    this.name,
    this.english,
    this.region, {
    this.isReady = false,
  });
  final String code;

  /// Written in the language itself.
  final String name;
  final String english;
  final String region;

  /// True when the app's texts exist in this language. Only English does now.
  final bool isReady;
}

const _languages = [
  AppLanguage('en-GB', 'English (UK)', 'English', 'United Kingdom', isReady: true),
  AppLanguage('en-US', 'English (US)', 'English', 'United States', isReady: true),
  AppLanguage('fr-FR', 'Français', 'French', 'France'),
  AppLanguage('fr-CA', 'Français (Canada)', 'French', 'Canada'),
  AppLanguage('yo-NG', 'Yorùbá', 'Yoruba', 'Nigeria'),
  AppLanguage('ig-NG', 'Igbo', 'Igbo', 'Nigeria'),
  AppLanguage('ha-NG', 'Hausa', 'Hausa', 'Nigeria'),
  AppLanguage('es-ES', 'Español', 'Spanish', 'Spain'),
  AppLanguage('pt-BR', 'Português', 'Portuguese', 'Brazil'),
  AppLanguage('sw-KE', 'Kiswahili', 'Swahili', 'Kenya'),
];

final languageProvider =
    NotifierProvider<LanguageController, AppLanguage>(LanguageController.new);

/// The chosen language, saved on this device.
class LanguageController extends Notifier<AppLanguage> {
  static const _key = 'vh.language';
  var _changed = false;

  @override
  AppLanguage build() {
    unawaited(_load());
    return _languages.first;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    // A choice made while this was loading wins.
    if (code == null || _changed || !ref.mounted) return;
    for (final language in _languages) {
      if (language.code == code) state = language;
    }
  }

  Future<void> choose(AppLanguage language) async {
    _changed = true;
    state = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, language.code);
  }
}

List<AppLanguage> _findLanguages(String query) {
  final words = query.trim().toLowerCase();
  return [
    for (final l in _languages)
      if ('${l.code} ${l.name} ${l.english} ${l.region}'
          .toLowerCase()
          .contains(words))
        l,
  ];
}

// When translations are added, the second text is no longer needed.
String _languageSaved(AppLanguage language) => language.isReady
    ? '${language.name} is now your app language.'
    : '${language.name} is saved as your choice. Vocalhive stays in English '
        'until the ${language.english} translation is ready.';

// GS05 · Language Settings (390 x 844). Searching shows the GS06 results.
class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  final _search = TextEditingController();

  /// Null until the person picks a different language.
  AppLanguage? _choice;
  var _applied = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _pick(AppLanguage language) {
    setState(() => _choice = language);
    _search.clear();
    FocusScope.of(context).unfocus();
  }

  Future<void> _apply() async {
    final choice = _choice;
    if (choice == null || choice == ref.read(languageProvider)) {
      return _notice(context, 'This is already your language.');
    }
    await ref.read(languageProvider.notifier).choose(choice);
    if (mounted) setState(() => _applied = true);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final current = ref.watch(languageProvider);
    final query = _search.text.trim();
    final found = _findLanguages(query);

    if (_applied) {
      return _SettingsPage(
        title: 'Language Settings',
        subtitle: 'Choose your app language',
        children: [
          _LanguageUpdated(
            language: current,
            onDone: () => context.canPop()
                ? context.pop()
                : context.go(Routes.settings),
            onChange: () => setState(() {
              _applied = false;
              _choice = null;
            }),
          ),
        ],
      );
    }

    return _SettingsPage(
      title: 'Language Settings',
      subtitle: 'Choose your app language',
      children: [
        _EntryField(
          label: 'Search language',
          icon: Icons.search_rounded,
          controller: _search,
          hint: 'Search languages…',
          trailing: _search.text.isEmpty
              ? null
              : _IconTap(
                  icon: Icons.close_rounded,
                  label: 'Clear search',
                  onTap: _search.clear,
                ),
        ),
        if (query.isNotEmpty) ...[
          if (found.isEmpty)
            const _FieldHelp('No match · your current language stays active'),
          const SizedBox(height: 10),
          found.isEmpty
              ? _NoLanguages(onClear: _search.clear)
              : _LanguageResults(languages: found, onTap: _pick),
        ] else ...[
          const _SectionTitle('Current language'),
          _Panel(
            padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
            child: Row(
              children: [
                _RoundIcon(
                  Icons.language_rounded,
                  size: 30,
                  color: vh.brandBlue,
                  background: vh.bgSurfaceBlue,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        current.name,
                        style: _inter(vh.textPrimary, 11, FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${current.english} · ${current.region}',
                        style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                current.isReady
                    ? const _Tag('✓  ACTIVE', _online, _paleGreen)
                    : const _Tag('COMING SOON', _draft, _paleOrange),
              ],
            ),
          ),
          _SectionTitle(
            'All languages',
            note: '${_languages.length} languages',
          ),
          _RowGroup([
            for (final language in _languages)
              _RadioRow(
                title: language.name,
                details: language.isReady
                    ? '${language.english} · ${language.region}'
                    : '${language.english} · ${language.region} · Coming soon',
                selected: language == (_choice ?? current),
                onTap: () => setState(() => _choice = language),
              ),
          ]),
          const SizedBox(height: 12),
          _BlueNote(
            title: 'Your music and posts do not change',
            lines: const ['Only menus, buttons and notifications do.'],
          ),
          const SizedBox(height: 18),
          _GoldButton(
            label: 'Apply Language',
            icon: Icons.check_rounded,
            onPressed: _apply,
          ),
        ],
      ],
    );
  }
}

class _LanguageResults extends StatelessWidget {
  const _LanguageResults({required this.languages, required this.onTap});
  final List<AppLanguage> languages;
  final ValueChanged<AppLanguage> onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _RowGroup([
      for (final language in languages)
        InkWell(
          onTap: () => onTap(language),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 10, 17, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        language.name,
                        style: _inter(vh.textPrimary, 10, FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${language.english} · ${language.region}',
                        style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 17,
                  color: vh.textSecondary,
                ),
              ],
            ),
          ),
        ),
    ]);
  }
}

class _NoLanguages extends StatelessWidget {
  const _NoLanguages({required this.onClear});
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return _StateCard(
      icon: Icons.search_rounded,
      iconColor: vh.textSecondary,
      iconBackground: vh.bgSurface,
      title: 'No languages found',
      message: 'Try another language name or code.',
      button: _SoftButton(label: 'Clear search', onPressed: onClear),
      buttonWidth: 136,
    );
  }
}

class _LanguageUpdated extends StatelessWidget {
  const _LanguageUpdated({
    required this.language,
    required this.onDone,
    required this.onChange,
  });
  final AppLanguage language;
  final VoidCallback onDone;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 78),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _paleGreen,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFBFE7D2)),
          ),
          child: Row(
            children: [
              const _RoundIcon(
                Icons.check_rounded,
                size: 42,
                color: _white,
                background: _green,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Language updated',
                      style: _inter(_ink, 11, FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _languageSaved(language),
                      style: _inter(
                        const Color(0xFF3F4F73),
                        8.7,
                        FontWeight.w400,
                      ).copyWith(height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _GoldButton(
                label: 'Done',
                icon: Icons.check_rounded,
                onPressed: onDone,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PlainButton(
                label: 'Change Language',
                onPressed: onChange,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// GS06 · Language states (390 x 844). Shows the search, empty and updated looks
// of the language page together, for checking the design.
class LanguageStatesScreen extends StatelessWidget {
  const LanguageStatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    void change() => context.pushReplacement('/settings/screen/GS05');
    void sample() => _notice(context, 'This page is a sample.');
    Widget search(String text, {bool active = false}) => Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.fromLTRB(11, 6, 11, 6),
          decoration: BoxDecoration(
            color: vh.bgBase,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? vh.brandBlue : vh.border,
              width: active ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                size: 16,
                color: active ? vh.brandBlue : vh.textSecondary,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Search language',
                      style: _inter(vh.textSecondary, 7.8, FontWeight.w500),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      text,
                      style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                    ),
                  ],
                ),
              ),
              Icon(Icons.close_rounded, size: 16, color: vh.textSecondary),
            ],
          ),
        );

    return _SettingsPage(
      title: 'Language · States',
      subtitle: 'Search, empty result and applied confirmation',
      children: [
        search('fr', active: true),
        const SizedBox(height: 9),
        _LanguageResults(
          languages: [
            for (final l in _languages)
              if (l.english == 'French') l,
          ],
          onTap: (_) => change(),
        ),
        const SizedBox(height: 12),
        search('xyz'),
        const _FieldHelp('No match · your current language stays active'),
        const SizedBox(height: 9),
        _NoLanguages(onClear: sample),
        const SizedBox(height: 12),
        _LanguageUpdated(
          language: _languages[2],
          onDone: () =>
              context.canPop() ? context.pop() : context.go(Routes.settings),
          onChange: change,
        ),
        const SizedBox(height: 16),
        _Panel(
          padding: const EdgeInsets.fromLTRB(13, 10, 11, 10),
          child: Row(
            children: [
              for (final alpha in const [0.4, 0.65, 1.0])
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    color: vh.brandBlue.withValues(alpha: alpha),
                    shape: BoxShape.circle,
                  ),
                ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Checking for new language packs…',
                  style: _inter(vh.textSecondary, 8.8, FontWeight.w500),
                ),
              ),
              _Tag('Syncing', vh.brandBlue, vh.bgSurfaceBlue),
            ],
          ),
        ),
      ],
    );
  }
}

/// Name, description and small print of each theme.
const _themes = [
  (
    ThemeMode.light,
    'White Mode',
    'The classic Vocalhive white design with brand blue, orange and gold.',
    'Bright and clear in daylight',
  ),
  (
    ThemeMode.dark,
    'Dark Mode',
    'A dark interface with readable text and soft contrast for low light.',
    'Easier on the eyes at night',
  ),
  (
    ThemeMode.system,
    'System Default',
    'Follows your device appearance setting and switches automatically.',
    "Uses your phone's dark theme setting",
  ),
];

String _themeName(ThemeMode mode) =>
    _themes.firstWhere((theme) => theme.$1 == mode).$2;

// GS07 · Appearance & Theme, with the GS08 sheet (390 x 844).
class AppearanceScreen extends ConsumerStatefulWidget {
  const AppearanceScreen({super.key});

  @override
  ConsumerState<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends ConsumerState<AppearanceScreen> {
  late var _choice = ref.read(themeModeProvider);
  var _applying = false;

  void _followDevice(bool on) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    setState(
      () => _choice = on
          ? ThemeMode.system
          : isDark
              ? ThemeMode.dark
              : ThemeMode.light,
    );
  }

  Future<void> _apply() async {
    if (_applying) return;
    _applying = true;
    await ref.read(appPreferencesProvider.notifier).setThemeMode(_choice);
    // Let the colours finish changing, so the sheet opens in the new theme.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _applying = false;
    if (!mounted) return;
    final showApp = await showVhSheet<bool>(
      context: context,
      builder: (_) => _ThemeSheet(_choice),
    );
    if (showApp == true && mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(themeModeProvider);
    final followsDevice = _choice == ThemeMode.system;

    return _SettingsPage(
      title: 'Appearance & Theme',
      subtitle: 'Choose how Vocalhive looks on this device',
      children: [
        for (final (mode, name, details, smallPrint) in _themes)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ThemeCard(
              mode: mode,
              name: name,
              details: details,
              smallPrint: smallPrint,
              selected: mode == _choice,
              active: mode == saved,
              onTap: () => setState(() => _choice = mode),
            ),
          ),
        const SizedBox(height: 4),
        _BlueNote(
          title: 'Applies to every module',
          lines: const [
            'Music Studio, Wallet, Live, VR Contest, Profile and Settings.',
          ],
        ),
        const SizedBox(height: 12),
        _RowGroup([
          _SwitchRow(
            icon: Icons.sync_rounded,
            title: 'System Default is ${followsDevice ? 'ON' : 'OFF'}',
            subtitle: 'Switches between light and dark with your device',
            value: followsDevice,
            onChanged: _followDevice,
          ),
        ]),
        const SizedBox(height: 16),
        _GoldButton(
          label: 'Apply Theme',
          icon: Icons.check_rounded,
          onPressed: _apply,
        ),
        const SizedBox(height: 14),
        const _FootNote('Your theme choice is saved between app sessions.'),
      ],
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.mode,
    required this.name,
    required this.details,
    required this.smallPrint,
    required this.selected,
    required this.active,
    required this.onTap,
  });
  final ThemeMode mode;
  final String name;
  final String details;
  final String smallPrint;

  /// Picked on this page, but not always applied yet.
  final bool selected;

  /// The theme in use now.
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: selected ? vh.bgSurfaceBlue : vh.bgBase,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? vh.brandBlue : vh.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 18, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CustomPaint(
                    size: const Size(78, 86),
                    painter: _ThemePainter(mode),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 86),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    name,
                                    style: _inter(
                                      vh.textPrimary,
                                      11.5,
                                      FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (active) ...[
                                  const SizedBox(width: 8),
                                  const _Tag('Active', _online, _paleGreen),
                                ],
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              details,
                              style: _inter(
                                vh.textSecondary,
                                8.8,
                                FontWeight.w400,
                              ).copyWith(height: 1.4),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            smallPrint,
                            style: _inter(
                              vh.textSecondary,
                              8,
                              FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: vh.bgBase,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? vh.brandBlue : vh.border,
                      width: selected ? 4.5 : 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small picture of the app in one theme, or split in two for System.
class _ThemePainter extends CustomPainter {
  const _ThemePainter(this.mode);
  final ThemeMode mode;

  void _draw(Canvas canvas, Size size, {required bool dark}) {
    void box(double x, double y, double w, double h, double radius, Color c) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, w, h),
            Radius.circular(radius),
          ),
          Paint()..color = c,
        );
    final panel = dark ? const Color(0xFF16203A) : _white;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = dark ? const Color(0xFF0B1224) : const Color(0xFFF1F5FD),
    );
    box(4, 7, 70, 9, 3, panel);
    box(6, 23, 66, 22, 4, panel);
    box(6, 50, 30, 6, 3, const Color(0xFF3B82F6));
    box(6, 60, 44, 4, 2, const Color(0xFFC9D4EE));
    box(6, 70, 24, 8, 4, const Color(0xFFF59E0B));
    box(46, 70, 26, 8, 4, const Color(0xFF1558E8));
  }

  @override
  void paint(Canvas canvas, Size size) {
    _draw(canvas, size, dark: mode == ThemeMode.dark);
    if (mode != ThemeMode.system) return;
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(size.width / 2, 0, size.width, size.height),
      );
    _draw(canvas, size, dark: true);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ThemePainter oldDelegate) => oldDelegate.mode != mode;
}

/// GS08 · "Theme updated". Returns true for the preview button.
class _ThemeSheet extends StatelessWidget {
  const _ThemeSheet(this.mode);
  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final name = _themeName(mode);
    void close([bool showApp = false]) => Navigator.of(context).pop(showApp);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 9, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: vh.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(
              height: 56,
              child: Stack(
                children: [
                  const Align(
                    alignment: Alignment.bottomCenter,
                    child: _RoundIcon(
                      Icons.check_rounded,
                      size: 46,
                      color: _online,
                      background: _paleGreen,
                    ),
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: Material(
                      color: vh.bgSurface,
                      shape: const CircleBorder(),
                      child: _IconTap(
                        icon: Icons.close_rounded,
                        label: 'Close',
                        color: vh.textPrimary,
                        onTap: close,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Theme updated',
              textAlign: TextAlign.center,
              style: _inter(vh.textPrimary, 14, FontWeight.w700),
            ),
            const SizedBox(height: 5),
            Text(
              '$name is now active across Vocalhive. You can switch back at '
              'any time.',
              textAlign: TextAlign.center,
              style: _inter(vh.textSecondary, 8.8, FontWeight.w400),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _Panel(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                child: _KeyValues([
                  ('Theme', name, vh.brandBlue),
                  ('Saved to', 'This device', null),
                  (
                    'System Default',
                    mode == ThemeMode.system ? 'On' : 'Off',
                    null,
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            const _FootNote(
              'You can change this in General Settings > Appearance & Theme.',
            ),
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(
                  child: _GoldButton(
                    label: 'Done',
                    icon: Icons.check_rounded,
                    onPressed: close,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SoftButton(
                    label: mode == ThemeMode.system
                        ? 'Preview Theme'
                        : 'Preview $name',
                    height: 44,
                    onPressed: () => close(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
