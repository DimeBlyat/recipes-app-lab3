import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/reminder_settings.dart';
import '../services/notification_service.dart';
import '../services/push_notification_service.dart';

/// Поставки за дневниот потсетник и тестирање на нотификациите.
class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({super.key});

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  final _notifications = NotificationService.instance;
  ReminderSettings? _settings;

  @override
  void initState() {
    super.initState();
    _notifications.loadSettings().then((s) {
      if (mounted) setState(() => _settings = s);
    });
  }

  Future<void> _update(ReminderSettings settings) async {
    setState(() => _settings = settings);
    await _notifications.saveSettings(settings);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(settings.enabled
            ? 'Потсетникот е закажан секој ден во ${settings.formattedTime}'
            : 'Дневниот потсетник е исклучен'),
      ));
  }

  Future<void> _pickTime() async {
    final current = _settings!;
    final picked = await showTimePicker(
      context: context,
      initialTime: current.time,
      helpText: 'Време за потсетникот',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      await _update(current.copyWith(time: picked, enabled: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    final token = PushNotificationService.instance.token;

    return Scaffold(
      appBar: AppBar(title: const Text('Нотификации')),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                if (!NotificationService.isSupported)
                  const ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text(
                        'Нотификациите работат само на Android и iOS уред/емулатор.'),
                  ),
                const _SectionHeader('Дневен потсетник (локална нотификација)'),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Рецепт на денот'),
                  subtitle: const Text(
                      'Секој ден потсетник да го видите рандом рецептот на денот'),
                  value: settings.enabled,
                  onChanged: (v) => _update(settings.copyWith(enabled: v)),
                ),
                ListTile(
                  enabled: settings.enabled,
                  leading: const Icon(Icons.schedule),
                  title: const Text('Време'),
                  trailing: Text(
                    settings.formattedTime,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  onTap: _pickTime,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.send_outlined),
                    label: const Text('Испрати тест нотификација сега'),
                    onPressed: _notifications.showTestNotification,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const _SectionHeader('Push нотификации (Firebase Cloud Messaging)'),
                const ListTile(
                  leading: Icon(Icons.campaign_outlined),
                  title: Text('Topic: ${PushNotificationService.dailyTopic}'),
                  subtitle: Text(
                      'Во Firebase конзолата → Messaging направете кампања кон овој '
                      'topic, со „Recurring“ распоред секој ден.'),
                ),
                ListTile(
                  leading: const Icon(Icons.key_outlined),
                  title: const Text('FCM токен на уредот'),
                  subtitle: Text(
                    token ?? 'Токенот не е достапен',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                  trailing: token == null
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.copy),
                          tooltip: 'Копирај',
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            await Clipboard.setData(ClipboardData(text: token));
                            messenger.showSnackBar(const SnackBar(
                                content: Text('Токенот е копиран')));
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;

  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
