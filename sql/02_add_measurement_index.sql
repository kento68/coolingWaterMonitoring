-- 変更理由：収集元別の最新値・時刻範囲検索で全期間の走査を抑える。
-- 対象：MariaDB10.11.3。測定値・ID・時刻・品質の変更は行わない。
-- 適用前：DBバックアップとSHOW INDEXの結果を保存する。大規模表では作業時間・空き容量を確保する。
-- 今回は隔離DBのみで検証。Windows稼働DB/Piには未適用。
USE coolingwatermonitoring;
ALTER TABLE measurement_data ADD INDEX IF NOT EXISTS idx_cwm_source_time_id_094(source_id,collected_at_utc,id);
SHOW INDEX FROM measurement_data WHERE Key_name='idx_cwm_source_time_id_094';
