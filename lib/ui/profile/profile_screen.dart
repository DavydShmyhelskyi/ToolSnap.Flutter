import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/strings.dart';
import '../core/theme.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/language_repository.dart';
import '../../data/repositories/app_icon_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/sync/local_store.dart';
import '../../routing/routes.dart';
import '../../utils/password.dart';
import '../core/app_drawer.dart';
import '../core/notification_bell.dart';
import 'profile_view_model.dart';
import '../core/widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileViewModel _viewModel;
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = ProfileViewModel(
      auth: context.read(),
      settings: context.read(),
      users: context.read(),
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = await _viewModel.changePassword(_current.text, _next.text);
    if (error == null) {
      TextInput.finishAutofillContext();
      _current.clear();
      _next.clear();
      _confirm.clear();
    }
    messenger.showSnackBar(SnackBar(content: Text(error ?? S.passwordChanged)));
  }

  Future<void> _logout() async {
    final pending = context.read<LocalStore>().pendingCount;
    if (pending > 0) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(S.logoutPendingTitle),
          content: Text(S.logoutPendingText(pending)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(S.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(S.signOut),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    await _viewModel.logout();
  }

  Widget _passwordField(
    TextEditingController controller,
    String label,
    String? Function(String value) validate, [
    String hint = AutofillHints.newPassword,
  ]) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      obscureText: true,
      autofillHints: [hint],
      decoration: InputDecoration(label: FieldLabel(label)),
      validator: (value) =>
          (value == null || value.isEmpty) ? S.fieldRequired : validate(value),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(S.profileTitle),
        actions: const [NotificationBell()],
      ),
      drawer: const AppDrawer(),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final viewModel = _viewModel;
          final user = viewModel.user;
          // Після виходу користувача вже немає, а екран ще закривається.
          if (user == null) return const SizedBox.shrink();
          final textTheme = Theme.of(context).textTheme;

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              ListTile(
                title: Text(user.fullName, style: textTheme.headlineSmall),
                subtitle: Text(user.loginName),
              ),
              ListTile(
                title: Text(S.role),
                trailing: Text(S.roleTitle(user.role)),
              ),
              if (user.email != null)
                ListTile(
                  title: Text(S.emailConfirmed),
                  trailing: Text(user.emailConfirmed ? S.yes : S.no),
                ),
              ListTile(
                title: Text(S.accountStatus),
                trailing: Text(user.isActive ? S.active : S.inactive),
              ),
              if (user.role == 'owner' &&
                  context.watch<SubscriptionRepository>().canCreate)
                ExpansionTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: Text(S.adminPanel),
                  subtitle: SelectableText(
                    context.watch<SubscriptionRepository>().adminPanelUrl ??
                        S.adminPanelNoUrl,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [Text(S.adminPanelHow)],
                ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(S.theme, style: textTheme.titleSmall),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: _segment(S.themeLight),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: _segment(S.themeDark),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: _segment(S.themeSystem),
                    ),
                  ],
                  selected: {viewModel.themeMode},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) =>
                      viewModel.setThemeMode(selection.first),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(S.languageTitle, style: textTheme.titleSmall),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<String>(
                  segments: [
                    for (final code in LanguageRepository.codes)
                      ButtonSegment(
                        value: code,
                        label: _segment(LanguageRepository.names[code]!),
                      ),
                  ],
                  selected: {context.watch<LanguageRepository>().code},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) => context
                      .read<LanguageRepository>()
                      .choose(selection.first),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(S.headerColor, style: textTheme.titleSmall),
              ),
              const _HeaderColors(),
              // Вхід у панель і підписка — тут, а не в боковому меню.
              if (const [
                    'owner',
                    'admin',
                    'appdeveloper',
                  ].contains(user.role) &&
                  !context.watch<AuthRepository>().inShowcase &&
                  !context.watch<LocalStore>().demo)
                ListTile(
                  leading: const Icon(Icons.computer_outlined),
                  title: Text(S.menuAdminLogin),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.adminLogin),
                ),
              // Лише для розробника застосунку — хоч би від чийого імені йшов показ.
              if (context.watch<AuthRepository>().account?.isDeveloper ?? false)
                ListTile(
                  leading: const Icon(Icons.slideshow),
                  title: Text(S.showcaseTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.showcase),
                ),
              if (user.role == 'owner' &&
                  !context.watch<AuthRepository>().inShowcase)
                ListTile(
                  leading: const Icon(Icons.workspace_premium_outlined),
                  title: Text(S.menuSubscription),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.subscription),
                ),
              if (context.read<AppIconRepository>().isSupported)
                ListTile(
                  leading: const Icon(Icons.apps_outlined),
                  title: Text(S.appIconTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.appIcon),
                ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(S.quickLogin, style: textTheme.titleSmall),
              ),
              ListTile(
                leading: const Icon(Icons.pin_outlined),
                title: Text(S.pinChangeAction),
                onTap: () => context.push(Routes.pinSetup),
              ),
              if (viewModel.biometricAvailable)
                SwitchListTile(
                  secondary: const Icon(Icons.fingerprint),
                  title: Text(S.biometricLogin),
                  value: viewModel.biometricEnabled,
                  onChanged: viewModel.setBiometricEnabled,
                ),
              if (!context.watch<AuthRepository>().inShowcase)
                ExpansionTile(
                  title: Text(S.changePassword),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    AutofillGroup(
                      onDisposeAction: AutofillContextAction.cancel,
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _passwordField(
                              _current,
                              S.currentPassword,
                              (_) => null,
                              AutofillHints.password,
                            ),
                            _passwordField(
                              _next,
                              S.newPassword,
                              (value) => isStrongPassword(value)
                                  ? null
                                  : S.passwordTooShort,
                            ),
                            _passwordField(
                              _confirm,
                              S.confirmPassword,
                              (value) => value != _next.text
                                  ? S.passwordsDiffer
                                  : null,
                            ),
                            FilledButton.tonal(
                              onPressed: viewModel.changingPassword
                                  ? null
                                  : _changePassword,
                              child: Text(S.changePassword),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: Text(S.signOut),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Кружечки з готовими кольорами шапки; перший — стандартний.
class _HeaderColors extends StatelessWidget {
  const _HeaderColors();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsRepository>();

    Widget swatch(Color? color, String label) => Semantics(
      button: true,
      selected: settings.headerColor == color,
      label: label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          settings.setHeaderColor(color);
          context.read<LanguageRepository>().saveAccent(color);
        },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            // Обідок: темний колір на темній темі інакше губиться.
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  color ??
                  Theme.of(context).colorScheme.surfaceContainerHighest,
              border: Border.all(color: Theme.of(context).colorScheme.outline),
            ),
            child: settings.headerColor == color
                ? Icon(
                    Icons.check,
                    size: 18,
                    color: color == null ? null : Colors.white,
                  )
                : null,
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Wrap(
        children: [
          swatch(null, S.headerColorDefault),
          for (final (index, color) in AppTheme.headerColors.indexed)
            swatch(color, '${S.headerColor} ${index + 1}'),
        ],
      ),
    );
  }
}

/// Підпис кнопки з кількох сегментів: не переноситься посеред слова.
Widget _segment(String text) =>
    FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
