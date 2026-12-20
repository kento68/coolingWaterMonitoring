-- 02の適用前に同名索引が存在せず、今回新規追加した場合だけ使用する。
-- 測定データには触れず、今回追加した索引だけを取り消す。
USE coolingwatermonitoring;
ALTER TABLE measurement_data DROP INDEX IF EXISTS idx_cwm_source_time_id_094;
