# 実機環境向け配備修正 Rev2（2026-12-19）
- 管理LANを .159/wlan0 に更新。収集4サービス active/enabled・PID・再起動数・起動時刻を配備前後で照合。Tomcatのみ停止・再開。
- SCADA新規2テーブルの存在を事前照合し、未適用時はWAR変更前に中止。テーブルの定義・外部キー・DB権限はこの存在確認のみでは保証しない。前版で追加済みのSCADAテーブルを利用する。07_eclipse_auth_procedure.sqlはEclipse隔離環境専用であり、実機・既存共通マスタは変更しない。配備処理はDBを変更しない。
- 既存WARハッシュ、HDD、HTTPS証明書、共通マスタ参照、JSPキャッシュ退避、公開監視API、保護API401の確認を維持／追加。
- WAR・Java/JS/CSS/JSP・SQL原本は変更なし。旧WARへ戻す場合もSCADAテーブルは自動削除しない。DBの退避SQLは別途承認のうえ実施。
- 既存SCADA DBを使用して 01_Deploy_CWM_Ver0.9.8-dev.cmd を実行。実機配備・DB差分適用・認証・長時間試験は未実施。
