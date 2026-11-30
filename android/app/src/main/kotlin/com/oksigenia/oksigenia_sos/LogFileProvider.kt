package com.oksigenia.oksigenia_sos

import androidx.core.content.FileProvider

/**
 * Hands sentinel.log to the app the person picks in "Share log". A subclass of
 * its own, so it can never collide in the merged manifest with a FileProvider
 * a plugin declares. It exposes only the app's external files directory
 * (res/xml/log_paths.xml), and only the files MainActivity grants.
 */
class LogFileProvider : FileProvider()
