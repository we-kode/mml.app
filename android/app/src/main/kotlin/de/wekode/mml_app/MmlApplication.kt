package de.wekode.mml_app

import android.app.Application
import android.content.Context
import android.util.Base64
import android.util.Log
import com.google.crypto.tink.Aead
import com.google.crypto.tink.DeterministicAead
import com.google.crypto.tink.KeyTemplates
import com.google.crypto.tink.RegistryConfiguration
import com.google.crypto.tink.aead.AeadConfig
import com.google.crypto.tink.daead.DeterministicAeadConfig
import com.google.crypto.tink.integration.android.AndroidKeysetManager
import com.it_nomads.fluttersecurestorage.FlutterSecureStorage
import com.it_nomads.fluttersecurestorage.FlutterSecureStorageConfig
import com.it_nomads.fluttersecurestorage.SecurePreferencesCallback
import java.nio.ByteBuffer
import java.security.GeneralSecurityException

/** Application that moves the secure storage of the app versions 3.0.0 to 3.0.8 to the current format. */
class MmlApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        try {
            moveLegacyStorage()
        } catch (e: Exception) {
            // The old values stay stored and are moved on the next start.
            Log.e(TAG, "The old secure storage could not be moved.", e)
        }
    }

    // flutter_secure_storage 11 can not read the EncryptedSharedPreferences these versions stored their values in.
    private fun moveLegacyStorage() {
        val preferences = getSharedPreferences(FILE, Context.MODE_PRIVATE)
        val entries = preferences.all.filter { (key, value) ->
            value is String && !key.startsWith(KEYSET_PREFIX) && !key.contains(KEY_PREFIX) && !key.startsWith(MARKER_PREFIX)
        }
        if (entries.isEmpty() || !preferences.contains(KEY_KEYSET) || !preferences.contains(VALUE_KEYSET)) {
            return
        }

        DeterministicAeadConfig.register()
        AeadConfig.register()
        val keys = keyset(KEY_KEYSET, "AES256_SIV").getPrimitive(RegistryConfiguration.get(), DeterministicAead::class.java)
        val values = keyset(VALUE_KEYSET, "AES256_GCM").getPrimitive(RegistryConfiguration.get(), Aead::class.java)
        val legacy = entries.mapNotNull { (key, value) ->
            try {
                val name = String(keys.decryptDeterministically(Base64.decode(key, Base64.DEFAULT), FILE.toByteArray()))
                val data = ByteBuffer.wrap(values.decrypt(Base64.decode(value as String, Base64.DEFAULT), key.toByteArray()))
                if (!name.contains(KEY_PREFIX) || data.int != TYPE_STRING) return@mapNotNull null
                Triple(key, name, String(ByteArray(data.int).also { data.get(it) }))
            } catch (e: GeneralSecurityException) {
                Log.w(TAG, "An old value of the secure storage could not be read.", e)
                null
            }
        }

        val storage = FlutterSecureStorage(this)
        await { storage.initialize(FlutterSecureStorageConfig(emptyMap()), it) }
        // Without a client id the current values are only leftovers of a registration that was not finished.
        val registered = storage.containsKey(storage.addPrefixToKey("clientId"))
        val editor = preferences.edit()
        for ((key, name, value) in legacy) {
            if (!registered || !storage.containsKey(name)) {
                await { storage.write(name, value, it) }
            }
            editor.remove(key)
        }
        editor.commit()
    }

    private fun keyset(name: String, template: String) = AndroidKeysetManager.Builder()
        .withKeyTemplate(KeyTemplates.get(template))
        .withSharedPref(this, name, FILE)
        .withMasterKeyUri("android-keystore://_androidx_security_master_key_")
        .build()
        .keysetHandle

    // The callbacks are called before the call returns, because the storage needs no authentication of the user.
    private fun await(call: (SecurePreferencesCallback<Void>) -> Unit) {
        var result: Result<Unit>? = null
        call(object : SecurePreferencesCallback<Void> {
            override fun onSuccess(unused: Void?) {
                result = Result.success(Unit)
            }

            override fun onError(e: Exception) {
                result = Result.failure(e)
            }
        })
        checkNotNull(result) { "The secure storage did not answer." }.getOrThrow()
    }

    companion object {
        private const val TAG = "MmlApplication"
        private const val FILE = "FlutterSecureStorage"
        private const val KEYSET_PREFIX = "__androidx_security_crypto_encrypted_prefs_"
        private const val KEY_KEYSET = KEYSET_PREFIX + "key_keyset__"
        private const val VALUE_KEYSET = KEYSET_PREFIX + "value_keyset__"
        private const val MARKER_PREFIX = "FlutterSecureSAlgorithm"
        private const val KEY_PREFIX = "VGhpcyBpcyB0aGUgcHJlZml4IGZvciBhIHNlY3VyZSBzdG9yYWdlCg"
        private const val TYPE_STRING = 0
    }
}
