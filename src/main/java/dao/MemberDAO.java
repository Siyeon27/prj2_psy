package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dto.MemberDTO;
import getconnection.GetConnection; 

public class MemberDAO {
    // 싱글톤 패턴
    private static MemberDAO instance = new MemberDAO();
    private MemberDAO() {}
    public static MemberDAO getInstance() { return instance; }

    // ==========================================================
    //  [Part 1] 관리자 및 조회 기능
    // ==========================================================

    // 1. 오늘 가입한 멤버 조회
    public List<MemberDTO> selectRecentMember() throws SQLException {
        List<MemberDTO> list = new ArrayList<MemberDTO>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = GetConnection.getInstance().getConn();
            String sql = "SELECT * FROM USERS WHERE TRUNC(JOIN_DATE) = TO_DATE(SYSDATE) AND IS_WITHDRAWN = 'N'";
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                MemberDTO mDTO = new MemberDTO();
                mDTO.setUserId(rs.getString("user_id"));
                mDTO.setName(rs.getString("name"));
                mDTO.setJoinDate(rs.getDate("join_date"));
                
                list.add(mDTO);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }
        return list;
    }

    // 2. 모든 멤버 숫자(탈퇴 제외)
    public int selectCntAllMembers() throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = GetConnection.getInstance().getConn();
            String sql = "SELECT COUNT(USER_ID) AS CNT FROM USERS WHERE IS_WITHDRAWN = 'N'";
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            if(rs.next()) {
                result = rs.getInt("cnt");
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }
        return result;
    }

    // 3. 검색한 멤버 목록 (단순 리스트 조회용)
    public List<MemberDTO> selectSearchedMember(String whereQuery) throws SQLException {
        List<MemberDTO> result = new ArrayList<MemberDTO>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = GetConnection.getInstance().getConn();
            String sql = "SELECT USER_ID, NAME, JOIN_DATE, EMAIL, PHONE FROM USERS " + whereQuery;
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                MemberDTO mDTO = new MemberDTO();
                mDTO.setUserId(rs.getString("user_id"));
                mDTO.setName(rs.getString("name"));
                mDTO.setJoinDate(rs.getDate("join_date"));
                mDTO.setEmail(rs.getString("email"));
                mDTO.setPhone(rs.getString("phone"));
                
                result.add(mDTO);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }
        return result;
    }

    // [추가] 3-1. 페이징과 정렬이 적용된 멤버 목록 조회 (ORDER BY 필수 적용)
    public List<MemberDTO> selectMembersByPaging(String whereQuery, String orderQuery, int startNum, int endNum) throws SQLException {
        List<MemberDTO> result = new ArrayList<MemberDTO>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = GetConnection.getInstance().getConn();
            
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT * FROM ( ");
            // [핵심 수정] OVER() 안에 ORDER BY가 반드시 있어야 함
            sql.append("   SELECT ROW_NUMBER() OVER (ORDER BY ").append(orderQuery).append(") AS rnum, ");
            sql.append("   u.user_id, u.name, u.join_date, u.email, u.phone, NVL(c.current_credit, 0) as current_credit ");
            sql.append("   FROM USERS u ");
            sql.append("   LEFT JOIN USER_CREDIT c ON u.user_id = c.user_id ");
            sql.append("   ").append(whereQuery); 
            sql.append(") WHERE rnum BETWEEN ? AND ?");
            
            pstmt = con.prepareStatement(sql.toString());
            pstmt.setInt(1, startNum);
            pstmt.setInt(2, endNum);
            
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                MemberDTO mDTO = new MemberDTO();
                mDTO.setUserId(rs.getString("user_id"));
                mDTO.setName(rs.getString("name"));
                mDTO.setJoinDate(rs.getDate("join_date"));
                mDTO.setEmail(rs.getString("email"));
                mDTO.setPhone(rs.getString("phone"));
                mDTO.setCurrentCredit(rs.getInt("current_credit"));
                
                result.add(mDTO);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }
        return result;
    }

    // [추가] 3-2. 검색 조건에 맞는 총 회원 수 조회 (페이징 계산용)
    public int selectCntBySearch(String whereQuery) throws SQLException {
        int count = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = GetConnection.getInstance().getConn();
            String sql = "SELECT COUNT(u.user_id) FROM USERS u " + whereQuery;
            
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            if(rs.next()) {
                count = rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }
        return count;
    }

    // 4. 멤버 한 명의 상세정보 (크레딧 포함)
    public MemberDTO getMemberInfo(String userId) throws SQLException {
        MemberDTO result = new MemberDTO();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = GetConnection.getInstance().getConn();
            String sql = "SELECT u.user_id, u.name, u.email, u.phone, "
                       + "       c.current_credit, NVL(SUM(o.total_amount), 0) as totalcredit "
                       + "FROM users u "
                       + "JOIN user_credit c ON u.user_id = c.user_id "
                       + "LEFT JOIN credit_order o ON o.user_id = u.user_id "
                       + "WHERE u.user_id = ? "
                       + "GROUP BY u.user_id, u.name, u.email, u.phone, c.current_credit";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();
            
            if(rs.next()) {
                result.setUserId(rs.getString("user_id"));
                result.setName(rs.getString("name"));
                result.setEmail(rs.getString("email"));
                result.setPhone(rs.getString("phone"));
                result.setCurrentCredit(rs.getInt("current_credit"));
                result.setTotalCredit(rs.getInt("totalcredit"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }
        return result;
    }

    // 5. 다운로드 취소 시 크레딧 환불
    public int updateCancelDownload(String userId, int price) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        
        try {
            con = GetConnection.getInstance().getConn();
            String sql = "UPDATE USER_CREDIT SET CURRENT_CREDIT = CURRENT_CREDIT + ? WHERE USER_ID=?";
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, price);
            pstmt.setString(2, userId);
            
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, null);
        }
        return result;
    }

    // 6. 크레딧 주문 취소 시 사용자 크레딧 차감
    public int updateCancelOrder(String userId, int price) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        
        try {
            con = GetConnection.getInstance().getConn();
            String sql = "UPDATE USER_CREDIT SET CURRENT_CREDIT = CURRENT_CREDIT - ? WHERE USER_ID=?";
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, price);
            pstmt.setString(2, userId);
            
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, null);
        }
        return result;
    }

    // 7. 전체 멤버 리스트 조회 (수정됨: 탈퇴 회원 제외 및 최신순 정렬)
    public List<MemberDTO> selectAllMember() throws SQLException {
        List<MemberDTO> result = new ArrayList<MemberDTO>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = GetConnection.getInstance().getConn();
            // [수정된 부분] WHERE IS_WITHDRAWN = 'N' 추가, ORDER BY 추가
            String sql = "SELECT USER_ID, NAME, JOIN_DATE, EMAIL, PHONE FROM USERS WHERE IS_WITHDRAWN = 'N' ORDER BY JOIN_DATE DESC";
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                MemberDTO mDTO = new MemberDTO();
                mDTO.setUserId(rs.getString("user_id"));
                mDTO.setName(rs.getString("name"));
                mDTO.setJoinDate(rs.getDate("join_date"));
                mDTO.setEmail(rs.getString("email"));
                mDTO.setPhone(rs.getString("phone"));
                
                result.add(mDTO);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }
        return result;
    }

    // ==========================================================
    //  [Part 2] 회원 정보 수정 및 인증
    // ==========================================================

    // 8. 회원 정보 수정
    public int updateMember(MemberDTO member) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        int result = 0;
        
        try {
            con = GetConnection.getInstance().getConn();
            String sql = "UPDATE USERS SET NAME=?, PHONE=? WHERE USER_ID=?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, member.getName());
            pstmt.setString(2, member.getPhone());
            pstmt.setString(3, member.getUserId());
            
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, null);
        }
        return result;
    }

    // 9. 비밀번호 확인
    public boolean checkPassword(String userId, String password) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean result = false;

        try {
            con = GetConnection.getInstance().getConn();
            String sql = "SELECT * FROM USERS WHERE USER_ID=? AND PASSWORD=?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            pstmt.setString(2, password);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                result = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }
        return result;
    }

    // 10. 비밀번호 변경
    public int updatePassword(String userId, String newPassword) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        int result = 0;

        try {
            con = GetConnection.getInstance().getConn();
            String sql = "UPDATE USERS SET PASSWORD=? WHERE USER_ID=?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, newPassword);
            pstmt.setString(2, userId);
            
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, null);
        }
        return result;
    }
    
    // 11. 프로필 이미지 업데이트
    public int updateProfileImage(String userId, String fileName) throws SQLException {
         Connection con = null;
         PreparedStatement pstmt = null;
         int result = 0;

         try {
             con = GetConnection.getInstance().getConn();
             String sql = "UPDATE USERS SET PROFILE_IMAGE=? WHERE USER_ID=?";
             pstmt = con.prepareStatement(sql);
             pstmt.setString(1, fileName);
             pstmt.setString(2, userId);
             
             result = pstmt.executeUpdate();
         } catch (Exception e) {
             e.printStackTrace();
         } finally {
             GetConnection.getInstance().dbClose(con, pstmt, null);
         }
         return result;
    }

    // 12. 회원 탈퇴 처리
    public int updateWithdrawal(String userId) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        int result = 0;

        try {
            con = GetConnection.getInstance().getConn();
            String sql = "UPDATE USERS SET IS_WITHDRAWN='Y' WHERE USER_ID=?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, null);
        }
        return result;
    }

    // 13. 전화번호 중복 확인
    public boolean isPhoneDuplicate(String userId, String phone) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean isDuplicate = false;

        try {
            con = GetConnection.getInstance().getConn();
            String sql = "SELECT COUNT(*) FROM USERS WHERE PHONE=? AND USER_ID != ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, phone);
            pstmt.setString(2, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                if (rs.getInt(1) > 0) {
                    isDuplicate = true; // 중복 있음
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            GetConnection.getInstance().dbClose(con, pstmt, rs);
        }
        return isDuplicate;
    }
}