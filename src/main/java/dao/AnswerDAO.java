package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import dto.AnswerDTO;
import getconnection.GetConnection;

public class AnswerDAO {
    private static AnswerDAO instance;

    private AnswerDAO() {}

    public static AnswerDAO getInstance() {
        if (instance == null) {
            instance = new AnswerDAO();
        }
        return instance;
    }

    /**
     * [조회] 문의 번호(inquiryId)에 해당하는 답변 가져오기
     * (텍스트 코드의 selectAnswerByInquiry 기능 포함 + 데이터 확장)
     */
    public AnswerDTO selectAnswerByInquiry(int inquiryId) throws SQLException {
        AnswerDTO dto = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            // JOIN 없이 ANSWER 테이블에서 조회 (효율성 및 데이터 무결성)
            String sql = "SELECT answer_id, user_id, content, write_date "
                       + "FROM ANSWER WHERE inquiry_id = ?";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, inquiryId);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                dto = new AnswerDTO();
                dto.setAnswerId(rs.getInt("answer_id"));
                dto.setInquiryId(inquiryId);
                dto.setUserId(rs.getString("user_id"));
                dto.setContent(rs.getString("content"));
                dto.setWriteDate(rs.getDate("write_date"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return dto;
    }

    /**
     * [확인] 답변 존재 여부 확인 (개수 반환)
     * (텍스트 코드의 selectAnswerIsExists 기능을 위해 사용됨)
     */
    public int selectAnswerCount(int inquiryId) throws SQLException {
        int count = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "SELECT COUNT(*) FROM ANSWER WHERE inquiry_id = ?";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, inquiryId);

            rs = pstmt.executeQuery();
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return count;
    }

    /**
     * [등록] 답변 등록 (관리자용)
     * (기존 시스템 유지를 위해 포함)
     */
    public int insertAnswer(AnswerDTO dto) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "INSERT INTO ANSWER (answer_id, user_id, inquiry_id, content, write_date) "
                       + "VALUES (SEQ_ANSWER_ID.NEXTVAL, ?, ?, ?, SYSDATE)";

            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, dto.getUserId());    // 관리자 ID
            pstmt.setInt(2, dto.getInquiryId());    // 문의글 ID
            pstmt.setString(3, dto.getContent());   // 답변 내용

            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }
    
    /**
     * 답변 내용 수정
     */
    public int updateAnswer(AnswerDTO dto) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            // 답변 내용과 수정일(작성일)을 현재 시간으로 업데이트
            String sql = "UPDATE ANSWER SET content = ?, write_date = SYSDATE WHERE inquiry_id = ?";

            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, dto.getContent());   // 변경할 내용
            pstmt.setInt(2, dto.getInquiryId());    // 대상 문의글 ID

            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }
}