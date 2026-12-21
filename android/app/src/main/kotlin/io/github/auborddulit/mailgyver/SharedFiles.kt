// MailGyver - a fork of Manymail.
// Copyright (C) 2026 auborddulit
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of MailGyver, distributed under the GNU General Public
// License v3 or later. See the LICENSE file at the root of this repository.

package io.github.auborddulit.mailgyver

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import android.util.Log
import java.io.File
import java.util.UUID

/** Reads what an intent shares, copying each file into the app's cache. */
object SharedFiles {
    private const val TAG = "MailGyverShare"

    /** Copies older than this are cleared, once the app has stored its own. */
    private const val KEEP_MILLIS = 24L * 60 * 60 * 1000

    /**
     * One map per item: `path`, `name` and `mimeType` for a file, or `text`
     * for shared text. Empty when the intent shares nothing.
     */
    fun read(context: Context, intent: Intent?): List<Map<String, String?>> {
        if (intent == null) return emptyList()
        val uris = when (intent.action) {
            Intent.ACTION_VIEW -> listOfNotNull(intent.data)
            Intent.ACTION_SEND -> listOfNotNull(stream(intent))
            Intent.ACTION_SEND_MULTIPLE -> streams(intent)
            else -> return emptyList()
        }
        clearOldCopies(context)

        val items = mutableListOf<Map<String, String?>>()
        for (uri in uris) {
            copy(context, uri, intent.type)?.let { items.add(it) }
        }
        // Text shared on its own (a link, a note), not the caption of a file.
        val text = intent.getStringExtra(Intent.EXTRA_TEXT)
        if (intent.action == Intent.ACTION_SEND && uris.isEmpty() && !text.isNullOrBlank()) {
            items.add(mapOf("text" to text))
        }
        return items
    }

    private fun copy(context: Context, uri: Uri, intentType: String?): Map<String, String?>? =
        try {
            val resolver = context.contentResolver
            val name = displayName(context, uri)
            val folder = File(File(context.cacheDir, "shared"), UUID.randomUUID().toString())
            folder.mkdirs()
            val target = File(folder, name)
            val input = resolver.openInputStream(uri) ?: return null
            input.use { source -> target.outputStream().use { source.copyTo(it) } }
            mapOf(
                "path" to target.path,
                "name" to name,
                "mimeType" to (resolver.getType(uri) ?: intentType),
            )
        } catch (error: Exception) {
            // One unreadable file must not lose the others.
            Log.w(TAG, "Could not read a shared file", error)
            null
        }

    /** The file's own name, made safe to use as a file name here. */
    private fun displayName(context: Context, uri: Uri): String {
        var name: String? = null
        if (uri.scheme == "content") {
            try {
                context.contentResolver.query(
                    uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null,
                )?.use { cursor ->
                    if (cursor.moveToFirst()) name = cursor.getString(0)
                }
            } catch (_: Exception) {
                // Some providers refuse queries; the link's last part will do.
            }
        }
        val raw = name ?: uri.lastPathSegment?.substringAfterLast('/') ?: "file"
        val safe = raw.replace(Regex("[/\\\\:\\u0000]"), "_").trim().trimStart('.')
        return safe.ifEmpty { "file" }.take(120)
    }

    private fun stream(intent: Intent): Uri? =
        if (Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(Intent.EXTRA_STREAM)
        }

    private fun streams(intent: Intent): List<Uri> =
        if (Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM)
        } ?: emptyList()

    private fun clearOldCopies(context: Context) {
        val cutoff = System.currentTimeMillis() - KEEP_MILLIS
        File(context.cacheDir, "shared").listFiles()?.forEach { folder ->
            if (folder.lastModified() < cutoff) folder.deleteRecursively()
        }
    }
}
