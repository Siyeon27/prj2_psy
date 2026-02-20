<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.WishService" %>
<%
    // 1. 데이터 받기
    String userId = (String) session.getAttribute("loginId");
    String imageIdStr = request.getParameter("imageId");

    // 로그인 안 했으면 에러 메시지 리턴
    if (userId == null) {
        response.getWriter().write("fail"); 
        return;
    }//end if

    int imageId = Integer.parseInt(imageIdStr);

    // 2. 서비스 호출 (토글 기능)
    WishService service = new WishService();
    boolean isAdded = service.toggleWish(userId, imageId); // true:추가됨, false:취소됨
    
    // 3. 최신 좋아요 개수 다시 가져오기
    int newCount = service.getWishCount(imageId);

    // 4. 결과 응답 (형식: "상태|개수")
    // 예: "add|5" 또는 "remove|4"
    String resultStatus = isAdded ? "add" : "remove";
    response.getWriter().write(resultStatus + "|" + newCount);
%>