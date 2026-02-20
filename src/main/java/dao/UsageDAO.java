package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import dto.UsageDTO;
import getconnection.GetConnection;

public class UsageDAO {
    private static UsageDAO instance = new UsageDAO();
    private UsageDAO() {}
    public static UsageDAO getInstance() { return instance; }

    // 1. 구매 이력 기록 (트랜잭션용) - 기존과 동일
    public int insertUsage(Connection con, String userId, int imageId, int price) throws SQLException {
        PreparedStatement pstmt = null;
        int result = 0;
        String sql = "INSERT INTO IMAGE_PURCHASE (purchase_id, user_id, image_id, purchase_credit, purchase_date, is_canceled) "
                   + "VALUES (SEQ_PURCHASE_ID.NEXTVAL, ?, ?, ?, SYSTIMESTAMP, 'N')";
        try {
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            pstmt.setInt(2, imageId);
            pstmt.setInt(3, price);
            result = pstmt.executeUpdate();
        } finally {
            if (pstmt != null) pstmt.close();
        }
        return result;
    }
    
    // 2. 사용 내역 조회 (수정됨: sort 파라미터 추가)
    public List<UsageDTO> selectUsageList(String userId, String sort) throws SQLException {
        List<UsageDTO> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            StringBuilder sql = new StringBuilder();
            
            sql.append(" SELECT p.purchase_id, p.purchase_credit, p.purchase_date, p.is_canceled, ");
            sql.append("        i.image_id, i.title, i.thumbnail_url "); 
            sql.append(" FROM   IMAGE_PURCHASE p ");
            sql.append(" JOIN   IMAGE i ON p.image_id = i.image_id ");
            sql.append(" WHERE  p.user_id = ? ");
            
            if ("oldest".equals(sort)) {
                sql.append(" ORDER BY p.purchase_date ASC ");
            } else {
                sql.append(" ORDER BY p.purchase_date DESC ");
            }
            
            pstmt = con.prepareStatement(sql.toString());
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                UsageDTO dto = new UsageDTO();
                dto.setPurchaseId(rs.getInt("purchase_id"));
                dto.setPurchaseCredit(rs.getInt("purchase_credit"));
                dto.setPurchaseDate(rs.getTimestamp("purchase_date"));
                dto.setIsCanceled(rs.getString("is_canceled"));
                
                dto.setImageId(rs.getInt("image_id"));
                
                dto.setTitle(rs.getString("title"));
                dto.setThumbnailUrl(rs.getString("thumbnail_url"));
                list.add(dto);
            }
        } catch(Exception e) { 
            e.printStackTrace(); 
        } finally { 
            db.dbClose(con, pstmt, rs); 
        }
        return list;
    }
}