package com.dexterous.flutterlocalnotifications;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

import androidx.annotation.Keep;

/**
 * Rebuilds scheduled notification alarms when the wall clock or device time
 * zone changes, even if Qadaa has not been opened since the change.
 *
 * This intentionally lives in the plugin package so it can invoke the
 * package-private rescheduleNotifications API of the pinned plugin release.
 */
@Keep
public final class QadaaTimeChangeReceiver extends BroadcastReceiver {
  @Override
  public void onReceive(Context context, Intent intent) {
    if (intent == null) {
      return;
    }
    String action = intent.getAction();
    if (Intent.ACTION_TIME_CHANGED.equals(action)
        || Intent.ACTION_TIMEZONE_CHANGED.equals(action)) {
      FlutterLocalNotificationsPlugin.rescheduleNotifications(context);
    }
  }
}
