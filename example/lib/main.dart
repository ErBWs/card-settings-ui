import 'package:card_settings_ui/card_settings_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

void main() {
  runApp(const MyApp());
}

enum _CategoryId { general, security, subtitle }

const List<SettingsCategoryGroup<_CategoryId>> _categoryGroups = [
  SettingsCategoryGroup(
    title: 'Preferences',
    categories: [
      SettingsCategory(
        id: _CategoryId.general,
        title: 'General',
        description: 'Email density and display',
        icon: Icons.tune_rounded,
      ),
      SettingsCategory(
        id: _CategoryId.security,
        title: 'Security',
        description: 'PIN and biometric unlock',
        icon: Icons.security_rounded,
      ),
    ],
  ),
  SettingsCategoryGroup(
    title: 'Playback',
    categories: [
      SettingsCategory(
        id: _CategoryId.subtitle,
        title: 'Subtitle',
        description: 'Language and text size',
        icon: Icons.subtitles_rounded,
      ),
    ],
  ),
];

_CategoryId _categoryForPath(String path) {
  if (path.startsWith('/security')) return _CategoryId.security;
  if (path.startsWith('/subtitle')) return _CategoryId.subtitle;
  return _CategoryId.general;
}

class DemoSettingsState extends ChangeNotifier {
  bool darkMode = false;
  String displayName = '';
  String density = densityList[0];
  List<bool?> securityItem = [false, false, false];
  bool isEnabled = true;
  String subtitleLanguage = subtitleLanguages[0];
  double size = 12.0;

  void update(VoidCallback fn) {
    fn();
    notifyListeners();
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final DemoSettingsState _state = DemoSettingsState();

  late final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          final path = state.uri.path;
          final selectedId = _categoryForPath(path);
          final isSecondary = path == '/subtitle/language';

          return SettingsAdaptiveLayout<_CategoryId>(
            title: const Text('Settings'),
            groups: _categoryGroups,
            selectedId: selectedId,
            showDetailBackButton: isSecondary,
            onCategorySelected: (id) {
              if (id == _CategoryId.general && path == '/') {
                return;
              }
              final target = '/${id.name}';
              if (path != target) {
                context.go(target);
              }
            },
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) {
              if (SettingsPaneScope.isEmbedded(context)) {
                return GeneralSettingsPage(state: _state);
              }
              return Scaffold(
                appBar: AppBar(title: const Text('Settings')),
                body: SettingsCategoryList<_CategoryId>(
                  groups: _categoryGroups,
                  onCategorySelected: (id) => context.go('/${id.name}'),
                ),
              );
            },
            routes: [
              GoRoute(
                path: 'general',
                builder: (context, state) => GeneralSettingsPage(state: _state),
              ),
              GoRoute(
                path: 'security',
                builder: (context, state) =>
                    SecuritySettingsPage(state: _state),
              ),
              GoRoute(
                path: 'subtitle',
                builder: (context, state) =>
                    SubtitleSettingsPage(state: _state),
                routes: [
                  GoRoute(
                    path: 'language',
                    builder: (context, state) =>
                        SubtitleLanguagePage(state: _state),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return MaterialApp.router(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
          ),
          themeMode: _state.darkMode ? ThemeMode.dark : ThemeMode.light,
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
        );
      },
    );
  }
}

class GeneralSettingsPage extends StatelessWidget {
  const GeneralSettingsPage({required this.state, super.key});

