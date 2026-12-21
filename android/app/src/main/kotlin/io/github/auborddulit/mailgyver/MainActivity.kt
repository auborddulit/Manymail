// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

package io.github.auborddulit.mailgyver

import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * Hands files and text shared to MailGyver, or opened with it, to Flutter.
 *
 * Every shared file is copied into the app's cache through Android's
 * ContentResolver, whatever app or storage it comes from (Nextcloud, an SD
 * card, a cloud drive). Guessing a real path from the link, as general-purpose
 * plugins do, fails for most of those.
 */
class MainActivity : FlutterActivity() {
    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()

    /** The share that launched the app, until Flutter takes it. */
    private var initial: List<Map<String, String?>> = emptyList()
    private var initialReady = false
    private val waitingForInitial = mutableListOf<MethodChannel.Result>()

    private var events: EventChannel.EventSink? = null

    private val contacts by lazy { Contacts(this, worker) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "mailgyver/share").setMethodCallHandler { call, result ->
            when (call.method) {
                "initial" ->
                    if (initialReady) result.success(initial) else waitingForInitial.add(result)
                "reset" -> {
                    initial = emptyList()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(messenger, "mailgyver/contacts").setMethodCallHandler(contacts)

        EventChannel(messenger, "mailgyver/share/events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                    events = sink
                }

                override fun onCancel(arguments: Any?) {
                    events = null
                }
            },
        )
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // After a rotation the same intent comes back: it was already taken.
        if (savedInstanceState != null) {
            finishInitial(emptyList())
            return
        }
        val launch = intent
        worker.execute {
            val items = SharedFiles.read(this, launch)
            main.post { finishInitial(items) }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        worker.execute {
            val items = SharedFiles.read(this, intent)
            if (items.isEmpty()) return@execute
            main.post {
                val sink = events
                if (sink != null) sink.success(items) else initial = initial + items
            }
        }
    }

    private fun finishInitial(items: List<Map<String, String?>>) {
        initial = items
        initialReady = true
        waitingForInitial.forEach { it.success(initial) }
        waitingForInitial.clear()
    }

    @Deprecated("Still how a FlutterActivity receives results.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (!contacts.onActivityResult(requestCode, resultCode, data)) {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (!contacts.onPermissionResult(requestCode, grantResults)) {
            super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        }
    }

    override fun onDestroy() {
        worker.shutdown()
        super.onDestroy()
    }
}
