-- 読取専用の構造確認。データ行・ユーザー名・PINは出力しない。
SELECT TABLE_NAME,ENGINE FROM information_schema.TABLES WHERE TABLE_SCHEMA='coolingwatermonitoring' ORDER BY TABLE_NAME;
SELECT COUNT(*) AS table_count FROM information_schema.TABLES WHERE TABLE_SCHEMA='coolingwatermonitoring' AND TABLE_TYPE='BASE TABLE';
SELECT INDEX_NAME,SEQ_IN_INDEX,COLUMN_NAME FROM information_schema.STATISTICS WHERE TABLE_SCHEMA='coolingwatermonitoring' AND TABLE_NAME='measurement_data' ORDER BY INDEX_NAME,SEQ_IN_INDEX;
SELECT PARAMETER_NAME,DATA_TYPE,CHARACTER_MAXIMUM_LENGTH FROM information_schema.PARAMETERS WHERE SPECIFIC_SCHEMA='user_master' AND SPECIFIC_NAME='coolingwater_authenticate' ORDER BY ORDINAL_POSITION;
-- PROCEDURE本文の3/4文字許容は別途診断プログラムで確認する。既存PINは変更しない。
