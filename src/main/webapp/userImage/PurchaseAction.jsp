<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, getconnection.GetConnection, dao.DownloadDAO, dao.LoginDAO, dto.MemberDTO" %>
<%
    // 1. 세션에서 사용자 아이디 확인 [cite: 1]
    String userId = (String) session.getAttribute("loginId");
    String imageIdStr = request.getParameter("imageId"); 
    
    if (userId == null || imageIdStr == null) {
        out.print("fail");
        return;
    }

    int imageId = Integer.parseInt(imageIdStr);
    Connection con = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    GetConnection db = GetConnection.getInstance();

    try {
        con = db.getConn();
        con.setAutoCommit(false); //여러 작업을 하나로 묶는 트랜잭션 시작

        // 2. 이미지 가격 조회
        String sqlPrice = "SELECT price FROM IMAGE WHERE image_id = ?";
        pstmt = con.prepareStatement(sqlPrice);
        pstmt.setInt(1, imageId);
        rs = pstmt.executeQuery();
        
        int price = 0;
        if (rs.next()) price = rs.getInt("price");
        pstmt.close();

        // 3. 사용자 잔액 확인 및 차감
        LoginDAO lDao = LoginDAO.getInstance();
        MemberDTO member = lDao.getMemberById(userId);
        
        if (member == null || member.getCurrentCredit() < price) {
            out.print("insufficient_points");
            return;
        }

        String sqlUpdatePoint = "UPDATE USER_CREDIT SET CURRENT_CREDIT = CURRENT_CREDIT - ? WHERE user_id = ?";
        pstmt = con.prepareStatement(sqlUpdatePoint);
        pstmt.setInt(1, price);
        pstmt.setString(2, userId);
        pstmt.executeUpdate();
        pstmt.close();

        // 4. 구매 기록(IMAGE_PURCHASE) 저장
        String sqlPurchase = "INSERT INTO IMAGE_PURCHASE (purchase_id, user_id, image_id, purchase_date, is_canceled, PURCHASE_CREDIT) "
                           + "VALUES (SEQ_PURCHASE_ID.NEXTVAL, ?, ?, SYSDATE, 'N', ?)";
        
        pstmt = con.prepareStatement(sqlPurchase);
        pstmt.setString(1, userId);
        pstmt.setInt(2, imageId);
        pstmt.setInt(3, price); 
        pstmt.executeUpdate();
        pstmt.close();

        // 5. 다운로드 권한(DOWNLOAD) 생성
        DownloadDAO dDao = DownloadDAO.getInstance();
        dDao.insertDownload(con, userId, imageId); // 이미 만들어두신 메서드 활용!

        // 6. 생성된 download_id 가져오기 (화면에서 바로 다운로드 버튼에 연결하기 위함)
        String sqlGetId = "SELECT MAX(download_id) FROM DOWNLOAD WHERE user_id = ? AND image_id = ?";
        pstmt = con.prepareStatement(sqlGetId);
        pstmt.setString(1, userId);
        pstmt.setInt(2, imageId);
        rs = pstmt.executeQuery();
        
        int downloadId = 0;
        if (rs.next()) downloadId = rs.getInt(1);

        con.commit(); // 모든 작업이 성공하면 DB에 최종 반영
        out.print("success|" + downloadId);

    } catch (Exception e) {
        if (con != null) con.rollback(); // 하나라도 실패하면 전부 취소
        e.printStackTrace();
        out.print("error");
    } finally {
        db.dbClose(con, pstmt, rs);
    }
%>