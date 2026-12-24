package com.firewise.awareness.data

import androidx.room.ColumnInfo
import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.Index
import androidx.room.PrimaryKey

@Entity(tableName = "users", indices = [Index(value = ["email"], unique = true)])
data class UserEntity(
    @PrimaryKey val id: String,
    @ColumnInfo(name = "full_name") val fullName: String,
    val email: String,
    @ColumnInfo(name = "password_hash") val passwordHash: String,
    val salt: String,
    @ColumnInfo(name = "hash_iterations") val hashIterations: Int,
    @ColumnInfo(name = "created_at") val createdAt: Long
)

@Entity(
    tableName = "quiz_attempts",
    foreignKeys = [ForeignKey(entity = UserEntity::class, parentColumns = ["id"], childColumns = ["user_id"], onDelete = ForeignKey.CASCADE)],
    indices = [Index("user_id")]
)
data class QuizAttemptEntity(
    @PrimaryKey val id: String,
    @ColumnInfo(name = "user_id") val userId: String,
    val score: Int,
    val total: Int,
    val category: String,
    @ColumnInfo(name = "taken_at") val takenAt: Long
)

@Entity(
    tableName = "progress_items",
    primaryKeys = ["user_id", "item_key"],
    foreignKeys = [ForeignKey(entity = UserEntity::class, parentColumns = ["id"], childColumns = ["user_id"], onDelete = ForeignKey.CASCADE)]
)
data class ProgressItemEntity(
    @ColumnInfo(name = "user_id") val userId: String,
    @ColumnInfo(name = "item_key") val itemKey: String,
    val group: String, // "pass" | "reminder" | "life_safety" | "go_bag"
    val category: String,
    val label: String,
    val checked: Boolean,
    val isCustom: Boolean = false
)
