-- =====================================================
-- Migration: Add explanation column to questions table
-- Date: 2025-10-28
-- Purpose: Add optional explanation field for quiz questions
-- =====================================================

-- Check if column already exists before adding
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name = 'questions' 
        AND column_name = 'explanation'
    ) THEN
        -- Add explanation column
        ALTER TABLE questions 
        ADD COLUMN explanation TEXT;
        
        RAISE NOTICE 'Successfully added explanation column to questions table';
    ELSE
        RAISE NOTICE 'Column explanation already exists in questions table';
    END IF;
END $$;

-- Verify the change
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'questions'
ORDER BY ordinal_position;


