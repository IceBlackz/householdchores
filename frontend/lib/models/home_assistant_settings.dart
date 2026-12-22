/// Only admins can read these, because anyone with the URL can call it.
class HomeAssistantSettings {
  const HomeAssistantSettings({
    this.dueDigestEnabled = false,
    this.webhookUrl = '',
  });

  static const settingsKey = 'home_assistant';

  final bool dueDigestEnabled;
  final String webhookUrl;

  HomeAssistantSettings copyWith({bool? dueDigestEnabled, String? webhookUrl}) {
    return HomeAssistantSettings(
      dueDigestEnabled: dueDigestEnabled ?? this.dueDigestEnabled,
      webhookUrl: webhookUrl ?? this.webhookUrl,
    );
  }

  factory HomeAssistantSettings.fromMap(Map<String, dynamic> map) {
    return HomeAssistantSettings(
      dueDigestEnabled: map['dueDigestEnabled'] as bool? ?? false,
      webhookUrl: map['webhookUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'dueDigestEnabled': dueDigestEnabled,
    'webhookUrl': webhookUrl,
  };
}
