-- Eclipseと同じローカル共通マスタ向け。既存ユーザー・権限・PINは更新しない。
-- 呼び出し元の権限で照合する。PINは結果セットに含めない。
CREATE PROCEDURE IF NOT EXISTS user_master.coolingwater_authenticate(
    IN input_userid VARCHAR(10),
    IN input_pin VARCHAR(4)
)
SQL SECURITY INVOKER
READS SQL DATA
SELECT u.id, u.userid, u.name, u.department, u.authority
FROM user_master.users u
WHERE CHAR_LENGTH(input_pin) IN (3, 4)
  AND BINARY u.userid = BINARY input_userid
  AND BINARY TRIM(u.pin) = BINARY input_pin
  AND u.`condition` = '有効'
  AND u.authority IN ('作業者', '承認者', '管理者')
  AND (
      SELECT COUNT(*)
      FROM user_master.users candidate
      WHERE BINARY candidate.userid = BINARY input_userid
        AND candidate.`condition` = '有効'
  ) = 1;
