import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/house_provider.dart';
import '../../services/auth_service.dart';
import '../../services/version_service.dart';
import '../configuration/configuration_screen.dart';
import '../configuration/house_form_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../../widgets/update_banner.dart';
import '../install/install_guide_screen.dart';
import '../../widgets/error_snack_bar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  bool _isLoading = false;
  bool _passwordVisible = false;
  VersionCheckResult? _versionResult;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isLoading) return;

    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isLoading = true;
      _versionResult = null;
    });
    final l10n = AppLocalizations.of(context)!;
    final url = context.read<HouseProvider>().activeHouseUrl;

    final versionResult = await VersionService.checkCompatibility(url);
    if (!mounted) return;

    if (versionResult.isBlocking) {
      setState(() {
        _isLoading = false;
        _versionResult = versionResult;
      });
      return;
    }

    if (versionResult.status == VersionStatus.endpointNotFound ||
        versionResult.status == VersionStatus.checkFailed) {
      final proceed = await _showVersionWarningDialog(versionResult);
      if (!mounted) return;
      if (!proceed) {
        setState(() => _isLoading = false);
        return;
      }
    }

    try {
      await context.read<AuthService>().login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      TextInput.finishAutofillContext(shouldSave: true);
      final name = context.read<AuthService>().currentUserName ?? 'User';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.welcomeBack(name))));
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          errorSnackBar(switch (e.failure) {
            AuthFailure.invalidCredentials => l10n.incorrectCredentials,
            AuthFailure.unreachable => l10n.cannotConnect,
            AuthFailure.tooManyAttempts => l10n.tooManyAttempts,
            AuthFailure.other => l10n.loginFailed(e.message),
          }),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.loginFailed(e.toString()))));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<bool> _showVersionWarningDialog(VersionCheckResult result) async {
    final l10n = AppLocalizations.of(context)!;
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                const SizedBox(width: 8),
                Text(l10n.versionWarningTitle),
              ],
            ),
            content: Text(
              result.status == VersionStatus.endpointNotFound
                  ? l10n.versionEndpointNotFound
                  : l10n.versionCheckFailed,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(l10n.continueAnyway),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// Each house keeps its own login, so another house may already be signed in.
  void _openSavedSession() {
    if (!context.read<AuthService>().isLoggedIn) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const DashboardScreen()),
    );
  }

  Widget _buildConnectCard(AppLocalizations l10n, HouseProvider houses) {
    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.connectTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(l10n.connectBody),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => HouseFormScreen(house: houses.activeHouse),
                ),
              ),
              icon: const Icon(Icons.link),
              label: Text(l10n.connectButton),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVersionBanner(AppLocalizations l10n) {
    final result = _versionResult;
    if (result == null || !result.isBlocking) return const SizedBox.shrink();
    final isAppOld = result.status == VersionStatus.appTooOld;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.onErrorContainer,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAppOld ? l10n.appTooOld : l10n.serverTooOld,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isAppOld
                      ? l10n.appTooOldDetail(
                          AppConfig.appVersion,
                          result.serverVersion ?? '?',
                        )
                      : l10n.serverTooOldDetail(
                          result.serverVersion ?? '?',
                          AppConfig.appVersion,
                        ),
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final houseProvider = context.watch<HouseProvider>();
    // A phone can never reach a server at its own localhost.
    final needsServer =
        !kIsWeb && houseProvider.activeHouseUrl.contains('127.0.0.1');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.householdLogin),
        actions: [
          if (houseProvider.houses.length > 1)
            PopupMenuButton<String>(
              tooltip: l10n.switchHouse,
              icon: const Icon(Icons.home_outlined),
              onSelected: (houseId) async {
                await context.read<HouseProvider>().switchHouse(houseId);
                if (!context.mounted) return;
                setState(() => _versionResult = null);
                _openSavedSession();
              },
              itemBuilder: (_) => houseProvider.houses
                  .map(
                    (house) => PopupMenuItem(
                      value: house.id,
                      child: Row(
                        children: [
                          Icon(
                            Icons.home,
                            color: house.id == houseProvider.activeHouseId
                                ? Colors.teal
                                : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(house.name)),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l10n.houseConfiguration,
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ConfigurationScreen(),
                ),
              );
              if (mounted) _openSavedSession();
            },
          ),
          IconButton(
            icon: const Icon(Icons.install_mobile),
            tooltip: l10n.installApp,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InstallGuideScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  Consumer<HouseProvider>(
                    builder: (_, hp, _) => Text(
                      hp.activeHouse?.name ?? l10n.householdChores,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    houseProvider.activeHouseUrl,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (needsServer) _buildConnectCard(l10n, houseProvider),
                  _buildVersionBanner(l10n),
                  if (_versionResult?.status == VersionStatus.appTooOld)
                    UpdateBanner(
                      serverUrl: houseProvider.activeHouseUrl,
                      isRequired: true,
                    ),
                  AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            key: const ValueKey('login-username-field'),
                            controller: _emailController,
                            focusNode: _emailFocusNode,
                            decoration: InputDecoration(labelText: l10n.email),
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.username],
                            autocorrect: false,
                            textInputAction: TextInputAction.next,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? l10n.requiredField
                                : null,
                            onFieldSubmitted: (_) =>
                                _passwordFocusNode.requestFocus(),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const ValueKey('login-password-field'),
                            controller: _passwordController,
                            focusNode: _passwordFocusNode,
                            decoration: InputDecoration(
                              labelText: l10n.password,
                              suffixIcon: IconButton(
                                tooltip: _passwordVisible
                                    ? l10n.hidePassword
                                    : l10n.showPassword,
                                icon: Icon(
                                  _passwordVisible
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () => setState(() {
                                  _passwordVisible = !_passwordVisible;
                                }),
                              ),
                            ),
                            obscureText: !_passwordVisible,
                            enableSuggestions: false,
                            autocorrect: false,
                            autofillHints: const [AutofillHints.password],
                            textInputAction: TextInputAction.done,
                            validator: (value) => value == null || value.isEmpty
                                ? l10n.requiredField
                                : null,
                            onFieldSubmitted: (_) => _login(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  _isLoading
                      ? const CircularProgressIndicator()
                      : SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.all(14),
                            ),
                            onPressed: _login,
                            child: Text(l10n.login),
                          ),
                        ),
                  const SizedBox(height: 12),
                  Text(
                    '${l10n.appVersionLabel}${AppConfig.appVersion}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
