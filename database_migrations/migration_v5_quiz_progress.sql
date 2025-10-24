-- =====================================================
-- DATABASE MIGRATION V5: Quiz Progress Tracking
-- =====================================================
-- Purpose: Add progress tracking fields to quiz_sessions table
-- Date: 2025-10-23
-- =====================================================

-- =====================================================
-- STEP 1: Add new columns to quiz_sessions table
-- =====================================================

-- Add currentQuestionIndex column
-- This stores which question the user is currently on (0-based index)
ALTER TABLE quiz_sessions 
ADD COLUMN currentQuestionIndex INTEGER DEFAULT 0;

-- Add userAnswers column
-- This stores user's answers as JSON string
-- Format: {"0":"A", "1":"B", "3":"C"}
-- Key = question index, Value = selected answer (A/B/C/D)
ALTER TABLE quiz_sessions 
ADD COLUMN userAnswers TEXT DEFAULT '{}';

-- Add lastUpdatedAt column
-- This tracks when the session was last modified (for sync purposes)
ALTER TABLE quiz_sessions 
ADD COLUMN lastUpdatedAt TEXT;

-- =====================================================
-- STEP 2: Create indexes for better query performance
-- =====================================================

-- Index for finding active (incomplete) sessions
CREATE INDEX IF NOT EXISTS idx_quiz_sessions_active 
ON quiz_sessions (userId, quizId, completedAt);

-- Index for finding sessions by last update time (for sync)
CREATE INDEX IF NOT EXISTS idx_quiz_sessions_lastUpdated 
ON quiz_sessions (lastUpdatedAt);

-- =====================================================
-- STEP 3: Update existing sessions (data migration)
-- =====================================================

-- Set lastUpdatedAt for existing sessions
-- Use completedAt if completed, otherwise use startedAt
UPDATE quiz_sessions 
SET lastUpdatedAt = COALESCE(completedAt, startedAt)
WHERE lastUpdatedAt IS NULL;

-- Set currentQuestionIndex based on session status
-- Completed sessions should show last question
UPDATE quiz_sessions 
SET currentQuestionIndex = totalQuestions - 1
WHERE completedAt IS NOT NULL 
  AND currentQuestionIndex = 0
  AND totalQuestions IS NOT NULL;

-- =====================================================
-- VERIFICATION QUERIES
-- =====================================================

-- Check if columns were added successfully
-- PRAGMA table_info(quiz_sessions);

-- Check updated data
-- SELECT id, quizId, userId, currentQuestionIndex, userAnswers, lastUpdatedAt
-- FROM quiz_sessions
-- LIMIT 10;

-- =====================================================
-- ROLLBACK QUERIES (if needed)
-- =====================================================

-- Note: SQLite doesn't support DROP COLUMN directly
-- To rollback, you would need to:
-- 1. Create new table without new columns
-- 2. Copy data from old table
-- 3. Drop old table
-- 4. Rename new table

/*
-- Rollback script (run only if migration fails)
BEGIN TRANSACTION;

-- Create backup table
CREATE TABLE quiz_sessions_backup AS 
SELECT id, quizId, userId, startedAt, completedAt, score, totalQuestions
FROM quiz_sessions;

-- Drop original table
DROP TABLE quiz_sessions;

-- Recreate table without new columns
CREATE TABLE quiz_sessions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  quizId INTEGER NOT NULL,
  userId TEXT,
  startedAt TEXT NOT NULL,
  completedAt TEXT,
  score INTEGER,
  totalQuestions INTEGER,
  FOREIGN KEY (quizId) REFERENCES quizzes (id) ON DELETE CASCADE
);

-- Restore data
INSERT INTO quiz_sessions (id, quizId, userId, startedAt, completedAt, score, totalQuestions)
SELECT id, quizId, userId, startedAt, completedAt, score, totalQuestions
FROM quiz_sessions_backup;

-- Drop backup
DROP TABLE quiz_sessions_backup;

-- Recreate indexes
CREATE INDEX idx_quiz_sessions_userId ON quiz_sessions (userId);
CREATE INDEX idx_quiz_sessions_startedAt ON quiz_sessions (startedAt);

COMMIT;
*/

-- =====================================================
-- SAMPLE QUERIES FOR TESTING
-- =====================================================

-- 1. Find active sessions for a user and quiz
/*
SELECT * FROM quiz_sessions
WHERE userId = 'user123'
  AND quizId = 1
  AND completedAt IS NULL
ORDER BY startedAt DESC
LIMIT 1;
*/

-- 2. Get sessions with progress percentage
/*
SELECT 
  id,
  quizId,
  userId,
  currentQuestionIndex,
  totalQuestions,
  ROUND(CAST(LENGTH(userAnswers) - LENGTH(REPLACE(userAnswers, ':', '')) AS FLOAT) / totalQuestions * 100, 2) as progressPercentage,
  startedAt,
  lastUpdatedAt
FROM quiz_sessions
WHERE userId = 'user123'
  AND completedAt IS NULL
ORDER BY lastUpdatedAt DESC;
*/

-- 3. Update session progress
/*
UPDATE quiz_sessions
SET 
  currentQuestionIndex = 5,
  userAnswers = '{"0":"A","1":"B","2":"C","3":"D","4":"A","5":"B"}',
  lastUpdatedAt = datetime('now')
WHERE id = 1;
*/

-- 4. Complete a session
/*
UPDATE quiz_sessions
SET 
  completedAt = datetime('now'),
  score = 8,
  lastUpdatedAt = datetime('now')
WHERE id = 1;
*/

-- 5. Get recent sessions with details (for Recent Activity)
/*
SELECT 
  qs.id,
  qs.quizId,
  qs.userId,
  qs.currentQuestionIndex,
  qs.totalQuestions,
  qs.userAnswers,
  qs.score,
  qs.startedAt,
  qs.completedAt,
  qs.lastUpdatedAt,
  q.title as quizTitle,
  q.category as quizCategory,
  q.difficulty as quizDifficulty
FROM quiz_sessions qs
INNER JOIN quizzes q ON qs.quizId = q.id
WHERE qs.userId = 'user123'
ORDER BY qs.lastUpdatedAt DESC
LIMIT 10;
*/

-- =====================================================
-- ANALYTICS QUERIES (Optional)
-- =====================================================

-- Get average completion time per quiz
/*
SELECT 
  quizId,
  AVG(JULIANDAY(completedAt) - JULIANDAY(startedAt)) * 24 * 60 as avgMinutes
FROM quiz_sessions
WHERE completedAt IS NOT NULL
GROUP BY quizId;
*/

-- Get user's quiz completion rate
/*
SELECT 
  userId,
  COUNT(*) as totalSessions,
  SUM(CASE WHEN completedAt IS NOT NULL THEN 1 ELSE 0 END) as completedSessions,
  ROUND(CAST(SUM(CASE WHEN completedAt IS NOT NULL THEN 1 ELSE 0 END) AS FLOAT) / COUNT(*) * 100, 2) as completionRate
FROM quiz_sessions
GROUP BY userId;
*/

-- =====================================================
-- END OF MIGRATION SCRIPT
-- =====================================================

