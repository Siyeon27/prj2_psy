package dao;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dto.PaymentDTO;
import getconnection.GetConnection;

public class PaymentDAO {
    private static PaymentDAO instance;

    private PaymentDAO() {}

    public static PaymentDAO getInstance() {
        if (instance == null) instance = new PaymentDAO();
        return instance;
    }

    // ============================================================
    // [1] 사용자 결제 프로세스 (결제 대기 -> 승인)
    // ============================================================

    public int insertPendingOrder(PaymentDTO dto) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        GetConnection db = GetConnection.getInstance();
        int result = 0;

        try {
            con = db.getConn();
            String sql = "INSERT INTO CREDIT_ORDER (order_id, user_id, product_id, order_name, total_amount, payment_status, requested_at) "
                       + "VALUES (?, ?, ?, ?, ?, 'READY', SYSTIMESTAMP)";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, dto.getOrderId());
            pstmt.setString(2, dto.getUserId());
            pstmt.setInt(3, dto.getProductId());
            pstmt.setString(4, dto.getOrderName());
            pstmt.setInt(5, dto.getTotalAmount());
            
            result = pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, null);
        }
        return result;
    }

    public int getOriginalAmount(String orderId) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        int amount = 0;

        try {
            con = db.getConn();
            String sql = "SELECT total_amount FROM CREDIT_ORDER WHERE order_id = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, orderId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                amount = rs.getInt("total_amount");
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return amount;
    }

    public boolean isDuplicateOrder(String orderId) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        boolean isDuplicate = false;

        try {
            con = db.getConn();
            String sql = "SELECT COUNT(*) FROM CREDIT_ORDER WHERE order_id = ? AND payment_status = 'DONE'";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, orderId);
            rs = pstmt.executeQuery();
            if (rs.next() && rs.getInt(1) > 0) {
                isDuplicate = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return isDuplicate;
    }

    // 결제 승인 및 크레딧 충전 (트랜잭션) - CreditDAO 사용
    public int updatePaymentAndChargeCredit(PaymentDTO dto, int chargeCredit) throws SQLException {
        int result = 0;
        Connection con = null;
        PreparedStatement pstmtUpdate = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            con.setAutoCommit(false); // 트랜잭션 시작

            String sqlUpdate = "UPDATE CREDIT_ORDER SET payment_key = ?, payment_method = ?, payment_status = 'DONE', approved_at = SYSTIMESTAMP WHERE order_id = ?";
            pstmtUpdate = con.prepareStatement(sqlUpdate);
            pstmtUpdate.setString(1, dto.getPaymentKey());
            pstmtUpdate.setString(2, dto.getMethod());
            pstmtUpdate.setString(3, dto.getOrderId());
            
            int updateResult = pstmtUpdate.executeUpdate();

            // [핵심] MemberDAO가 아닌 CreditDAO 사용 (충전)
            CreditDAO creditDAO = CreditDAO.getInstance();
            int creditResult = creditDAO.updateCredit(con, dto.getUserId(), chargeCredit);

            if (updateResult > 0 && creditResult > 0) {
                con.commit();
                result = 1;
            } else {
                con.rollback();
            }
        } catch (Exception e) {
            if (con != null) try { con.rollback(); } catch (SQLException ex) {}
            e.printStackTrace();
        } finally {
            db.dbClose(null, pstmtUpdate, null);
            db.dbClose(con, null, null);
        }
        return result;
    }

    // ============================================================
    // [2] 사용자 마이페이지 (내역 조회)
    // ============================================================

    public int selectTotalCount(String userId) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        int count = 0;

        try {
            con = db.getConn();
            String sql = "SELECT COUNT(*) FROM CREDIT_ORDER WHERE user_id = ? AND payment_status IN ('DONE', 'CANCELED')";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();
            if (rs.next()) count = rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return count;
    }

    public List<PaymentDTO> selectHistoryList(String userId, int startRow, int endRow, String sort) throws SQLException {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        List<PaymentDTO> list = new ArrayList<>();

        try {
            con = db.getConn();
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT * FROM ( SELECT rownum rnum, A.* FROM ( ");
            sql.append("    SELECT o.order_id, o.payment_key, o.order_name, o.total_amount, o.payment_method, ");
            sql.append("           o.approved_at, o.payment_status, o.canceled_at, ");
            sql.append("           nvl(p.amount, o.total_amount) as credit_amount ");
            sql.append("    FROM CREDIT_ORDER o LEFT JOIN CREDIT_PRODUCT p ON o.product_id = p.product_id ");
            sql.append("    WHERE o.user_id = ? AND o.payment_status IN ('DONE', 'CANCELED') ");
            
            if ("oldest".equals(sort)) sql.append(" ORDER BY o.requested_at ASC ");
            else sql.append(" ORDER BY o.requested_at DESC ");
            
            sql.append(") A WHERE rownum <= ? ) WHERE rnum >= ? ");

            pstmt = con.prepareStatement(sql.toString());
            pstmt.setString(1, userId);
            pstmt.setInt(2, endRow);
            pstmt.setInt(3, startRow);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                PaymentDTO dto = new PaymentDTO();
                dto.setOrderId(rs.getString("order_id"));
                dto.setPaymentKey(rs.getString("payment_key"));
                dto.setOrderName(rs.getString("order_name"));
                dto.setTotalAmount(rs.getInt("total_amount"));
                dto.setMethod(rs.getString("payment_method"));
                dto.setApprovedAt(rs.getTimestamp("approved_at"));
                dto.setStatus(rs.getString("payment_status"));
                dto.setChargedCredit(rs.getInt("credit_amount"));
                dto.setCanceledAt(rs.getTimestamp("canceled_at"));
                list.add(dto);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }

    // ============================================================
    // [3] 관리자 기능 (JSP 지원용, 사용자 환불 포함)
    // ============================================================

    // [환불/취소] 트랜잭션 처리 - CreditDAO 사용
    public int cancelPaymentAndDeductCredit(String userId, String orderId, int refundAmount) throws SQLException {
        Connection con = null;
        PreparedStatement pstmtCheck = null;
        PreparedStatement pstmtGetCredit = null;
        PreparedStatement pstmtUpdateOrder = null;
        ResultSet rs = null;
        ResultSet rsCredit = null;
        GetConnection db = GetConnection.getInstance();
        int result = 0;

        try {
            con = db.getConn();
            con.setAutoCommit(false); // 트랜잭션 시작

            // 1. 보유 크레딧 확인
            String sqlCheck = "SELECT current_credit FROM USER_CREDIT WHERE user_id = ? FOR UPDATE"; 
            pstmtCheck = con.prepareStatement(sqlCheck);
            pstmtCheck.setString(1, userId);
            rs = pstmtCheck.executeQuery();

            int currentCredit = 0;
            if (rs.next()) currentCredit = rs.getInt("current_credit");

            // 2. 환불할 크레딧 양 조회
            String sqlGetCredit = "SELECT nvl(p.amount, o.total_amount) as original_credit FROM CREDIT_ORDER o LEFT JOIN CREDIT_PRODUCT p ON o.product_id = p.product_id WHERE o.order_id = ?";
            pstmtGetCredit = con.prepareStatement(sqlGetCredit);
            pstmtGetCredit.setString(1, orderId);
            rsCredit = pstmtGetCredit.executeQuery();
            
            int creditToDeduct = 0;
            if (rsCredit.next()) creditToDeduct = rsCredit.getInt("original_credit");
            else creditToDeduct = refundAmount; 

            // 잔액 검사
            if (currentCredit < creditToDeduct) {
                con.rollback();
                return -1; // 잔액 부족
            }

            // 3. 상태 변경 (CANCELED)
            String sqlOrder = "UPDATE CREDIT_ORDER SET payment_status = 'CANCELED', canceled_at = SYSTIMESTAMP, cancel_reason = '사용자 요청' WHERE order_id = ? AND user_id = ? AND payment_status = 'DONE'";
            pstmtUpdateOrder = con.prepareStatement(sqlOrder);
            pstmtUpdateOrder.setString(1, orderId);
            pstmtUpdateOrder.setString(2, userId);
            
            int updateCount = pstmtUpdateOrder.executeUpdate();
            if (updateCount == 0) {
                con.rollback();
                return -2; // 유효하지 않은 주문
            }

            // 4. [핵심] MemberDAO 대신 CreditDAO를 사용하여 크레딧 차감 (음수 값 전달)
            CreditDAO creditDAO = CreditDAO.getInstance();
            int deductCount = creditDAO.updateCredit(con, userId, -creditToDeduct);

            if (updateCount > 0 && deductCount > 0) {
                con.commit();
                result = 1;
            } else {
                con.rollback();
            }
        } catch (Exception e) {
            if (con != null) try { con.rollback(); } catch (SQLException ex) {}
            e.printStackTrace();
        } finally {
            db.dbClose(null, pstmtGetCredit, rsCredit);
            db.dbClose(null, pstmtCheck, rs);
            db.dbClose(null, pstmtUpdateOrder, null);
            db.dbClose(con, null, null);
        }
        return result;
    }

 // [관리자] 검색된 주문 목록
    public List<PaymentDTO> selectSearchOrder(String whereQuery) throws SQLException {
        List<PaymentDTO> result = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            // 쿼리 수정: 맨 뒤에 ORDER BY c.order_id DESC 추가
            String sql = "SELECT c.approved_at, c.order_id, c.user_id, u.current_credit, p.name as product_name, c.total_amount, "
                       + "c.payment_method, p.amount as product_amount, c.payment_status, c.canceled_at "
                       + "FROM credit_order c "
                       + "JOIN user_credit u ON c.user_id = u.user_id "
                       + "JOIN credit_product p ON c.product_id = p.product_id "
                       + whereQuery 
                       + " ORDER BY c.approved_at DESC NULLS LAST, c.order_id DESC";
            
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                PaymentDTO pDTO = new PaymentDTO();
                pDTO.setApprovedAt(rs.getTimestamp("approved_at"));
                pDTO.setOrderId(rs.getString("order_id"));
                pDTO.setUserId(rs.getString("user_id"));
                
                // DB의 current_credit을 DTO의 user_credit에 저장
                pDTO.setUser_credit(rs.getInt("current_credit")); 
                
                pDTO.setOrderName(rs.getString("product_name"));
                pDTO.setTotalAmount(rs.getInt("total_amount"));
                pDTO.setMethod(rs.getString("payment_method"));
                pDTO.setChargedCredit(rs.getInt("product_amount"));
                pDTO.setStatus(rs.getString("payment_status"));
                pDTO.setCanceledAt(rs.getTimestamp("canceled_at"));
                
                result.add(pDTO);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return result;
    }
    
    // [관리자] 전체 주문 목록 (credit.jsp용)
    public List<PaymentDTO> selectPaymentList() throws SQLException {
        return selectSearchOrder(""); // 전체 조회
    }
    
    // [관리자] 상세 주문 정보 (credit_detail.jsp용)
    public PaymentDTO creditOrderDetail(String orderId) throws SQLException {
        PaymentDTO result = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            String sql = "SELECT c.approved_at, c.order_id, c.user_id, u.current_credit, p.name as product_name, c.total_amount, "
                       + "c.payment_method, p.amount as product_amount, c.payment_status, c.canceled_at "
                       + "FROM credit_order c "
                       + "JOIN user_credit u ON c.user_id = u.user_id "
                       + "JOIN credit_product p ON c.product_id = p.product_id "
                       + "WHERE c.order_id = ?";
            
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, orderId);
            rs = pstmt.executeQuery();
            
            if(rs.next()) {
                result = new PaymentDTO();
                result.setApprovedAt(rs.getTimestamp("approved_at"));
                result.setOrderId(rs.getString("order_id"));
                result.setUserId(rs.getString("user_id"));
                result.setOrderName(rs.getString("product_name"));
                result.setTotalAmount(rs.getInt("total_amount"));
                result.setMethod(rs.getString("payment_method"));
                result.setChargedCredit(rs.getInt("product_amount"));
                result.setStatus(rs.getString("payment_status"));
                result.setCanceledAt(rs.getTimestamp("canceled_at"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return result;
    }
    
    // [공통] 결제 키 조회
    public String selectPaymentKey(String orderId) throws SQLException {
        String result = "";
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            String sql = "SELECT payment_key FROM credit_order WHERE order_id = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, orderId);
            rs = pstmt.executeQuery();
            if(rs.next()) result = rs.getString("payment_key");
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return result;
    }
}