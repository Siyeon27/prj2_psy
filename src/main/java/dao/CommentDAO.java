package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dto.CommentDTO;
import getconnection.GetConnection;

public class CommentDAO {
    private static CommentDAO instance;

    private CommentDAO() {}

    public static CommentDAO getInstance() {
        if (instance == null) {
            instance = new CommentDAO();
        }
        return instance;
    }

    // ==========================================
    // [1] 관리자용 목록 조회 (페이징 + 검색 + 조인)
    // ==========================================
    public List<CommentDTO> selectAdminCommentList(String startDate, String endDate, 
                                                   String category, String keyword, 
                                                   int startRow, int pageSize) throws SQLException {
        List<CommentDTO> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            StringBuilder sql = new StringBuilder();

            sql.append(" SELECT * FROM ( ");
            sql.append("    SELECT rownum AS rnum, A.* FROM ( ");
            
            sql.append("        SELECT c.COMMENT_ID, c.IMAGE_ID, c.USER_ID, c.CONTENT, c.COMMENT_DATE, ");
            sql.append("               NVL(u.NAME, '탈퇴회원') as NAME, ");      
            sql.append("               NVL(i.TITLE, '삭제된상품') as TITLE, ");  
            sql.append("               i.THUMBNAIL_URL, ");
            sql.append("               cat.CATEGORY_NAME ");
            sql.append("        FROM comments c ");
            sql.append("        LEFT JOIN users u ON c.USER_ID = u.USER_ID ");              
            sql.append("        LEFT JOIN image i ON c.IMAGE_ID = i.IMAGE_ID ");            
            sql.append("        LEFT JOIN category cat ON i.CATEGORY_ID = cat.CATEGORY_ID "); 
            sql.append("        WHERE 1=1 ");

            if (startDate != null && !startDate.isEmpty() && endDate != null && !endDate.isEmpty()) {
                sql.append(" AND c.COMMENT_DATE BETWEEN TO_DATE(?, 'YYYY-MM-DD') AND TO_DATE(?, 'YYYY-MM-DD HH24:MI:SS') "); 
            }
            if (category != null && !category.isEmpty()) {
                sql.append(" AND cat.CATEGORY_NAME = ? "); 
            }
            if (keyword != null && !keyword.isEmpty()) {
                sql.append(" AND i.TITLE LIKE ? ");
            }

            sql.append("        ORDER BY c.COMMENT_DATE DESC ");
            sql.append("    ) A ");
            sql.append(") WHERE rnum BETWEEN ? AND ? ");

            pstmt = con.prepareStatement(sql.toString());

            int pIndex = 1;
            if (startDate != null && !startDate.isEmpty() && endDate != null && !endDate.isEmpty()) {
                pstmt.setString(pIndex++, startDate);
                pstmt.setString(pIndex++, endDate + " 23:59:59");
            }
            if (category != null && !category.isEmpty()) {
                pstmt.setString(pIndex++, category);
            }
            if (keyword != null && !keyword.isEmpty()) {
                pstmt.setString(pIndex++, "%" + keyword + "%");
            }

            // 페이징 범위 설정
            int startNum = startRow + 1;
            int endNum = startRow + pageSize;
            pstmt.setInt(pIndex++, startNum);
            pstmt.setInt(pIndex++, endNum);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                CommentDTO dto = new CommentDTO();
                dto.setCommentId(rs.getInt("COMMENT_ID"));
                dto.setImageId(rs.getInt("IMAGE_ID"));
                dto.setUserId(rs.getString("USER_ID"));
                dto.setContent(rs.getString("CONTENT"));
                // 날짜 시간까지 정확히 가져오기 위해 getTimestamp 사용
                dto.setCommentDate(rs.getTimestamp("COMMENT_DATE")); 
                dto.setUserName(rs.getString("NAME"));
                dto.setTitle(rs.getString("TITLE"));
                dto.setThumbnailUrl(rs.getString("THUMBNAIL_URL"));
                dto.setCategory(rs.getString("CATEGORY_NAME"));
                list.add(dto);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }

