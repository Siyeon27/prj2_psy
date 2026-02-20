package dao;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types; // [추가] DB에 NULL 값을 넣기 위해 필요합니다.

import dto.MemberDTO;
import getconnection.GetConnection;

public class JoinDAO {
    
    // 싱글톤 패턴
    private static JoinDAO joinDAO;
    private JoinDAO() { }
    public static JoinDAO getInstance() {
        if (joinDAO == null) joinDAO = new JoinDAO();
        return joinDAO;
    }

    // --- 중복 체크 메서드들 ---
    public int selectIdCount(String userId) throws SQLException, IOException { return selectCount("USER_ID", userId); }
    public int selectEmailCount(String email) throws SQLException, IOException { return selectCount("EMAIL", email); }
    public int selectPhoneCount(String phone) throws SQLException, IOException { return selectCount("PHONE", phone); }
    
    // 중복 체크 공통 로직
    private int selectCount(String columnName, String value) throws SQLException, IOException {
        int count = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn(); 
            String sql = "SELECT COUNT(*) FROM USERS WHERE " + columnName + " = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, value);
            rs = pstmt.executeQuery();
            if (rs.next()) count = rs.getInt(1);
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return count;
    }

    /**
     * 회원가입 (INSERT) - 트랜잭션 적용
     * 수정사항: 프로필 이미지가 null이거나 빈 문자열이면 DB에 NULL 저장
     */
    public int insertMember(MemberDTO dto) throws SQLException, IOException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmtUser = null;
        PreparedStatement pstmtCredit = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            con.setAutoCommit(false); // [트랜잭션 시작]

            // 1. USERS 테이블 INSERT
            StringBuilder sqlUser = new StringBuilder();
            sqlUser.append("INSERT INTO USERS (USER_ID, EMAIL, PASSWORD, NAME, PHONE, PROFILE_IMAGE, JOIN_DATE, USER_TYPE, IS_WITHDRAWN) ");
            sqlUser.append("VALUES (?, ?, ?, ?, ?, ?, SYSDATE, 'U', 'N')");

            pstmtUser = con.prepareStatement(sqlUser.toString());
            pstmtUser.setString(1, dto.getUserId());
            pstmtUser.setString(2, dto.getEmail());
            pstmtUser.setString(3, dto.getPassword());
            pstmtUser.setString(4, dto.getName());
            pstmtUser.setString(5, dto.getPhone());
            
            // [수정된 부분] 프로필 이미지 NULL 처리 로직
            String profileImg = dto.getProfileImage();
            if (profileImg != null && !profileImg.isEmpty()) {
                // 값이 있으면 그대로 저장
                pstmtUser.setString(6, profileImg);
            } else {
                // 값이 없으면(null 또는 빈문자열) DB에 NULL 저장
                pstmtUser.setNull(6, Types.VARCHAR);
            }
            
            int resultUser = pstmtUser.executeUpdate();

            // 2. USER_CREDIT 테이블 INSERT
            // 가입 시 기본 크레딧 1000 지급
            String sqlCredit = "INSERT INTO USER_CREDIT (USER_ID, CURRENT_CREDIT) VALUES (?, 1000)";
            
            pstmtCredit = con.prepareStatement(sqlCredit);
            pstmtCredit.setString(1, dto.getUserId());
            
            int resultCredit = pstmtCredit.executeUpdate();

            // 3. 트랜잭션 완료 처리
            if (resultUser > 0 && resultCredit > 0) {
                con.commit();
                result = 1; // 성공
            } else {
                con.rollback();
            }

        } catch (SQLException | IOException e) {
            // 에러 발생 시 롤백
            if (con != null) try { con.rollback(); } catch (SQLException ex) {}
            throw e;
        } finally {
            // 자원 해제
            if (pstmtCredit != null) try { pstmtCredit.close(); } catch(SQLException ex) {}
            if (pstmtUser != null) try { pstmtUser.close(); } catch(SQLException ex) {}
            if (con != null) { try { con.setAutoCommit(true); con.close(); } catch (SQLException ex) {} }
        }
        return result;
    }
}