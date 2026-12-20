# 冷却水見える化 Ver.0.9.8-dev

Java17 / Tomcat9 / javax.servlet / JSP・Servlet・DAO。今回の変更は[SCADA画面修正・試験結果](docs/Ver0.9.8-dev_SCADA画面修正.md)を参照してください。

## フォルダと編集元

- src/main/java：Java原本。dao/filter/model/servlet/utilを用途で分離。
- src/main/webapp：JSP/JS/CSS原本。既存のURL・フォーム送信先を維持。
- config：設定見本とTomcat用Eclipse設定。実パスワードは保存しない。
- sql：新規構築・索引差分・確認・取消。
- deploy：配備/復旧CMD・Bash、生成テンプレート、診断Javaソース。
- docs：開発記録、今回のコード構成/試験結果、過去履歴。
- build/classes、build/dist：生成物。原本として編集しない。
- coolingWaterMonitoring.war：プロジェクト直下の配布WAR。

## ビルドとTomcat版

build.ps1を実行するとbuild/distにTomcatフォルダとWARを作り、プロジェクト直下のWARも更新します。続けてdeploy/rebuild-deploy.ps1を実行すると、診断Javaをコンパイルし、配備プログラムのハッシュを更新します。どちらもPiへ接続しません。

coolingWaterMonitoring_tomcatは他の社内Tomcat版と同じWEB-INF/src・classes配置の生成用Eclipseプロジェクトです。ソースは上記src/mainから生成し、別々に編集しません。Eclipse用メタデータはWARへ含めません。Tomcat版の同期と稼働環境への反映は、退避してから行ってください。

## 接続と認証

Windowsは既存JNDI、PiはWAR外JSONを使用します。リアルタイム監視は閲覧専用で公開します。ヘッダーのログインから既存の担当者選択・3権限・3～4文字PINを使用します。PINを数値化・ログ表示・再表示・セッション保存しません。localhost以外の認証はHTTPSが必要です。

DB・LAN・証明書・Piの設定は今回変更していません。Python4本の原本は確認待ちです。実機受入前にmapping_verifiedや停止中の収集サービスを変更しないでください。

## 実機環境向け配備修正 Rev2

2026-12-19：管理LAN wlan0 127.0.0.1、収集4サービス active/enabled の現行状態に更新。Tomcatだけを再起動する。SCADA追加2テーブルが未適用なら配備を中止する。Ver.0.9.7-devのSCADA DBを利用。SQLは一切実行しない。07_eclipse_auth_procedure.sqlはEclipse隔離環境専用で、実機・既存共通マスタへ適用しない。WAR・Java/JS/SQL原本は未変更。実機配備は未実施。
