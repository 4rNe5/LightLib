package dev.arne5.lightlib

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build

/**
 * Work the reader started and waits for - books downloading, a batch of
 * books translated by Claude - as an ongoing notification that Android 16
 * may show as a Live Update (on the lock screen, the status bar chip; on
 * Samsung's One UI 8, the Now Bar). Before Android 16 it is an ordinary
 * ongoing notification with a progress bar.
 *
 * What Android asks of a Live Update: ongoing, a title, no custom view,
 * not colorized, a channel above IMPORTANCE_MIN, and the app asking for
 * promotion (`android.requestPromotedOngoing`) with
 * POST_PROMOTED_NOTIFICATIONS. The reader can turn it off per app in the
 * system settings; [canPromote] says whether it is allowed now.
 */
object LiveUpdates {
    private const val CHANNEL = "live_updates"

    /** `Notification.EXTRA_REQUEST_PROMOTED_ONGOING` (not in the API 36 stubs). */
    private const val EXTRA_REQUEST_PROMOTED = "android.requestPromotedOngoing"

    private fun manager(context: Context) =
        context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    fun canPromote(context: Context): Boolean =
        Build.VERSION.SDK_INT >= 36 && manager(context).canPostPromotedNotifications()

    private fun channel(context: Context, name: String) {
        val channel = NotificationChannel(CHANNEL, name, NotificationManager.IMPORTANCE_DEFAULT)
        channel.setSound(null, null)
        channel.enableVibration(false)
        channel.setShowBadge(false)
        manager(context).createNotificationChannel(channel)
    }

    /**
     * Posts or updates [id]. [progress] of [max] (max 0: not known yet);
     * [shortText] is what the status bar chip shows ("45%"), [icon] the
     * drawable's name.
     */
    fun show(
        context: Context, id: Int, channelName: String, title: String, text: String,
        shortText: String?, progress: Int, max: Int, icon: String,
    ) {
        channel(context, channelName)
        val iconId = context.resources.getIdentifier(icon, "drawable", context.packageName)
            .takeIf { it != 0 } ?: R.drawable.ic_stat_download
        val open = PendingIntent.getActivity(
            context, id,
            Intent(context, MainActivity::class.java)
                .setAction(HomeWidgets.ACTION_OPEN)
                .putExtra(HomeWidgets.EXTRA_LIBRARY, true)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val builder = Notification.Builder(context, CHANNEL)
            .setSmallIcon(iconId)
            .setContentTitle(title)
            .setContentText(text)
            .setContentIntent(open)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setCategory(Notification.CATEGORY_PROGRESS)
        if (Build.VERSION.SDK_INT >= 36) {
            val style = Notification.ProgressStyle()
            if (max > 0) {
                style.addProgressSegment(Notification.ProgressStyle.Segment(max))
                style.setProgress(progress.coerceIn(0, max))
            } else {
                style.setProgressIndeterminate(true)
            }
            builder.setStyle(style)
            if (!shortText.isNullOrEmpty()) builder.setShortCriticalText(shortText)
            builder.extras.putBoolean(EXTRA_REQUEST_PROMOTED, true)
        } else {
            builder.setProgress(max, progress.coerceIn(0, max.coerceAtLeast(0)), max <= 0)
        }
        manager(context).notify(id, builder.build())
    }

    fun cancel(context: Context, id: Int) = manager(context).cancel(id)
}
