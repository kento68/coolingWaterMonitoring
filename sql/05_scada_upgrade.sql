-- 任意の設備表示設定と監視系統の区分履歴。測定・設備マスタの既存行は変更しない。
USE coolingwatermonitoring;
CREATE TABLE IF NOT EXISTS scada_equipment_display (
    machine_id BIGINT UNSIGNED PRIMARY KEY,
    display_name VARCHAR(100) NOT NULL,
    location_name VARCHAR(100) NOT NULL DEFAULT '',
    display_order INT UNSIGNED NOT NULL DEFAULT 0,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    remarks VARCHAR(240) NOT NULL DEFAULT '',
    updated_by INT NOT NULL,
    updated_at_utc DATETIME(3) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS scada_circuit_side (
    connection_id BIGINT UNSIGNED NOT NULL,
    effective_from_utc DATETIME(3) NOT NULL,
    side_code ENUM('UNSET','CORE','CAVITY') NOT NULL,
    updated_by INT NOT NULL,
    PRIMARY KEY(connection_id,effective_from_utc),
    CONSTRAINT scada_side_connection_fk FOREIGN KEY(connection_id) REFERENCES equipment_connections(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
