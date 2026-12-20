# 冷却水見える化 全体再精査と構成整理 Rev11

2026-12-12 JST / Ver.0.9.5-dev。前回Rev10を履歴として保持し、今回の追加依頼「全体精査・他プロジェクトと同様の構成・コード順・詳細な日本語コメント」に対応した。

## 対象と結果

workspaceのcoolingWaterMonitoring全体を対象に、Java24ファイル、JS7ファイル、CSS3ファイル、JSP3ファイル、SQL4ファイル、XML・Eclipse設定・ビルド/配備手順を確認した。配備前診断Java1ファイルにも説明と整形を適用した。実装のないPython4本や実機接続は完了扱いにしていない。

Javaは119か所の明示メソッドへ処理目的・SQL条件・NULL/0・戻り値・例外・セッション/CSRF・資源解放の説明を追加/補足した。JSは77か所の名前付き関数へ説明を付け、既存コメントも保持・整理した。全体を4スペースで整えた。

機能・画面・SQL・障害・復旧模擬・入力/集計の自動チェックは206項目合格。Java17の-Xlint:allは警告0。JSコメント追加前後の実行トークン一致も7ファイルで確認した。合格は記載した隔離範囲を意味し、全実機要件の受入完了を意味しない。

## 他プロジェクトとの照合と変更

主にdailyAssemblyWork、productionPlanning、dailyMoldingWorkとTomcat版を参照した。実装を必要としない空フォルダや、他アプリ固有の設定・秘密情報は持ち込んでいない。

|区分|今回の配置|参照・理由|
|---|---|---|
|開発Java|src/main/javaのdao/filter/model/servlet/util|既存共通のEclipse構成。package/class/URLを維持。|
|画面|src/main/webappのcss/js/META-INF/WEB-INF/view|既存画面の保護とform actionを維持。JSPの位置を見た目だけで変更しない。|
|資料|docs|dailyAssemblyWorkと同じ資料名。旧documentationとルートの過去報告をここへ集約。|
|配備|deploy/source、テンプレート、生成CMD/Bash、rebuild-deploy.ps1|productionPlanningと同様に、開発プロジェクト内で配備手順まで管理する。|
|DB|sql|既存4SQLを維持。実DBの初期化や更新は実施しない。|
|ビルド|build/classes、build/dist、プロジェクト直下WAR|外部の兄弟generatedへ依存せずプロジェクト内でビルドが完結する。distは生成領域。|
|Tomcat版|WEB-INF/src/classes/lib/view、css/js、Eclipse設定|他Tomcat版と同じ生成配置。原本と別々に編集しない。Java17/UTF-8を明示。|

workspace直下の旧coolingWaterMonitoring.warは退避し、新WARは他プロジェクトと同じく開発プロジェクト直下へ配置する。実施結果は反映記録_20261212_再精査.jsonを参照する。

## 修正した処理

|項目|確認した問題|修正と影響|
|---|---|---|
|集計値|分散の乗算/合成でInfinityを作る可能性、平均と最小最大の不整合、検査前に全件数が更新される点|全検査後に状態確定。非有限値・不整合を拒否し、帳票JSONにも有限数ガード。平均境界は丸め誤差を相対1e-9で許容する。|
|入力|NBSP等が半角空白へ揃わず、画面JSとJavaのサロゲート判定も一致しない点|Unicode空白を半角化し、Unicode改行/段落・不可視文字・サロゲートを両側で拒否。先頭0・0・任意NULL・500文字備考を維持。|
|接続設定|使用されない固定ポート・ユーザー引数があり、外部設定との関係を誤読しやすい点|AppConfigのprivate引数を整理。既存JSON/JNDIの接続先と公開APIは維持。|
|不要処理|参照のないlegacyFlow/storageKeyと、処理がないhistory/setExportが残っていた点|実機能はsystem-profile.js/history.jsへ集約済みのため、4関数と空呼出しを整理。履歴/出力の挙動を再確認。|
|Eclipse設定|Tomcat版がworkspace既定のJava/文字コードに依存する点|生成版にもJava17とUTF-8を設定。EclipseメタデータはWARへ入れず、HTTPでも/.project等を404にする。|
|コード順|DAOの入口より内部処理が先に混在し、importがワイルドカードで依存を追いにくい点|定数→フィールド→初期化→コンストラクタ→公開処理→内部処理→内部型。Servletはinit/doGet/doPostの順。import明示・未使用除去。|

処理を移動するときはJava ASTを使い、既存コメントの欠落がないことを確認した。JS/CSSを展開し、JSP9画面と送信値・defer依存順の説明を追加した。共通マスタの書込SQL、ライブラリ追加、jakarta.servletへの変更は行っていない。

## 試験の範囲

Windows上のJava17 / Tomcat9.0.85 / MariaDB10.11.3 / Edgeで専用ポートと架空データを使用。3権限、9タブ、CSV/Excel、閾値・稼働・基準値・保全・異常確認、全画面、印刷呼出し、5解像度、Unicode入力、IDE設定非公開、診断XSS、同値DOM、通信失敗/復旧、10万件と検索上限を確認した。

配備復旧は実関数の隔離ファイル試験で6段階を模擬し、systemctl/HTTPSは模擬。DB停止試験は今回の隔離DBを実際に停止して確認した。最終版のJava/CSS/JS/JSP/SQLと同じ原本からTomcat/WARを再生成して照合する。

## 維持した仕様

全画面ログイン、有効担当者プルダウン、3権限、3～4文字の文字列PIN、CSRF、試行制限、既存9タブ、工場管制塔デザイン、一画面監視、差分更新、Windows JNDI / Pi外部JSON、javax.servlet、既存DAO/Model/DBの対応を維持した。

## 未実施・実機確認待ち

- Python4本の原本はworkspaceに存在せず、精査/実行できていない。代替実装は作成していない。
- Pi配備、Linux上の配備/手動復旧全体、OPC UA接続・NodeId・通水・符号/倍率/精度、Python判定/集計生成は実機確認待ち。
- 実ユーザーの3/4文字PIN、実DBのPROCEDURE最終定義、長時間連続・自然経過120分の失効・Pi3負荷・実プリンターは未実施。
- 既存JNDIの資格情報・DB権限、server.xml、社内LAN、証明書、mapping_verified、停止/無効の4サービスは変更していない。

詳細なチェック結果は再精査_試験結果.jsonを参照。過去のRev10と2026-12-09/12の記録は当時の履歴として残している。
