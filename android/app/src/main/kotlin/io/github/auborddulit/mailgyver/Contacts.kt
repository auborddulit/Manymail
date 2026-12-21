// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

package io.github.auborddulit.mailgyver

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.ContactsContract.CommonDataKinds.Email
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService

/**
 * The phone's contacts, for the "To" field.
 *
 * - `pick` opens the system contact picker. It needs no permission: Android
 *   lends the one address the user taps, and nothing else.
 * - `search` suggests addresses while typing. It reads the contacts, so it
 *   only answers once the user has allowed it, and returns nothing otherwise.
 *
 * Nothing read here leaves the phone.
 */
class Contacts(
    private val activity: Activity,
    private val worker: ExecutorService,
) : MethodChannel.MethodCallHandler {
    private val main = Handler(Looper.getMainLooper())
    private var pending: MethodChannel.Result? = null
    private var pendingPermission: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pick" -> pick(result)
            "allowed" -> result.success(allowed())
            "allow" -> allow(result)
            "search" -> search(call.argument<String>("query") ?: "", result)
            else -> result.notImplemented()
        }
    }

    private fun allowed() =
        activity.checkSelfPermission(Manifest.permission.READ_CONTACTS) ==
            PackageManager.PERMISSION_GRANTED

    private fun pick(result: MethodChannel.Result) {
        pending?.success(null)
        pending = result
        try {
            activity.startActivityForResult(Intent(Intent.ACTION_PICK, Email.CONTENT_URI), PICK)
        } catch (error: Exception) {
            // No contacts app on this phone.
            pending = null
            result.success(null)
        }
    }

    private fun allow(result: MethodChannel.Result) {
        if (allowed()) return result.success(true)
        pendingPermission?.success(false)
        pendingPermission = result
        activity.requestPermissions(arrayOf(Manifest.permission.READ_CONTACTS), PERMISSION)
    }

    private fun search(query: String, result: MethodChannel.Result) {
        if (query.isBlank() || !allowed()) return result.success(emptyList<Any>())
        worker.execute {
            val found = mutableListOf<Map<String, String?>>()
            try {
                val uri = Uri.withAppendedPath(Email.CONTENT_FILTER_URI, Uri.encode(query.trim()))
                activity.contentResolver.query(
                    uri,
                    arrayOf(Email.ADDRESS, Email.DISPLAY_NAME_PRIMARY),
                    null,
                    null,
                    null,
                )?.use { cursor ->
                    while (cursor.moveToNext() && found.size < LIMIT) {
                        val address = cursor.getString(0) ?: continue
                        found.add(mapOf("address" to address, "name" to cursor.getString(1)))
                    }
                }
            } catch (_: Exception) {
                // A contacts provider that misbehaves gives no suggestions, not a crash.
            }
            main.post { result.success(found) }
        }
    }

    /** Returns true when the result was ours. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PICK) return false
        val result = pending ?: return true
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return true
        }
        worker.execute {
            var picked: Map<String, String?>? = null
            try {
                activity.contentResolver.query(
                    uri,
                    arrayOf(Email.ADDRESS, Email.DISPLAY_NAME_PRIMARY),
                    null,
                    null,
                    null,
                )?.use { cursor ->
                    if (cursor.moveToFirst()) {
                        picked = mapOf("address" to cursor.getString(0), "name" to cursor.getString(1))
                    }
                }
            } catch (_: Exception) {
                picked = null
            }
            main.post { result.success(picked) }
        }
        return true
    }

    /** Returns true when the result was ours. */
    fun onPermissionResult(requestCode: Int, grants: IntArray): Boolean {
        if (requestCode != PERMISSION) return false
        val granted = grants.isNotEmpty() && grants[0] == PackageManager.PERMISSION_GRANTED
        pendingPermission?.success(granted)
        pendingPermission = null
        return true
    }

    private companion object {
        const val PICK = 4201
        const val PERMISSION = 4202
        const val LIMIT = 6
    }
}
