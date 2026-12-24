package com.firewise.awareness.data

import java.security.MessageDigest
import java.security.SecureRandom
import java.util.UUID
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec

/**
 * Uses CSPRNG salt + PBKDF2WithHmacSHA256 (100,000 iterations).
 * Passwords are never stored in plain text.
 */
object SecurityHelper {
    const val ITERATIONS = 100_000
    private const val KEY_LENGTH_BITS = 256

    fun newId(prefix: String): String = "${prefix}_${UUID.randomUUID()}"

    fun generateSaltHex(byteLength: Int = 16): String {
        val bytes = ByteArray(byteLength)
        SecureRandom().nextBytes(bytes)
        return bytes.joinToString("") { "%02x".format(it) }
    }

    fun hashPasswordHex(password: String, saltHex: String, iterations: Int = ITERATIONS): String {
        val spec = PBEKeySpec(password.toCharArray(), saltHex.toByteArray(Charsets.UTF_8), iterations, KEY_LENGTH_BITS)
        val factory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
        val derived = factory.generateSecret(spec).encoded
        return derived.joinToString("") { "%02x".format(it) }
    }

    fun constantTimeEquals(a: String, b: String): Boolean =
        MessageDigest.isEqual(a.toByteArray(Charsets.UTF_8), b.toByteArray(Charsets.UTF_8))
}
