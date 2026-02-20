package dao;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import dto.MemberDTO;
import getconnection.GetConnection;

public class LoginDAO {

    private static LoginDAO loginDAO;
    private LoginDAO() { }
    public static LoginDAO getInstance() {
        if (loginDAO == null) loginDAO = new LoginDAO();
        return loginDAO;
    }

    // 아이디로 회원 정보 + 크레딧 정보 조회 (JOIN 사용)
    public MemberDTO getMemberById(String userId) throws SQLException, IOException {
        MemberDTO dto = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();

            // [수정됨] USERS 테이블(u)과 USER_CREDIT 테이블(c)을 LEFT JOIN
            // 이유: LEFT JOIN을 쓰면 신규 회원이라 크레딧 정보가 아직 없더라도(NULL) 에러 없이 로그인 가능
            String sql = "SELECT u.USER_ID, u.EMAIL, u.PASSWORD, u.NAME, u.PHONE, "
                       + "       u.PROFILE_IMAGE, u.JOIN_DATE, u.USER_TYPE, u.IS_WITHDRAWN, "
                       + "       c.CURRENT_CREDIT " // 크레딧 컬럼 추가
                       + "FROM USERS u "
                       + "LEFT JOIN USER_CREDIT c ON u.USER_ID = c.USER_ID " // 아이디로 연결
                       + "WHERE u.USER_ID = ? AND u.IS_WITHDRAWN = 'N'";

            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                dto = new MemberDTO();
                
                // 1. 기본 회원 정보 매핑 (별칭 u에서 가져온 것들)
                dto.setUserId(rs.getString("USER_ID"));
                dto.setEmail(rs.getString("EMAIL"));
                dto.setPassword(rs.getString("PASSWORD"));
                dto.setName(rs.getString("NAME"));
                dto.setPhone(rs.getString("PHONE"));
                dto.setProfileImage(rs.getString("PROFILE_IMAGE"));
                dto.setJoinDate(rs.getDate("JOIN_DATE"));
                dto.setUserType(rs.getString("USER_TYPE"));
                dto.setIsWithdrawn(rs.getString("IS_WITHDRAWN"));

                // 2. [핵심] 크레딧 정보 매핑 (별칭 c에서 가져온 것)
                // getInt는 DB값이 NULL이면 0을 반환하므로 안전합니다.
                dto.setCurrentCredit(rs.getInt("CURRENT_CREDIT"));
            }

        } finally {
            db.dbClose(con, pstmt, rs);
        }

        return dto;
    }
}