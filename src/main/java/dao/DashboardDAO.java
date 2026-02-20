package dao;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import getconnection.GetConnection;

public class DashboardDAO {
    private static DashboardDAO dDAO;

    private DashboardDAO() {
    }

    public static DashboardDAO getInstance() {
        if (dDAO == null) {
            dDAO = new DashboardDAO();
        }
        return dDAO;
    }

    /**
     * 특정 날짜의 크레딧 총 충전량 조회
     */
    public int selectDailyChargeSales(LocalDate approved_AT) throws SQLException {
        int totalSales = 0;
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = gc.getConn();
            String sql = "SELECT NVL(SUM(TOTAL_amount), 0) FROM credit_order " +
                         "WHERE TRUNC(approved_at) = TO_DATE(?, 'YYYY-MM-DD')";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, approved_AT.toString());
            
            rs = pstmt.executeQuery();
            if (rs.next()) {
                totalSales = rs.getInt(1);
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, rs);
        }
        return totalSales;
    }

    /**
     * 월간 충전 통계 조회
     */
    public List<Map<String, Object>> selectChargeMonthly() throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = gc.getConn();
            StringBuilder sql = new StringBuilder();
            sql.append(" SELECT TO_CHAR(approved_at, 'YYYY-MM') as month, ")
               .append("        NVL(SUM(TOTAL_amount), 0) as total ") 
               .append(" FROM credit_order ")
               .append(" WHERE approved_at IS NOT NULL ")
               .append(" GROUP BY TO_CHAR(approved_at, 'YYYY-MM') ")
               .append(" ORDER BY month DESC ");

            pstmt = con.prepareStatement(sql.toString());
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("month", rs.getString("month"));
                map.put("total", rs.getInt("total"));
                list.add(map);
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, rs);
        }
        return list;
    }

    /**
     * 대시보드 요약
     */
    public Map<String, Object> selectSummary() throws SQLException {
        Map<String, Object> map = new HashMap<>();
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = gc.getConn();
            StringBuilder sql = new StringBuilder();
            sql.append(" SELECT ")
               .append("  (SELECT COUNT(*) FROM users) as total_users, ")
               .append("  (SELECT NVL(SUM(TOTAL_amount), 0) FROM credit_order ")
               .append("   WHERE TO_CHAR(approved_at, 'YYYYMMDD') = TO_CHAR(SYSDATE, 'YYYYMMDD')) as today_sales, ")
               .append("  (SELECT COUNT(*) FROM image WHERE on_sale = 'Y') as active_products ")
               .append(" FROM DUAL ");

            pstmt = con.prepareStatement(sql.toString());
            rs = pstmt.executeQuery();

            if (rs.next()) {
                map.put("totalUsers", rs.getInt("total_users"));
                map.put("todaySales", rs.getInt("today_sales"));
                map.put("activeProducts", rs.getInt("active_products"));
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, rs);
        }
        return map;
    }
    
    /**
     * 이미지 카테고리별 다운로드 통계
     */
    public List<Map<String, Object>> selectImageDownloadStats() throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = gc.getConn();
            StringBuilder sql = new StringBuilder();
            sql.append(" SELECT ")
               .append("   i.category_id, ")
               .append("   COUNT(l.log_id) as dl_count ")
               .append(" FROM DOWNLOAD_LOG l ")
               .append(" JOIN image i ON l.download_id = i.image_id ")
               .append(" GROUP BY i.category_id ")
               .append(" ORDER BY dl_count DESC ");

            pstmt = con.prepareStatement(sql.toString());
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                int catId = rs.getInt("category_id");
                
                String catName = switch(catId) {
                    case 1 -> "사진";
                    case 2 -> "템플릿";
                    case 3 -> "일러스트";
                    case 4 -> "3D";
                    case 5 -> "아이콘";
                    default -> "기타";
                };
                
                map.put("category", catName);
                map.put("count", rs.getInt("dl_count"));
                list.add(map);
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, rs);
        }
        return list;
    }

    /**
     * 최근 7일간의 일별 이미지 다운로드 추이
     */
    public List<Map<String, Object>> selectDailyDownloadTrend() throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = gc.getConn();
            StringBuilder sql = new StringBuilder();
            sql.append(" SELECT TO_CHAR(download_date, 'YYYY-MM-DD') as dl_date, COUNT(*) as cnt ")
               .append(" FROM DOWNLOAD_LOG ")
               .append(" WHERE download_date >= SYSDATE - 7 ")
               .append(" GROUP BY TO_CHAR(download_date, 'YYYY-MM-DD') ")
               .append(" ORDER BY dl_date ASC ");

            pstmt = con.prepareStatement(sql.toString());
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("date", rs.getString("dl_date"));
                map.put("count", rs.getInt("cnt"));
                list.add(map);
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, rs);
        }
        return list;
    }
    
    /**
     * 월간 신규 가입자 통계 조회
     */
    public List<Map<String, Object>> selectUserMonthly() throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        GetConnection gc = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = gc.getConn();
            StringBuilder sql = new StringBuilder();
            sql.append(" SELECT TO_CHAR(JOIN_DATE, 'YYYY-MM') as month, COUNT(*) as cnt ")
               .append(" FROM users ")
               .append(" WHERE JOIN_DATE IS NOT NULL ")
               .append(" GROUP BY TO_CHAR(JOIN_DATE, 'YYYY-MM') ")
               .append(" ORDER BY month DESC ");

            pstmt = con.prepareStatement(sql.toString());
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("month", rs.getString("month"));
                map.put("count", rs.getInt("cnt"));
                list.add(map);
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            gc.dbClose(con, pstmt, rs);
        }
        return list;
    }
}