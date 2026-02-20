package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dto.InquiryDTO;
import getconnection.GetConnection;

public class InquiryDAO {
    private static InquiryDAO instance;

    private InquiryDAO() {}

    public static InquiryDAO getInstance() {
        if (instance == null) instance = new InquiryDAO();
        return instance;
    }

    /**
     * [1] 다음 문의글 번호(PK) 미리 가져오기
     */
    public int selectNextInquiryId() throws SQLException {
        int nextId = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "SELECT SEQ_INQUIRY_ID.NEXTVAL FROM DUAL";
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                nextId = rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return nextId;
    }

    /**
     * [2] 문의글 등록
     */
    public int insertInquiry(InquiryDTO dto) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "INSERT INTO INQUIRY (inquiry_id, user_id, image_id, title, type, content, write_date) "
                       + "VALUES (?, ?, ?, ?, ?, ?, SYSDATE)";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, dto.getInquiryId());
            pstmt.setString(2, dto.getUserId());
            
            if(dto.getImageId() == 0) {
                 pstmt.setNull(3, java.sql.Types.INTEGER);
            } else {
                 pstmt.setInt(3, dto.getImageId());
            }
            
            pstmt.setString(4, dto.getTitle());
            pstmt.setString(5, dto.getType());
            pstmt.setString(6, dto.getContent());

            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }

    /**
     * [3] 첨부파일 등록
     */
    public int insertAttachment(int inquiryId, String fileName) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "INSERT INTO ATTACHMENT (attachment_id, inquiry_id, filename) "
                       + "VALUES (SEQ_ATTACHMENT_ID.NEXTVAL, ?, ?)";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, inquiryId);
            pstmt.setString(2, fileName);
            
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }
    
    /**
     * [4] 총 문의글 수 조회
     */
    public int selectTotalCount(String userId, String searchField, String searchText, String searchType) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        int count = 0;

        try {
            con = db.getConn();
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) FROM INQUIRY WHERE user_id = ? ");

            if (searchType != null && !searchType.isEmpty() && !"all".equals(searchType)) {
                sql.append(" AND type = ? ");
            }

            if (searchText != null && !searchText.trim().isEmpty()) {
                if ("title".equals(searchField)) {
                    sql.append(" AND title LIKE '%' || ? || '%' ");
                } else if ("content".equals(searchField)) {
                    sql.append(" AND content LIKE '%' || ? || '%' ");
                }
            }

            pstmt = con.prepareStatement(sql.toString());
            int idx = 1;
            pstmt.setString(idx++, userId);
            
            if (searchType != null && !searchType.isEmpty() && !"all".equals(searchType)) {
                pstmt.setString(idx++, searchType);
            }
            
            if (searchText != null && !searchText.trim().isEmpty()) {
                pstmt.setString(idx++, searchText);
            }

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
     * [5] 문의 목록 조회 (사용자용)
     */
    public List<InquiryDTO> selectInquiryList(String userId, int startRow, int endRow, String searchField, String searchText, String searchType) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        List<InquiryDTO> list = new ArrayList<>();

        try {
            con = db.getConn();
            StringBuilder sql = new StringBuilder();
            
            sql.append("SELECT * FROM ( ");
            sql.append("    SELECT rownum rnum, A.* FROM ( ");
            sql.append("        SELECT i.inquiry_id, i.type, i.title, i.write_date, ");
            sql.append("               CASE WHEN EXISTS (SELECT 1 FROM ANSWER a WHERE a.inquiry_id = i.inquiry_id) ");
            sql.append("                    THEN '답변완료' ");
            sql.append("                    ELSE '답변대기' ");
            sql.append("               END AS status ");
            sql.append("        FROM INQUIRY i ");
            sql.append("        WHERE i.user_id = ? ");

            if (searchType != null && !searchType.isEmpty() && !"all".equals(searchType)) {
                sql.append("    AND i.type = ? ");
            }

            if (searchText != null && !searchText.trim().isEmpty()) {
                if ("title".equals(searchField)) {
                    sql.append(" AND i.title LIKE '%' || ? || '%' ");
                } else if ("content".equals(searchField)) {
                    sql.append(" AND i.content LIKE '%' || ? || '%' ");
                }
            }
            
            sql.append("        ORDER BY i.inquiry_id DESC ");
            sql.append("    ) A ");
            sql.append("    WHERE rownum <= ? ");
            sql.append(") WHERE rnum >= ? ");

            pstmt = con.prepareStatement(sql.toString());
            int idx = 1;
            pstmt.setString(idx++, userId);

            if (searchType != null && !searchType.isEmpty() && !"all".equals(searchType)) {
                pstmt.setString(idx++, searchType);
            }

            if (searchText != null && !searchText.trim().isEmpty()) {
                pstmt.setString(idx++, searchText);
            }
            
            pstmt.setInt(idx++, endRow);
            pstmt.setInt(idx++, startRow);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                InquiryDTO dto = new InquiryDTO();
                dto.setInquiryId(rs.getInt("inquiry_id"));
                dto.setType(rs.getString("type"));
                dto.setTitle(rs.getString("title"));
                dto.setWriteDate(rs.getDate("write_date"));
                dto.setStatus(rs.getString("status"));
                list.add(dto);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }
    
    /**
     * [6] 문의 상세 조회 (이미지, 답변, 첨부파일 JOIN 포함)
     */
    public InquiryDTO selectInquiryDetail(int inquiryId) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        InquiryDTO dto = null;

        try {
            con = db.getConn();
            StringBuilder sql = new StringBuilder();
            
            sql.append("SELECT i.inquiry_id, i.user_id, i.type, i.title, i.content, i.write_date, ");
            sql.append("       img.title as img_title, img.thumbnail_url, img.price, img.image_id, ");
            sql.append("       a.content as ans_content, a.write_date as ans_date, ");
            sql.append("       att.filename ");
            sql.append("FROM INQUIRY i ");
            sql.append("LEFT JOIN IMAGE img ON i.image_id = img.image_id ");
            sql.append("LEFT JOIN ANSWER a ON i.inquiry_id = a.inquiry_id ");
            sql.append("LEFT JOIN ATTACHMENT att ON i.inquiry_id = att.inquiry_id ");
            sql.append("WHERE i.inquiry_id = ?");

            pstmt = con.prepareStatement(sql.toString());
            pstmt.setInt(1, inquiryId);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                dto = new InquiryDTO();
                dto.setInquiryId(rs.getInt("inquiry_id"));
                dto.setUserId(rs.getString("user_id"));
                dto.setType(rs.getString("type"));
                dto.setTitle(rs.getString("title"));
                dto.setContent(rs.getString("content")); 
                dto.setWriteDate(rs.getDate("write_date"));
                
                dto.setImageId(rs.getInt("image_id"));
                dto.setImageTitle(rs.getString("img_title"));
                dto.setImageThumbnail(rs.getString("thumbnail_url"));
                dto.setImagePrice(rs.getInt("price"));
                
                dto.setAnswerContent(rs.getString("ans_content"));
                dto.setAnswerDate(rs.getDate("ans_date"));
                
                dto.setFileName(rs.getString("filename"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return dto;
    }
    
    /**
     * [7] 관리자용 문의 목록 조회
     */
    public List<InquiryDTO> selectAdminInquiryList(String startDate, String endDate, String category, String replyStatus, int startRow, int endRow) throws SQLException {
        List<InquiryDTO> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            StringBuilder sql = new StringBuilder();
            
            sql.append("SELECT * FROM ( ");
            sql.append("    SELECT rownum rnum, A.* FROM ( ");
            sql.append("        SELECT i.inquiry_id, i.type, i.title, i.content, i.write_date, ");
            sql.append("               i.user_id, u.name as user_name, ");
            sql.append("               img.image_id, img.title as img_title, img.price, img.thumbnail_url, "); 
            sql.append("               att.filename, ");
            sql.append("               CASE WHEN EXISTS (SELECT 1 FROM ANSWER a WHERE a.inquiry_id = i.inquiry_id) ");
            sql.append("                    THEN '답변완료' ELSE '미답변' END as status ");
            sql.append("        FROM INQUIRY i ");
            sql.append("        LEFT JOIN USERS u ON i.user_id = u.user_id ");
            sql.append("        LEFT JOIN IMAGE img ON i.image_id = img.image_id ");
            sql.append("        LEFT JOIN ATTACHMENT att ON i.inquiry_id = att.inquiry_id ");
            sql.append("        WHERE 1=1 ");

            if (startDate != null && !startDate.isEmpty()) {
                sql.append(" AND i.write_date >= TO_DATE('" + startDate + "', 'YYYY-MM-DD') ");
            }
            if (endDate != null && !endDate.isEmpty()) {
                sql.append(" AND i.write_date < TO_DATE('" + endDate + "', 'YYYY-MM-DD') + 1 ");
            }
            if (category != null && !category.isEmpty()) {
                sql.append(" AND i.type = ? ");
            }
            if ("답변완료".equals(replyStatus)) {
                sql.append(" AND EXISTS (SELECT 1 FROM ANSWER a WHERE a.inquiry_id = i.inquiry_id) ");
            } else if ("미답변".equals(replyStatus)) {
                sql.append(" AND NOT EXISTS (SELECT 1 FROM ANSWER a WHERE a.inquiry_id = i.inquiry_id) ");
            }

            sql.append("        ORDER BY i.inquiry_id DESC ");
            sql.append("    ) A WHERE rownum <= ? ");
            sql.append(") WHERE rnum >= ? ");

            pstmt = con.prepareStatement(sql.toString());
            
            int idx = 1;
            if (category != null && !category.isEmpty()) { pstmt.setString(idx++, category); }
            pstmt.setInt(idx++, endRow);
            pstmt.setInt(idx++, startRow);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                InquiryDTO dto = new InquiryDTO();
                dto.setInquiryId(rs.getInt("inquiry_id"));
                dto.setType(rs.getString("type"));
                dto.setTitle(rs.getString("title"));
                dto.setContent(rs.getString("content"));
                dto.setWriteDate(rs.getDate("write_date"));
                dto.setUserId(rs.getString("user_id"));
                dto.setUserName(rs.getString("user_name"));
                dto.setStatus(rs.getString("status"));
                dto.setFileName(rs.getString("filename"));
                
                dto.setImageId(rs.getInt("image_id"));
                dto.setImageTitle(rs.getString("img_title"));
                dto.setImagePrice(rs.getInt("price"));
                dto.setImageThumbnail(rs.getString("thumbnail_url"));
                
                list.add(dto);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }

    /**
     * [8] 관리자용 문의 총 개수
     */
    public int countAdminInquiryList(String startDate, String endDate, String category, String replyStatus) throws SQLException {
        int count = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) FROM INQUIRY i WHERE 1=1 ");

            if (startDate != null && !startDate.isEmpty()) {
                sql.append(" AND i.write_date >= TO_DATE('" + startDate + "', 'YYYY-MM-DD') ");
            }
            if (endDate != null && !endDate.isEmpty()) {
                sql.append(" AND i.write_date < TO_DATE('" + endDate + "', 'YYYY-MM-DD') + 1 ");
            }
            if (category != null && !category.isEmpty()) {
                sql.append(" AND i.type = ? ");
            }
            if ("답변완료".equals(replyStatus)) {
                sql.append(" AND EXISTS (SELECT 1 FROM ANSWER a WHERE a.inquiry_id = i.inquiry_id) ");
            } else if ("미답변".equals(replyStatus)) {
                sql.append(" AND NOT EXISTS (SELECT 1 FROM ANSWER a WHERE a.inquiry_id = i.inquiry_id) ");
            }

            pstmt = con.prepareStatement(sql.toString());
            if (category != null && !category.isEmpty()) {
                pstmt.setString(1, category);
            }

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
     * [9] 문의글 삭제
     */
    public int deleteInquiry(int inquiryId) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();
        int result = 0;
        
        try {
            con = db.getConn();
            String sql = "DELETE FROM INQUIRY WHERE inquiry_id = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, inquiryId);
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }
    
    /**
     * [10] 사용자 ID에 맞는 문의 목록 조회 (단순 목록)
     */
    public List<InquiryDTO> selectMyInquiries(String userId) throws SQLException {
        List<InquiryDTO> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            String sql = "SELECT inquiry_id, write_date, type, title "
                       + "FROM INQUIRY WHERE user_id = ? ORDER BY inquiry_id DESC";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            
            rs = pstmt.executeQuery();
            while(rs.next()) {
                InquiryDTO dto = new InquiryDTO();
                dto.setInquiryId(rs.getInt("inquiry_id"));
                dto.setWriteDate(rs.getDate("write_date"));
                dto.setType(rs.getString("type"));
                dto.setTitle(rs.getString("title"));
                list.add(dto);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }
    
    /**
     * [12] 문의글 수정 (제목, 유형, 내용) - 추가됨
     */
    public int updateInquiry(InquiryDTO dto) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "UPDATE INQUIRY SET type = ?, title = ?, content = ? WHERE inquiry_id = ? AND user_id = ?";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, dto.getType());
            pstmt.setString(2, dto.getTitle());
            pstmt.setString(3, dto.getContent());
            pstmt.setInt(4, dto.getInquiryId());
            pstmt.setString(5, dto.getUserId());
            
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }

    /**
     * [13] 첨부파일 삭제 (수정 시 파일 교체용) - 추가됨
     */
    public int deleteAttachment(int inquiryId) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "DELETE FROM ATTACHMENT WHERE inquiry_id = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, inquiryId);
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }
}