    // ==========================================
    // [2] 전체 데이터 개수 조회 (페이징 계산용)
    // ==========================================
    public int selectCommentCount(String startDate, String endDate, String category, String keyword) throws SQLException {
        int count = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            StringBuilder sql = new StringBuilder();

            sql.append(" SELECT COUNT(*) FROM comments c ");
            sql.append(" LEFT JOIN image i ON c.IMAGE_ID = i.IMAGE_ID ");            
            sql.append(" LEFT JOIN category cat ON i.CATEGORY_ID = cat.CATEGORY_ID "); 
            sql.append(" WHERE 1=1 ");

            if (startDate != null && !startDate.isEmpty() && endDate != null && !endDate.isEmpty()) {
                sql.append(" AND c.COMMENT_DATE BETWEEN TO_DATE(?, 'YYYY-MM-DD') AND TO_DATE(?, 'YYYY-MM-DD HH24:MI:SS') "); 
            }
            if (category != null && !category.isEmpty()) {
                sql.append(" AND cat.CATEGORY_NAME = ? "); 
            }
            if (keyword != null && !keyword.isEmpty()) {
                sql.append(" AND i.TITLE LIKE ? ");
            }

            pstmt = con.prepareStatement(sql.toString());

            int pIndex = 1;
            if (startDate != null && !startDate.isEmpty() && endDate != null && !endDate.isEmpty()) {
                pstmt.setString(pIndex++, startDate);
                pstmt.setString(pIndex++, endDate + " 23:59:59");
            }
            if (category != null && !category.isEmpty()) {
                pstmt.setString(pIndex++, category);
            }
            if (keyword != null && !keyword.isEmpty()) {
                pstmt.setString(pIndex++, "%" + keyword + "%");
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

    // ==========================================
    // [3] 댓글 삭제
    // ==========================================
    public int deleteComment(int commentId) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "DELETE FROM comments WHERE COMMENT_ID = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, commentId);
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }

    // ==========================================
    // [4] 내 댓글 목록 조회 (사용자용)
    // ==========================================
    public List<CommentDTO> selectMyComments(String userId) throws SQLException {
        List<CommentDTO> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            StringBuilder sql = new StringBuilder();
            
            // 댓글(c) + 이미지(i) 정보 조인
            sql.append(" SELECT c.comment_id, c.image_id, c.content, c.comment_date, ");
            sql.append("        i.title, i.thumbnail_url ");
            sql.append(" FROM   COMMENTS c ");
            sql.append(" JOIN   IMAGE i ON c.image_id = i.image_id ");
            sql.append(" WHERE  c.user_id = ? ");
            sql.append(" ORDER BY c.comment_date DESC ");

            pstmt = con.prepareStatement(sql.toString());
            pstmt.setString(1, userId);
            
            rs = pstmt.executeQuery();

            while (rs.next()) {
                CommentDTO dto = new CommentDTO();
                dto.setCommentId(rs.getInt("comment_id"));
                dto.setImageId(rs.getInt("image_id"));
                dto.setContent(rs.getString("content"));
                
                // 시간 정보를 포함하기 위해 getTimestamp 사용 권장
                dto.setCommentDate(rs.getTimestamp("comment_date")); 
                
                dto.setTitle(rs.getString("title"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                
                list.add(dto);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            // 자원 해제
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }
    
    // ==========================================
    // [5] 댓글 ID로 작성자(UserID) 조회 (첫 번째 코드에서 병합)
    // ==========================================
    public String selectUserId(int commentId) throws SQLException {
        String result = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            String sql = " SELECT user_id FROM comments WHERE comment_id = ? ";
            pstmt = con.prepareStatement(sql);
            
            pstmt.setInt(1, commentId);
            
            rs = pstmt.executeQuery();
            
            if(rs.next()) {
                result = rs.getString("user_id");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return result;
    }
    
    public List<CommentDTO> selectCommentsByImage(int imageId) throws SQLException {
        List<CommentDTO> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = " SELECT c.*, u.NAME FROM comments c "
                       + " JOIN users u ON c.USER_ID = u.USER_ID "
                       + " WHERE c.IMAGE_ID = ? ORDER BY c.COMMENT_DATE ASC ";
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, imageId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                CommentDTO dto = new CommentDTO();
                dto.setCommentId(rs.getInt("COMMENT_ID"));
                dto.setImageId(rs.getInt("IMAGE_ID"));
                dto.setUserId(rs.getString("USER_ID"));
                dto.setUserName(rs.getString("NAME")); // JOIN으로 가져온 이름
                dto.setContent(rs.getString("CONTENT"));
                dto.setCommentDate(rs.getTimestamp("COMMENT_DATE"));
                list.add(dto);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }

    // [추가] 2. 새로운 댓글 등록
    public int insertComment(CommentDTO dto) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = " INSERT INTO comments (COMMENT_ID, IMAGE_ID, USER_ID, CONTENT, COMMENT_DATE) "
                    + " VALUES ((SELECT NVL(MAX(COMMENT_ID), 0) + 1 FROM comments), ?, ?, ?, SYSDATE) ";
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, dto.getImageId());
            pstmt.setString(2, dto.getUserId());
            pstmt.setString(3, dto.getContent());
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }

    // [추가] 3. 댓글 내용 수정
    public int updateComment(int commentId, String content) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = " UPDATE comments SET CONTENT = ? WHERE COMMENT_ID = ? ";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, content);
            pstmt.setInt(2, commentId);
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }
    
 // ... 기존 코드 아래에 추가 ...

    // [추가] 카테고리 목록 조회 (JSP 드롭다운용)
    public List<String> selectCategoryNameList() throws SQLException {
        List<String> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            // 카테고리 테이블에서 이름만 가져옴 (ID 순서 혹은 이름 순서로 정렬)
            String sql = " SELECT CATEGORY_NAME FROM CATEGORY ORDER BY CATEGORY_ID ASC ";
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                list.add(rs.getString("CATEGORY_NAME"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }
}