package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import getconnection.GetConnection;

public class CreditDAO {
    private static CreditDAO instance = new CreditDAO();
    private CreditDAO() {}
    public static CreditDAO getInstance() { return instance; }

    // 1. 현재 크레딧 조회
    public int selectCurrentCredit(String userId) throws SQLException {
        int credit = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "SELECT CURRENT_CREDIT FROM USER_CREDIT WHERE USER_ID = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                credit = rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return credit;
    }

    // 2. 크레딧 업데이트 (차감/충전) - 트랜잭션용
    public int updateCredit(Connection con, String userId, int amount) throws SQLException {
        PreparedStatement pstmt = null;
        int result = 0;
        // amount가 음수면 차감, 양수면 충전
        String sql = "UPDATE USER_CREDIT SET CURRENT_CREDIT = CURRENT_CREDIT + ? WHERE USER_ID = ?";
        
        try {
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, amount);
            pstmt.setString(2, userId);
            result = pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
        }
        return result;
    }
}