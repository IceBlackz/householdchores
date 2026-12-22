import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/house.dart';
import '../../providers/house_provider.dart';
import 'house_form_screen.dart';

/// Lists the configured houses (servers) and switches between them.
class ConfigurationScreen extends StatelessWidget {
  const ConfigurationScreen({super.key});

  Future<void> _deleteHouse(BuildContext context, House house) async {
    final l10n = AppLocalizations.of(context)!;
    final houseProvider = context.read<HouseProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteHouse),
        content: Text(l10n.deleteHouseConfirm(house.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await houseProvider.deleteHouse(house.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.houseDeleted)));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.deleteHouseFailed(e.toString()))),
      );
    }
  }

  void _openForm(BuildContext context, {House? house}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => HouseFormScreen(house: house)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final houseProvider = context.watch<HouseProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final houses = houseProvider.houses;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.houseConfiguration)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.addHouse),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          if (houses.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l10n.housesHint),
            ),
          for (final house in houses)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                selected: house.id == houseProvider.activeHouseId,
                leading: Icon(
                  house.id == houseProvider.activeHouseId
                      ? Icons.check_circle
                      : Icons.home_outlined,
                  color: house.id == houseProvider.activeHouseId
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                title: Text(house.name),
                subtitle: Text(house.url),
                onTap: () => houseProvider.switchHouse(house.id),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _openForm(context, house: house),
                      tooltip: l10n.edit,
                    ),
                    if (houses.length > 1)
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _deleteHouse(context, house),
                        tooltip: l10n.delete,
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
