package com.fasosoft.epargneplus

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest

/**
 * Mise à jour intégrée (variante github) : informations sur l'application installée,
 * contrôle d'un APK téléchargé (paquet, version, signataire) et remise à l'installateur
 * système. Aucune installation silencieuse : Android demande toujours la confirmation.
 */
object UpdateBridge {
    private const val CHANNEL = "com.fasosoft.epargneplus/update"

    fun register(messenger: BinaryMessenger, activity: Activity) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "info" -> result.success(info(activity))
                    "inspectApk" -> result.success(inspect(activity, call.argument<String>("path")!!))
                    "openInstallSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            activity.startActivity(
                                Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:" + activity.packageName)),
                            )
                        }
                        result.success(null)
                    }
                    "install" -> result.success(install(activity, call.argument<String>("path")!!))
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("update", e.message, null)
            }
        }
    }

    private fun info(activity: Activity): Map<String, Any?> {
        val pm = activity.packageManager
        val pi = packageInfo(pm, activity.packageName)
        val canInstall = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) pm.canRequestPackageInstalls() else true
        return mapOf(
            "supported" to true,
            "packageName" to activity.packageName,
            "versionCode" to versionCode(pi),
            "versionName" to (pi.versionName ?: ""),
            "sdk" to Build.VERSION.SDK_INT,
            "abis" to Build.SUPPORTED_ABIS.toList(),
            "canInstall" to canInstall,
            "signers" to signers(pi),
        )
    }

    private fun inspect(activity: Activity, path: String): Map<String, Any?>? {
        val pm = activity.packageManager
        val flags =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) PackageManager.GET_SIGNING_CERTIFICATES
            else @Suppress("DEPRECATION") PackageManager.GET_SIGNATURES
        val pi = pm.getPackageArchiveInfo(path, flags) ?: return null
        return mapOf(
            "packageName" to pi.packageName,
            "versionCode" to versionCode(pi),
            "versionName" to (pi.versionName ?: ""),
            "signers" to signers(pi),
        )
    }

    private fun install(activity: Activity, path: String): Boolean {
        val file = File(path)
        val cacheUpdates = File(activity.cacheDir, "updates").canonicalPath
        // Seuls les fichiers du dossier des mises à jour peuvent être transmis.
        if (!file.canonicalPath.startsWith(cacheUpdates + File.separator) || !file.isFile) return false
        val uri = FileProvider.getUriForFile(activity, activity.packageName + ".updates", file)
        val intent = Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, "application/vnd.android.package-archive")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        activity.startActivity(intent)
        return true
    }

    private fun packageInfo(pm: PackageManager, name: String): PackageInfo {
        val flags =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) PackageManager.GET_SIGNING_CERTIFICATES
            else @Suppress("DEPRECATION") PackageManager.GET_SIGNATURES
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.getPackageInfo(name, PackageManager.PackageInfoFlags.of(flags.toLong()))
        } else {
            @Suppress("DEPRECATION") pm.getPackageInfo(name, flags)
        }
    }

    private fun versionCode(pi: PackageInfo): Long =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) pi.longVersionCode else @Suppress("DEPRECATION") pi.versionCode.toLong()

    /** Empreintes SHA-256 (hex minuscules) des certificats signataires ; vide si illisibles. */
    private fun signers(pi: PackageInfo): List<String> {
        val sigs =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val si = pi.signingInfo ?: return emptyList()
                if (si.hasMultipleSigners()) si.apkContentsSigners else si.signingCertificateHistory
            } else {
                @Suppress("DEPRECATION") pi.signatures
            } ?: return emptyList()
        val md = MessageDigest.getInstance("SHA-256")
        return sigs.map { s -> md.digest(s.toByteArray()).joinToString("") { "%02x".format(it) } }
    }
}
