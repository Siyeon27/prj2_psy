package dao;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import dto.MemberDTO;
import getconnection.GetConnection;

public class FindDAO {
    
    // 싱글톤 패턴
    private static FindDAO findDAO;
    private FindDAO() { }
    public static FindDAO getInstance() {
        if (findDAO == null) findDAO = new FindDAO();
        return findDAO;
    }

    /**
     * 이름과 이메일로 회원 정보 조회 (아이디 찾기용)
     * 반환: USER_ID, NAME, EMAIL, JOIN_DATE 정보가 담긴 MemberDTO
     */
    public MemberDTO selectMemberByNameEmail(String name, String email) throws SQLException, IOException {
        MemberDTO member = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            
            // 탈퇴하지 않은 회원('N') 중에서 이름과 이메일이 일치하는 사람 조회
            String sql = "SELECT USER_ID, NAME, EMAIL, JOIN_DATE " +
                         "FROM USERS " +
                         "WHERE NAME = ? AND EMAIL = ? AND IS_WITHDRAWN = 'N'";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, name);
            pstmt.setString(2, email);
            
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                member = new MemberDTO();
                member.setUserId(rs.getString("USER_ID"));
                member.setName(rs.getString("NAME"));
                member.setEmail(rs.getString("EMAIL"));
                member.setJoinDate(rs.getDate("JOIN_DATE"));
            }
            
        } finally {
            // JoinDAO와 동일하게 GetConnection의 dbClose 사용
            db.dbClose(con, pstmt, rs);
        }
        
        return member;
    }
    
 // 기존 FindDAO 클래스 안에 아래 메서드들을 추가하세요.

    // 1. 비밀번호 찾기용 회원 확인 (ID, 이름, 이메일 일치 여부)
    public boolean isValidMemberForPw(String userId, String name, String email) throws SQLException, IOException {
        boolean isValid = false;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "SELECT USER_ID FROM USERS WHERE USER_ID=? AND NAME=? AND EMAIL=? AND IS_WITHDRAWN='N'";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            pstmt.setString(2, name);
            pstmt.setString(3, email);
            
            rs = pstmt.executeQuery();
            if (rs.next()) {
                isValid = true;
            }
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return isValid;
    }

    // 2. 비밀번호 재설정 (업데이트)
    public int updatePassword(String userId, String newPw) throws SQLException, IOException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "UPDATE USERS SET PASSWORD = ? WHERE USER_ID = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, newPw);
            pstmt.setString(2, userId);
            
            result = pstmt.executeUpdate();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }
    

    // 현재 비밀번호 조회 (변경 전 중복 검사용)
    public String selectCurrentPassword(String userId) throws SQLException, IOException {
        String currentPw = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "SELECT PASSWORD FROM USERS WHERE USER_ID = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            
            rs = pstmt.executeQuery();
            if (rs.next()) {
                currentPw = rs.getString("PASSWORD");
            }
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return currentPw;
    }
}//class