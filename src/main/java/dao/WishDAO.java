package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dto.WishDTO;
import getconnection.GetConnection;

public class WishDAO {
    private static WishDAO instance;

    private WishDAO() {}

    public static WishDAO getInstance() {
        if (instance == null) {
            instance = new WishDAO();
        }
        return instance;
    }

    // 1. 위시리스트 조회 (기본)
    public List<WishDTO> selectWishList(String userId) throws SQLException {
        return selectWishList(userId, "recent");
    }

    // 2. 위시리스트 조회 (정렬 옵션 포함)
    public List<WishDTO> selectWishList(String userId, String sort) throws SQLException {
        List<WishDTO> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn(); 

            StringBuilder sql = new StringBuilder();
            sql.append(" SELECT w.wish_id, w.user_id, w.image_id, i.title, i.thumbnail_url, i.price ");
            sql.append(" FROM   WISHLIST w  ");
            sql.append(" JOIN   IMAGE i ON w.image_id = i.image_id ");
            sql.append(" WHERE  w.user_id = ? ");

            // 정렬 조건
            if ("price_asc".equals(sort)) {
                sql.append(" ORDER BY i.price ASC ");
            } else if ("price_desc".equals(sort)) {
                sql.append(" ORDER BY i.price DESC ");
            } else if ("oldest".equals(sort)) {
                sql.append(" ORDER BY w.wish_id ASC ");
            } else {
                sql.append(" ORDER BY w.wish_id DESC "); // 최신순 (기본)
            }

            pstmt = con.prepareStatement(sql.toString());
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                WishDTO dto = new WishDTO();
                dto.setWishId(rs.getInt("wish_id"));
                dto.setUserId(rs.getString("user_id"));
                dto.setImageId(rs.getInt("image_id"));
                dto.setTitle(rs.getString("title"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url")); 
                dto.setPrice(rs.getInt("price"));
                
                list.add(dto);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }

    // 3. 중복 확인 (내가 좋아요를 눌렀는지 확인)
    public int checkWishExist(String userId, int imageId) throws SQLException {
        int count = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            
            String sql = "SELECT count(*) FROM WISHLIST WHERE user_id = ? AND image_id = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            pstmt.setInt(2, imageId);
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

    // 4. 위시리스트 추가
    public int insertWish(String userId, int imageId) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            
            String sql = "INSERT INTO WISHLIST(wish_id, user_id, image_id) VALUES(SEQ_WISH_ID.nextval, ?, ?)";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            pstmt.setInt(2, imageId);
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }

    // 5. 위시리스트 삭제
    public int deleteWish(String userId, int imageId) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            
            String sql = "DELETE FROM WISHLIST WHERE user_id = ? AND image_id = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            pstmt.setInt(2, imageId);
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }

    // [추가] 6. 특정 이미지의 총 좋아요 수 조회 (상세 페이지 표시용)
    public int selectTotalWishCount(int imageId) throws SQLException {
        int count = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            // user_id 조건 없이 image_id로만 카운트
            String sql = "SELECT COUNT(*) FROM WISHLIST WHERE image_id = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, imageId);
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
}