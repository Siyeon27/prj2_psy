<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.WishService" %>
<%@ page import="org.json.simple.JSONObject" %>
<%
    // 1. 세션 체크
    String userId = (String) session.getAttribute("loginId");
    JSONObject json = new JSONObject();

    if (userId == null) {
        json.put("success", false);
        json.put("message", "로그인이 필요한 서비스입니다.");
        out.print(json.toJSONString());
        return;
    }

    // 2. 파라미터 받기
    String imageIdStr = request.getParameter("imageId");
    int imageId = 0;
    
    try {
        if(imageIdStr != null && !imageIdStr.isEmpty()) {
            imageId = Integer.parseInt(imageIdStr);
        } else {
            throw new Exception("이미지 ID가 없습니다.");
        }

        WishService service = new WishService();
        
        // 3. [로직 수행] 
        // (1) 토글 수행 (추가/삭제)
        boolean isAdded = service.toggleWish(userId, imageId);
        
        // (2) 변경된 총 개수 조회 (방금 추가/삭제된 결과가 반영된 숫자)
        int newCount = service.getWishCount(imageId);

        // 4. [응답 생성] 두 가지 정보를 모두 담음
        json.put("success", true);
        json.put("status", isAdded ? "added" : "removed"); // wishlist.jsp가 쓸 정보
        json.put("count", newCount);                       // image_detail.jsp가 쓸 정보

    } catch (Exception e) {
        e.printStackTrace();
        json.put("success", false);
        json.put("message", "처리 중 오류가 발생했습니다.");
    }

    out.print(json.toJSONString());
%>