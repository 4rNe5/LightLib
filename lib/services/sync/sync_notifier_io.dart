// The phone: sync's progress and result as a system notification (the
// download notifications' plugin, a channel of its own).

// Package imports:
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Project imports:
import 'package:openlib/services/download_notification.dart';
import 'package:openlib/services/platform_utils.dart';
import 'package:openlib/services/sync/sync_notifier.dart';

SyncNotifier createSyncNotifier() =>
    PlatformUtils.isAndroid ? AndroidSyncNotifier() : SilentSyncNotifier();

SyncNotifier createBatchTranslationNotifier() => PlatformUtils.isAndroid
    ? AndroidSyncNotifier(
        id: 7200,
        channel: 'batch_translation_channel',
        channelName: 'Batch translation',
        channelDescription: "Claude's batch translation: progress",
        doneChannel: 'batch_translation_done_channel',
        doneChannelName: 'Batch translation finished',
        doneChannelDescription: "Claude's batch translation: books done",
      )
    : SilentSyncNotifier();

class AndroidSyncNotifier implements SyncNotifier {
  AndroidSyncNotifier({
    int id = 7100,
    this.channel = 'sync_channel',
    this.channelName = 'Sync',
    this.channelDescription = 'Sync with LightLib on the web: progress',
    this.doneChannel = 'sync_done_channel',
    this.doneChannelName = 'Sync finished',
    this.doneChannelDescription = 'Sync with LightLib on the web: results',
  }) : _id = id;

  final int _id;
  final String channel, channelName, channelDescription;
  final String doneChannel, doneChannelName, doneChannelDescription;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> _ready() => DownloadNotificationService().initialize();

  @override
  void askPermission() {
    // Asked for at the app's start (with the download notifications).
  }

  @override
  Future<void> progress({
    required String title,
    required String text,
    required int done,
    required int total,
  }) async {
    try {
      await _ready();
      await _plugin.show(
        id: _id,
        title: title,
        body: text,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel,
            channelName,
            channelDescription: channelDescription,
            importance: Importance.low,
            priority: Priority.low,
            showProgress: true,
            maxProgress: total > 0 ? total : 1,
            progress: total > 0 ? done.clamp(0, total) : 0,
            indeterminate: total <= 0,
            ongoing: true,
            autoCancel: false,
            onlyAlertOnce: true,
            playSound: false,
            enableVibration: false,
            icon: '@drawable/ic_stat_sync',
          ),
        ),
      );
    } catch (_) {
      // No notifications (not allowed, not ready): the settings still show
      // how the run went.
    }
  }

  @override
  Future<void> finished({required String title, required String text}) async {
    try {
      await _ready();
      await _plugin.show(
        id: _id,
        title: title,
        body: text,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            doneChannel,
            doneChannelName,
            channelDescription: doneChannelDescription,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            ongoing: false,
            autoCancel: true,
            playSound: false,
            enableVibration: false,
            icon: '@drawable/ic_stat_sync',
            styleInformation:
                BigTextStyleInformation(text, contentTitle: title),
          ),
        ),
      );
    } catch (_) {}
  }

  @override
  Future<void> clear() async {
    try {
      await _plugin.cancel(id: _id);
    } catch (_) {}
  }
}
