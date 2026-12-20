-- 新規設定を保全するため、ロールバックでは削除せず退避する。
-- アプリを旧版に戻した後に実行。退避済みの同名テーブルがあれば停止する。
USE coolingwatermonitoring;
RENAME TABLE scada_equipment_display TO scada_equipment_display_rollback,
             scada_circuit_side TO scada_circuit_side_rollback;
