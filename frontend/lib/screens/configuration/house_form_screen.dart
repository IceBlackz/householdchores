import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/house.dart';
import '../../providers/house_provider.dart';
import '../../services/connection_validator.dart';

/// Adds a house, or edits [house]. Saving checks that the server answers.
class HouseFormScreen extends StatefulWidget {
  const HouseFormScreen({super.key, this.house});

  final House? house;

  @override
  State<HouseFormScreen> createState() => _HouseFormScreenState();
}

class _HouseFormScreenState extends State<HouseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _urlController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final house = widget.house;
    if (house == null) return;
    _nameController.text = house.name;
    // The built-in localhost address never works on a phone.
    if (!house.url.contains('127.0.0.1')) _urlController.text = house.url;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    final houseProvider = context.read<HouseProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final url = HouseProvider.normalizeUrl(_urlController.text)!;
    final name = _nameController.text.trim();

    setState(() => _isSaving = true);
    try {
      final reachable = await ConnectionValidator.validateHouse(
        url,
        retryLimit: 0,
      );
      if (!mounted) return;
      if (!reachable && !await _confirmUnverified(l10n)) return;

      final house = widget.house;
      if (house == null) {
        final newId = await houseProvider.addHouse(name: name, url: url);
        await houseProvider.switchHouse(newId);
      } else {
        await houseProvider.editHouse(house.id, name: name, url: url);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(house == null ? l10n.houseAdded : l10n.houseUpdated),
        ),
      );
      navigator.pop();
    } catch (e) {
      final message = e is ArgumentError ? '${e.message}' : e.toString();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.saveFailed(message)),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<bool> _confirmUnverified(AppLocalizations l10n) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.serverNotVerifiedTitle),
            content: Text(l10n.serverNotVerified),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(l10n.saveAnyway),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(l10n.edit),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.house == null ? l10n.addHouse : l10n.editHouse),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.connectBody),
            const SizedBox(height: 20),
            TextFormField(
              controller: _urlController,
              decoration: InputDecoration(
                labelText: l10n.serverUrl,
                hintText: l10n.enterServerUrlHint,
                prefixIcon: const Icon(Icons.link),
              ),
              keyboardType: TextInputType.url,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              validator: (v) => HouseProvider.normalizeUrl(v ?? '') == null
                  ? l10n.invalidUrlError
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.houseName,
                hintText: l10n.enterHouseNameHint,
                prefixIcon: const Icon(Icons.home_outlined),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
              child: _isSaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
