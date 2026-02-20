package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dto.WithdrawalDTO;
import getconnection.GetConnection;

public class WithdrawalDAO {
    
    // 1. Singleton Pattern (Eager Initialization)
    private static WithdrawalDAO instance = new WithdrawalDAO();
    
    private WithdrawalDAO() {}
    
    public static WithdrawalDAO getInstance() { 
        return instance; 
    }

    /**
     * 탈퇴 사유 저장 (Insert)
     * - 시퀀스 대신 서브쿼리(MAX+1) 사용
     */
    public int insertWithdrawal(WithdrawalDTO dto) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        int result = 0;

        try {
            con = GetConnection.getInstance().getConn();
            
            // 시퀀스 대신 (MAX + 1) 로직 적용
            String sql = "INSERT INTO WITHDRAWAL (WITHDRAWAL_ID, USER_ID, REASON, WITHDRAWAL_DATE) "
                       + "VALUES ((SELECT NVL(MAX(WITHDRAWAL_ID), 0) + 1 FROM WITHDRAWAL), ?, ?, SYSDATE)";
            
            pstmt = con.prepareStatement(sql);
            
            // DTO의 getter 메서드 사용
            pstmt.setString(1, dto.getUserId());
            pstmt.setString(2, dto.getReason());
            
            result = pstmt.executeUpdate();
            
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, null);
        }
        return result;
    }

    /**
     * 탈퇴한 전체 사용자 수 조회
     */
    public int selectCntWithdrawal() throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int result = 0;
        
        try {
            con = GetConnection.getInstance().getConn();
            
            String sql = "SELECT COUNT(USER_ID) AS CNT FROM WITHDRAWAL";
            
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                result = rs.getInt("CNT");
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }
        
        return result;
    }
    
    /**
     * 탈퇴한 전체 사용자 목록 조회
     * - Users 테이블과 조인하여 상세 정보 조회
     * - 수정됨: U.NAME 추가 및 DTO 매핑
     */
    public List<WithdrawalDTO> selectAllWithdrawal() throws SQLException {
        List<WithdrawalDTO> list = new ArrayList<WithdrawalDTO>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = GetConnection.getInstance().getConn();
            
            StringBuilder sql = new StringBuilder();
            // [수정] U.NAME 컬럼 추가
            sql.append("SELECT W.WITHDRAWAL_ID, U.USER_ID, U.NAME, U.PHONE, U.EMAIL, W.REASON, W.WITHDRAWAL_DATE ");
            sql.append("FROM WITHDRAWAL W, USERS U ");
            sql.append("WHERE W.USER_ID = U.USER_ID ");
            sql.append("ORDER BY W.WITHDRAWAL_DATE DESC"); // 최신순 정렬
            
            pstmt = con.prepareStatement(sql.toString());
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                WithdrawalDTO wDTO = new WithdrawalDTO();
                wDTO.setNo(rs.getInt("WITHDRAWAL_ID"));
                wDTO.setUserId(rs.getString("USER_ID"));
                
                // [수정] 이름 매핑 추가
                wDTO.setName(rs.getString("NAME")); 
                
                wDTO.setPhone(rs.getString("PHONE"));
                wDTO.setEmail(rs.getString("EMAIL"));
                wDTO.setReason(rs.getString("REASON"));
                wDTO.setWithdrawDate(rs.getDate("WITHDRAWAL_DATE"));
                
                list.add(wDTO);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }

        return list;
    }
    
    /**
     * 탈퇴 사용자 검색
     * - 수정됨: U.NAME 추가 및 DTO 매핑
     * @param query where 절 이후에 들어갈 조건문
     */
    public List<WithdrawalDTO> selectSearchedWithdrawal(String query) throws SQLException {
        List<WithdrawalDTO> list = new ArrayList<WithdrawalDTO>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = GetConnection.getInstance().getConn();
            
            StringBuilder sql = new StringBuilder();
            // [수정] U.NAME 컬럼 추가
            sql.append("SELECT W.WITHDRAWAL_ID, U.USER_ID, U.NAME, U.PHONE, U.EMAIL, W.REASON, W.WITHDRAWAL_DATE ");
            sql.append("FROM WITHDRAWAL W, USERS U ");
            sql.append("WHERE W.USER_ID = U.USER_ID ");
            sql.append(query); // 동적 쿼리 추가
            
            pstmt = con.prepareStatement(sql.toString());
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                WithdrawalDTO wDTO = new WithdrawalDTO();
                wDTO.setNo(rs.getInt("WITHDRAWAL_ID"));
                wDTO.setUserId(rs.getString("USER_ID"));
                
                // [수정] 이름 매핑 추가
                wDTO.setName(rs.getString("NAME"));
                
                wDTO.setPhone(rs.getString("PHONE"));
                wDTO.setEmail(rs.getString("EMAIL"));
                wDTO.setReason(rs.getString("REASON"));
                wDTO.setWithdrawDate(rs.getDate("WITHDRAWAL_DATE"));
                
                list.add(wDTO);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }
        
        return list;
    }
}