  final DemoSettingsState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return SettingsDetailScaffold(
          title: const Text('General'),
          subtitle: const Text('Email density and display'),
          actions: [
            IconButton(
              icon: const Icon(Icons.restore_rounded),
              tooltip: 'Reset defaults',
              onPressed: () => state.update(() {
                state.darkMode = false;
                state.displayName = '';
                state.density = densityList[0];
              }),
            ),
          ],
          body: SettingsList(
            maxWidth: 800,
            sections: [
              SettingsSection(
                title: const Text('Appearance'),
                tiles: [
                  SettingsTile.switchTile(
                    leading: const Icon(Icons.dark_mode_rounded),
                    title: const Text('Dark mode'),
                    initialValue: state.darkMode,
                    onToggle: (value) => state.update(
                      () => state.darkMode = value ?? !state.darkMode,
                    ),
                  ),
                  SettingsTile.textField(
                    leading: const Icon(Icons.badge_rounded),
                    title: const Text('Display name'),
                    hintText: 'Enter your name',
                    initialText: state.displayName,
                    onChanged: (value) =>
                        state.update(() => state.displayName = value),
                  ),
                ],
              ),
              SettingsSection(
                title: const Text('Email density'),
                tiles: densityList
                    .map(
                      (e) => SettingsTile<String>.radioTile(
                        title: Text(e),
                        radioValue: e,
                        groupValue: state.density,
                        onChanged: (String? value) {
                          if (value != null) {
                            state.update(() => state.density = value);
                          }
                        },
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SecuritySettingsPage extends StatelessWidget {
  const SecuritySettingsPage({required this.state, super.key});

  final DemoSettingsState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return SettingsDetailScaffold(
          title: const Text('Security'),
          subtitle: const Text('PIN and biometric unlock'),
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline_rounded),
              tooltip: 'Security info',
              onPressed: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text('Security settings are stored locally.'),
                    ),
                  );
              },
            ),
          ],
          body: SettingsList(
            maxWidth: 800,
            sections: [
              SettingsSection(
                tiles: <SettingsTile>[
                  SettingsTile.checkboxTile(
                    onToggle: (value) => state.update(() {
                      state.securityItem[0] =
                          value ?? !(state.securityItem[0] ?? false);
                    }),
                    initialValue: state.securityItem[0],
                    leading: const Icon(Icons.dialpad),
                    title: const Text('PIN'),
                    description: const Text('Allow user log in with PIN'),
                  ),
                  SettingsTile.checkboxTile(
                    onToggle: (value) => state.update(() {
                      state.securityItem[2] =
                          value ?? !(state.securityItem[2] ?? false);
                    }),
                    initialValue: state.securityItem[2],
                    leading: const Icon(Icons.fingerprint),
                    title: const Text('Fingerprint'),
                    description:
                        const Text('Allow user log in with fingerprint'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class SubtitleSettingsPage extends StatelessWidget {
  const SubtitleSettingsPage({required this.state, super.key});

  final DemoSettingsState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return SettingsDetailScaffold(
          title: const Text('Subtitle'),
          subtitle: const Text('Language and text size'),
          actions: [
            IconButton(
              icon: const Icon(Icons.restore_rounded),
              tooltip: 'Reset subtitle settings',
              onPressed: () => state.update(() {
                state.isEnabled = true;
                state.subtitleLanguage = subtitleLanguages[0];
                state.size = 12.0;
              }),
            ),
          ],
          body: SettingsList(
            maxWidth: 800,
            sections: [
              SettingsSection(
                bottomInfo: const Text('Change font size'),
                tiles: <SettingsTile>[
                  SettingsTile.switchTile(
                    onToggle: (value) => state.update(
                      () => state.isEnabled = value ?? !state.isEnabled,
                    ),
                    initialValue: state.isEnabled,
                    leading: const Icon(Icons.subtitles),
                    title: const Text('Enable subtitle'),
                  ),
                  SettingsTile.navigation(
                    onPressed: (context) => context.go('/subtitle/language'),
                    title: const Text('Subtitle Language'),
                    description: Text(state.subtitleLanguage),
                  ),
                  SettingsTile.slider(
                    title: const Text('Subtitle size'),
                    value: state.size,
                    min: 10,
                    max: 15,
                    divisions: 5,
                    valueLabel: '${state.size.toStringAsFixed(0)}px',
                    onChanged: (value) =>
                        state.update(() => state.size = value),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class SubtitleLanguagePage extends StatelessWidget {
  const SubtitleLanguagePage({required this.state, super.key});

  final DemoSettingsState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return SettingsDetailScaffold(
          title: const Text('Subtitle Language'),
          subtitle: Text('Current: ${state.subtitleLanguage}'),
          body: SettingsList(
            maxWidth: 800,
            sections: [
              SettingsSection(
                title: const Text('Select language'),
                tiles: subtitleLanguages
                    .map(
                      (lang) => SettingsTile<String>.radioTile(
                        title: Text(lang),
                        radioValue: lang,
                        groupValue: state.subtitleLanguage,
                        onChanged: (value) {
                          if (value != null) {
                            state.update(() => state.subtitleLanguage = value);
                          }
                        },
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

const List<String> densityList = [
  'Default',
  'Compact',
];

const List<String> subtitleLanguages = [
  'English',
  '简体中文',
  '日本語',
];
