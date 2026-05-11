package com.opsifipunch.data.database

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase
import androidx.room.migration.Migration
import androidx.sqlite.db.SupportSQLiteDatabase
import com.opsifipunch.data.dao.FaceEmbeddingDao
import com.opsifipunch.data.dao.UserDao
import com.opsifipunch.data.model.FaceEmbedding
import com.opsifipunch.data.model.User

@Database(entities = [User::class, FaceEmbedding::class], version = 5, exportSchema = false)
abstract class AppDatabase : RoomDatabase() {
    abstract fun userDao(): UserDao
    abstract fun faceEmbeddingDao(): FaceEmbeddingDao
    
    companion object {
        @Volatile
        private var INSTANCE: AppDatabase? = null
        
        private val MIGRATION_1_2 = object : Migration(1, 2) {
            override fun migrate(database: SupportSQLiteDatabase) {
                // Create face_embeddings table
                database.execSQL("""
                    CREATE TABLE IF NOT EXISTS face_embeddings (
                        id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
                        userId INTEGER NOT NULL,
                        userName TEXT NOT NULL,
                        embedding TEXT NOT NULL,
                        timestamp INTEGER NOT NULL,
                        FOREIGN KEY(userId) REFERENCES users(id) ON DELETE CASCADE
                    )
                """)
                database.execSQL("CREATE INDEX IF NOT EXISTS index_face_embeddings_userId ON face_embeddings(userId)")
            }
        }
        
        private val MIGRATION_2_3 = object : Migration(2, 3) {
            override fun migrate(database: SupportSQLiteDatabase) {
                // Add new fields to users table
                database.execSQL("ALTER TABLE users ADD COLUMN username TEXT NOT NULL DEFAULT ''")
                database.execSQL("ALTER TABLE users ADD COLUMN user_id TEXT NOT NULL DEFAULT ''")
            }
        }
        
        private val MIGRATION_3_4 = object : Migration(3, 4) {
            override fun migrate(database: SupportSQLiteDatabase) {
                // Add server image paths field to users table
                database.execSQL("ALTER TABLE users ADD COLUMN serverImagePaths TEXT NOT NULL DEFAULT ''")
            }
        }
        
        private val MIGRATION_4_5 = object : Migration(4, 5) {
            override fun migrate(database: SupportSQLiteDatabase) {
                // Remove CASCADE constraint by recreating face_embeddings table
                // Step 1: Create new table without CASCADE
                database.execSQL("""
                    CREATE TABLE face_embeddings_new (
                        id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
                        userId INTEGER NOT NULL,
                        userName TEXT NOT NULL,
                        embedding TEXT NOT NULL,
                        timestamp INTEGER NOT NULL,
                        FOREIGN KEY(userId) REFERENCES users(id) ON DELETE NO ACTION
                    )
                """)
                
                // Step 2: Copy data from old table
                database.execSQL("""
                    INSERT INTO face_embeddings_new (id, userId, userName, embedding, timestamp)
                    SELECT id, userId, userName, embedding, timestamp FROM face_embeddings
                """)
                
                // Step 3: Drop old table
                database.execSQL("DROP TABLE face_embeddings")
                
                // Step 4: Rename new table
                database.execSQL("ALTER TABLE face_embeddings_new RENAME TO face_embeddings")
                
                // Step 5: Recreate index
                database.execSQL("CREATE INDEX IF NOT EXISTS index_face_embeddings_userId ON face_embeddings(userId)")
            }
        }
        
        fun getDatabase(context: Context): AppDatabase {
            return INSTANCE ?: synchronized(this) {
                val instance = Room.databaseBuilder(
                    context.applicationContext,
                    AppDatabase::class.java,
                    "opsifipunch_database"
                )
                    .addMigrations(MIGRATION_1_2, MIGRATION_2_3, MIGRATION_3_4, MIGRATION_4_5)
                    .fallbackToDestructiveMigration()
                    .build()
                INSTANCE = instance
                instance
            }
        }
    }
}
