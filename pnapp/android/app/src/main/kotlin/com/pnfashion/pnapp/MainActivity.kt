package com.pnfashion.pnapp

import android.Manifest
import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {

    private val galleryChannelName = "com.pnfashion.pnapp/gallery"
    private val sessionChannelName = "com.pnfashion.pnapp/session"
    private val notifChannelName = "com.pnfashion.pnapp/notifications"
    private val orderNotifChannelId = "pn_fashion_orders"
    private val pickImageRequestCode = 9042
    private val notifPermRequestCode = 9043
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        ensureOrderNotificationChannel()
        requestNotificationPermissionIfNeeded()

        // 1. Native Android Phone Photo Picker
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, galleryChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "pickImage") {
                    if (pendingResult != null) {
                        result.error("BUSY", "Image picker already open", null)
                        return@setMethodCallHandler
                    }
                    pendingResult = result
                    val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
                        type = "image/*"
                        addCategory(Intent.CATEGORY_OPENABLE)
                    }
                    startActivityForResult(
                        Intent.createChooser(intent, "Select Photo"),
                        pickImageRequestCode
                    )
                } else {
                    result.notImplemented()
                }
            }

        // 2. Native SharedPreferences Persistent Login Session
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, sessionChannelName)
            .setMethodCallHandler { call, result ->
                val prefs = getSharedPreferences("pn_fashion_session", Context.MODE_PRIVATE)
                when (call.method) {
                    "loadSession" -> {
                        val loggedIn = prefs.getBoolean("isLoggedIn", false)
                        if (!loggedIn) {
                            result.success(null)
                        } else {
                            result.success(
                                mapOf(
                                    "isLoggedIn" to true,
                                    "userId" to prefs.getInt("userId", 1),
                                    "userName" to (prefs.getString("userName", "Von Panha") ?: "Von Panha"),
                                    "userEmail" to (prefs.getString("userEmail", "vonpanha@gmail.com") ?: "vonpanha@gmail.com"),
                                    "userRole" to (prefs.getString("userRole", "USER") ?: "USER")
                                )
                            )
                        }
                    }
                    "saveSession" -> {
                        val userId = call.argument<Int>("userId") ?: 1
                        val userName = call.argument<String>("userName") ?: "Von Panha"
                        val userEmail = call.argument<String>("userEmail") ?: "vonpanha@gmail.com"
                        val userRole = call.argument<String>("userRole") ?: "USER"
                        prefs.edit()
                            .putBoolean("isLoggedIn", true)
                            .putInt("userId", userId)
                            .putString("userName", userName)
                            .putString("userEmail", userEmail)
                            .putString("userRole", userRole)
                            .apply()
                        result.success(true)
                    }
                    "clearSession" -> {
                        prefs.edit()
                            .remove("isLoggedIn")
                            .remove("userId")
                            .remove("userName")
                            .remove("userEmail")
                            .remove("userRole")
                            .apply()
                        result.success(true)
                    }
                    "saveAccounts" -> {
                        val json = call.argument<String>("accountsJson") ?: "{}"
                        prefs.edit().putString("accounts_json", json).apply()
                        result.success(true)
                    }
                    "loadAccounts" -> {
                        val json = prefs.getString("accounts_json", null)
                        result.success(json)
                    }
                    "saveStoreData" -> {
                        val key = call.argument<String>("key") ?: "pn_store_v1"
                        val json = call.argument<String>("json") ?: "{}"
                        prefs.edit().putString(key, json).apply()
                        result.success(true)
                    }
                    "loadStoreData" -> {
                        val key = call.argument<String>("key") ?: "pn_store_v1"
                        val json = prefs.getString(key, null)
                        result.success(json)
                    }
                    else -> result.notImplemented()
                }
            }

        // 3. Native Android Heads-Up Push Notifications for Orders
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, notifChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "showOrderNotification") {
                    val title = call.argument<String>("title") ?: "PN-Fashion Order"
                    val body = call.argument<String>("body") ?: "You have a new order update."
                    val notifId = call.argument<Int>("id") ?: (System.currentTimeMillis() % 100000).toInt()
                    showPhoneNotification(notifId, title, body)
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun ensureOrderNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val channel = NotificationChannel(
                orderNotifChannelId,
                "PN-Fashion Orders",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Instant alerts for new customer orders and status updates"
                enableVibration(true)
            }
            manager.createNotificationChannel(channel)
        }
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), notifPermRequestCode)
            }
        }
    }

    private fun showPhoneNotification(id: Int, title: String, body: String) {
        ensureOrderNotificationChannel()
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        val launchIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pendingIntent = PendingIntent.getActivity(this, id, launchIntent, pendingFlags)

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, orderNotifChannelId)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        val notification = builder
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setSmallIcon(R.mipmap.ic_launcher)
            .setAutoCancel(true)
            .setContentIntent(pendingIntent)
            .build()

        try {
            manager.notify(id, notification)
        } catch (_: SecurityException) {
            // Permission not granted yet
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == pickImageRequestCode) {
            val callback = pendingResult
            pendingResult = null
            if (callback == null) return

            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                callback.success(null)
                return
            }

            try {
                val uri = data.data!!
                val dir = File(filesDir, "picked_images")
                if (!dir.exists()) dir.mkdirs()
                val outFile = File(dir, "pn_${System.currentTimeMillis()}.jpg")
                contentResolver.openInputStream(uri)?.use { input ->
                    FileOutputStream(outFile).use { output ->
                        input.copyTo(output)
                    }
                }
                callback.success(outFile.absolutePath)
            } catch (e: Exception) {
                callback.error("PICK_ERROR", e.message, null)
            }
        }
    }
}
