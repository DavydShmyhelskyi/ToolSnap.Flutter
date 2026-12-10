package com.grafdavid.toolsnap

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// local_auth вимагає FragmentActivity для системного вікна біометрії.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Вибір піктограми: у маніфесті по одному activity-alias на варіант (`.Icon<Id>`),
        // увімкнений рівно один. Без мережі, жодних даних з сервера.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ICON_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "current" -> result.success(currentIcon())
                    "select" -> {
                        val id = call.argument<String>("variant")
                        if (id == null || id !in ICON_IDS) {
                            result.error("bad_variant", "Невідомий варіант піктограми", id)
                        } else {
                            selectIcon(id)
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun alias(id: String) = ComponentName(packageName, "$packageName.Icon$id")

    private fun currentIcon(): String {
        val states = ICON_IDS.associateWith { packageManager.getComponentEnabledSetting(alias(it)) }
        states.entries.firstOrNull { it.value == PackageManager.COMPONENT_ENABLED_STATE_ENABLED }
            ?.let { return it.key }
        // Стан не змінювали: у маніфесті ввімкнена основна піктограма.
        return DEFAULT_ICON
    }

    private fun selectIcon(id: String) {
        // Спершу вмикаємо потрібну, потім вимикаємо решту: застосунок не лишається без
        // значка запуску. DONT_KILL_APP, але лаунчер може закрити застосунок на мить.
        packageManager.setComponentEnabledSetting(
            alias(id), PackageManager.COMPONENT_ENABLED_STATE_ENABLED, PackageManager.DONT_KILL_APP)
        for (other in ICON_IDS.filter { it != id }) {
            packageManager.setComponentEnabledSetting(
                alias(other), PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP)
        }
    }

    private companion object {
        const val ICON_CHANNEL = "toolsnap/app_icon"
        const val DEFAULT_ICON = "Main"
        val ICON_IDS = listOf("Main", "Dark", "Light", "Mono")
    }
}
