package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import dto.DownloadDTO;
import getconnection.GetConnection;

public class DownloadDAO {
    private static DownloadDAO instance = new DownloadDAO();
    private DownloadDAO() {}
    public static DownloadDAO getInstance() { return instance; }

    // ============================================================
    // [1] 사용자용 기능 (내 서재, 다운로드, 파일 확인 등)
    // ============================================================

    // 1. 다운로드 권한 생성
    public int insertDownload(Connection con, String userId, int imageId) throws SQLException {
        PreparedStatement pstmt = null;
        int result = 0;
        String sql = "INSERT INTO DOWNLOAD (download_id, user_id, image_id, start_date, end_date) "
                   + "VALUES (SEQ_DOWNLOAD_ID.NEXTVAL, ?, ?, SYSDATE, SYSDATE + 7)";
        try {
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            pstmt.setInt(2, imageId);
            result = pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
        }
        return result;
    }

    // 2. 내 다운로드 목록 조회
    public List<DownloadDTO> selectDownloadList(String userId, String sort) throws SQLException {
        List<DownloadDTO> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            StringBuilder sql = new StringBuilder();
            
            sql.append(" SELECT d.download_id, d.image_id, d.start_date, d.end_date, ");
            sql.append("        TRUNC(d.end_date - SYSDATE) as remaining_days, ");
            sql.append("        i.title, i.thumbnail_url, i.extension, ");
            sql.append("        NVL(p.is_canceled, 'N') as is_canceled ");
            sql.append(" FROM   DOWNLOAD d ");
            sql.append(" JOIN   IMAGE i ON d.image_id = i.image_id ");
            sql.append(" LEFT JOIN IMAGE_PURCHASE p ");
            sql.append("   ON d.user_id = p.user_id ");
            sql.append("   AND d.image_id = p.image_id ");
            sql.append("   AND ABS(d.start_date - CAST(p.purchase_date AS DATE)) < 0.0007 "); 
            sql.append(" WHERE  d.user_id = ? ");
            
            if ("oldest".equals(sort)) {
                sql.append(" ORDER BY d.start_date ASC ");
            } else {
                sql.append(" ORDER BY d.start_date DESC ");
            }

            pstmt = con.prepareStatement(sql.toString());
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                DownloadDTO dto = new DownloadDTO();
                dto.setDownloadId(rs.getInt("download_id"));
                dto.setImageId(rs.getInt("image_id"));
                dto.setStartDate(rs.getDate("start_date"));
                dto.setEndDate(rs.getDate("end_date"));
                dto.setRemainingDays(rs.getInt("remaining_days"));
                dto.setTitle(rs.getString("title"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                String ext = rs.getString("extension");
                dto.setExtension(ext != null ? ext : "JPG");
                dto.setIsCanceled(rs.getString("is_canceled"));
                
                list.add(dto);
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
        } finally { 
            db.dbClose(con, pstmt, rs); 
        }
        return list;
    }
    
    // 3. 실제 파일 경로(URL) 조회
    public String selectFileUrl(String userId, int downloadId) throws SQLException {
        String url = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            String sql = "SELECT i.file_url "
                       + "FROM DOWNLOAD d "
                       + "JOIN IMAGE i ON d.image_id = i.image_id "
                       + "LEFT JOIN IMAGE_PURCHASE p "
                       + "  ON d.user_id = p.user_id "
                       + "  AND d.image_id = p.image_id "
                       + "  AND ABS(d.start_date - CAST(p.purchase_date AS DATE)) < 0.0007 "
                       + "WHERE d.download_id = ? "
                       + "  AND d.user_id = ? "
                       + "  AND d.end_date >= SYSDATE "
                       + "  AND (p.is_canceled IS NULL OR p.is_canceled = 'N')";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, downloadId);
            pstmt.setString(2, userId);
            rs = pstmt.executeQuery();
            if(rs.next()) {
                url = rs.getString("file_url");
            }
        } catch(Exception e) { e.printStackTrace(); } 
        finally { db.dbClose(con, pstmt, rs); }
        return url;
    }

    // 4. 상품 상세페이지용 총 다운로드 수 조회
    public int selectDownloadCount(int imageId) throws SQLException {
        int count = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "SELECT COUNT(*) FROM DOWNLOAD d "
                       + "JOIN IMAGE_PURCHASE p "
                       + "  ON d.user_id = p.user_id "
                       + "  AND d.image_id = p.image_id "
                       + "  AND ABS(d.start_date - CAST(p.purchase_date AS DATE)) < 0.0007 "
                       + "WHERE d.image_id = ? AND p.is_canceled = 'N'";
            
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

    // 5. 유효한 다운로드 권한이 있는지 확인
    public int checkValidDownload(String userId, int imageId) throws SQLException {
        int downloadId = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "SELECT d.download_id FROM DOWNLOAD d "
                       + "LEFT JOIN IMAGE_PURCHASE p "
                       + "  ON d.user_id = p.user_id "
                       + "  AND d.image_id = p.image_id "
                       + "  AND ABS(d.start_date - CAST(p.purchase_date AS DATE)) < 0.0007 "
                       + "WHERE d.user_id = ? "
                       + "  AND d.image_id = ? "
                       + "  AND d.end_date >= SYSDATE "
                       + "  AND (p.is_canceled IS NULL OR p.is_canceled = 'N')";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            pstmt.setInt(2, imageId);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                downloadId = rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return downloadId;
    }

    // ============================================================
    // [2] 관리자/주문 관리 기능
    // ============================================================

    // 6. 검색된 다운로드(주문) 목록을 가져옴 (관리자용)
    public List<DownloadDTO> selectSearchOrder(String whereQuery) throws SQLException {
        List<DownloadDTO> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            String sql = "SELECT i.thumbnail_url thumbnail_url, d.purchase_date purchase_date, d.purchase_id purchase_id, "
                       + "       i.title title, u.name name, u.user_id user_id, i.price price "
                       + "FROM image_purchase d "
                       + "JOIN image i ON d.image_id = i.image_id "
                       + "JOIN users u ON d.user_id = u.user_id " 
                       + whereQuery; 
            
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                DownloadDTO dto = new DownloadDTO();
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                dto.setPurchaseDate(rs.getDate("purchase_date"));
                dto.setDownloadId(rs.getInt("purchase_id")); // purchase_id를 ID로 사용
                dto.setTitle(rs.getString("title"));
                dto.setUserName(rs.getString("name"));
                dto.setUserId(rs.getString("user_id"));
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
    
    // 7. 모든 주문 목록 가져오기 (관리자용)
    public List<DownloadDTO> selectAllOrder() throws SQLException {
        List<DownloadDTO> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            String sql = "SELECT i.thumbnail_url thumbnail_url, d.purchase_date purchase_date, d.purchase_id purchase_id, "
                       + "       i.title title, u.name name, u.user_id user_id, i.price price, d.is_canceled is_canceled "
                       + "FROM image_purchase d, image i, users u "
                       + "WHERE d.user_id = u.user_id AND d.image_id = i.image_id";
            
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                DownloadDTO dto = new DownloadDTO();
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                dto.setPurchaseDate(rs.getDate("purchase_date"));
                dto.setDownloadId(rs.getInt("purchase_id"));
                dto.setTitle(rs.getString("title"));
                dto.setUserName(rs.getString("name"));
                dto.setUserId(rs.getString("user_id"));
                dto.setPrice(rs.getInt("price"));
                dto.setIsCanceled(rs.getString("is_canceled"));
                
                list.add(dto);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }
    
    // 8. 특정 구매 ID(purchaseId)에 따른 상세 정보 조회
    public DownloadDTO selectOrder(int purchaseId) throws SQLException {
        DownloadDTO dto = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            String sql = "SELECT i.thumbnail_url thumbnail_url, d.purchase_date purchase_date, d.purchase_id purchase_id, "
                       + "       i.title title, u.name name, u.user_id user_id, i.price price, d.is_canceled is_canceled "
                       + "FROM image_purchase d, image i, users u "
                       + "WHERE d.user_id = u.user_id AND d.image_id = i.image_id "
                       + "  AND d.purchase_id = ?";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, purchaseId);
            
            rs = pstmt.executeQuery();
            
            if(rs.next()) {
                dto = new DownloadDTO();
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                dto.setPurchaseDate(rs.getDate("purchase_date"));
                dto.setDownloadId(rs.getInt("purchase_id"));
                dto.setTitle(rs.getString("title"));
                dto.setUserName(rs.getString("name"));
                dto.setUserId(rs.getString("user_id"));
                dto.setPrice(rs.getInt("price"));
                dto.setIsCanceled(rs.getString("is_canceled"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return dto;
    }
    
    // 9. [관리자용] 주문 취소 (구매 ID 기준)
    public int updateCancel(int purchaseId) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            String sql = "UPDATE image_purchase SET is_canceled = 'Y' WHERE purchase_id = ?";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, purchaseId);
            
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }
}