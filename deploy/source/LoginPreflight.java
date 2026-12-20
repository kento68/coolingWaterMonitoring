package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashSet;
import java.util.Set;
import util.AppConfig;

/** 配備前にTomcat実行ユーザーで既存マスタを参照検証するCLI。PIN・氏名・IDは出力せず、件数と安全なエラー種別だけを表示する。 */
public final class LoginPreflight {
    /** ログへ出す例外名・SQLStateを固定の安全な文字集合へ制限する。 */
    static String safe(String s) {
        return s != null && s.matches("[A-Za-z0-9_.$-]{1,120}") ? s : "unknown";
    }

    /** 設定、DB接続、許可ユーザー、実際のLoginOptions取得を順に検証し、異常時は配備前に終了コード1で停止する。 */
    public static void main(String[] args) {
        String stage = "CONFIG";
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            AppConfig cfg = new AppConfig();
            System.out.println("PREFLIGHT CONFIG: OK");
            stage = "MASTER_CONNECT";
            try (Connection c = cfg.master()) {
                System.out.println("PREFLIGHT MASTER JDBC: OK");
                stage = "MASTER_SELECT";
                int total = 0, eligible = 0, invalid = 0, dup = 0, inactive = 0, otherRole = 0;
                Set<String> seen = new HashSet<>();
                try (PreparedStatement s = c
                        .prepareStatement("SELECT userid,name,`condition`,authority FROM user_master.users")) {
                    s.setQueryTimeout(8);
                    try (ResultSet r = s.executeQuery()) {
                        while (r.next()) {
                            total++;
                            if (!"有効".equals(r.getString("condition"))) {
                                inactive++;
                                continue;
                            }
                            String role = r.getString("authority");
                            if (!"作業者".equals(role) && !"承認者".equals(role) && !"管理者".equals(role)) {
                                otherRole++;
                                continue;
                            }
                            eligible++;
                            String id = r.getString("userid");
                            if (id == null || id.isBlank() || id.length() > 10)
                                invalid++;
                            else if (!seen.add(id))
                                dup++;
                        }
                    }
                }
                System.out.printf(
                        "MASTER ROWS: %d; eligible exact: %d; inactive/other status: %d; other role: %d; invalid ID: %d; duplicate ID: %d%n",
                        total, eligible, inactive, otherRole, invalid, dup);
                stage = "ACTUAL_LOGIN_OPTIONS";
                int count = LoginOptions.read(c).size();
                System.out.println("ACTUAL LOGIN CHOICES: " + count);
                if (count == 0)
                    throw new SQLException("empty list");
            }
            System.out.println("RESULT: MASTER PREFLIGHT PASSED");
        } catch (Exception ex) {
            System.out.println("PREFLIGHT FAILED AT: " + stage + "; exception=" + safe(ex.getClass().getSimpleName()));
            if (ex instanceof SQLException s)
                System.out.println("SQLSTATE=" + safe(s.getSQLState()) + "; vendorCode=" + s.getErrorCode());
            // Exception messages can include DB values, paths or credentials; never print them.
            System.exit(1);
        }
    }
}
