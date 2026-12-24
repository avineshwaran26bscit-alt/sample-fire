package com.firewise.awareness.data

import android.content.Context
import androidx.room.Dao
import androidx.room.Database
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Room
import androidx.room.RoomDatabase

@Dao
interface FirewiseDao {
    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertUser(user: UserEntity)

    @Query("SELECT * FROM users WHERE email = :email LIMIT 1")
    suspend fun getUserByEmail(email: String): UserEntity?

    @Query("SELECT * FROM users WHERE id = :id LIMIT 1")
    suspend fun getUserById(id: String): UserEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertQuizAttempt(attempt: QuizAttemptEntity)

    @Query("SELECT * FROM quiz_attempts WHERE user_id = :userId ORDER BY taken_at DESC")
    suspend fun getQuizAttempts(userId: String): List<QuizAttemptEntity>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertProgress(item: ProgressItemEntity)

    @Query("SELECT * FROM progress_items WHERE user_id = :userId")
    suspend fun getProgress(userId: String): List<ProgressItemEntity>

    @Query("DELETE FROM progress_items WHERE user_id = :userId AND item_key = :key")
    suspend fun deleteProgress(userId: String, key: String)
}

@Database(entities = [UserEntity::class, QuizAttemptEntity::class, ProgressItemEntity::class], version = 1, exportSchema = false)
abstract class FirewiseDatabase : RoomDatabase() {
    abstract fun dao(): FirewiseDao

    companion object {
        @Volatile
        private var INSTANCE: FirewiseDatabase? = null

        fun get(context: Context): FirewiseDatabase =
            INSTANCE ?: synchronized(this) {
                INSTANCE ?: Room.databaseBuilder(
                    context.applicationContext,
                    FirewiseDatabase::class.java,
                    "firewise.db"
                ).build().also { INSTANCE = it }
            }
    }
}
