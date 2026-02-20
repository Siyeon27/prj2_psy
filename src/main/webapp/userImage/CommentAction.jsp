<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="dto.CommentDTO" %>
<%@ page import="service.CommentService" %>
<%@ page import="java.io.PrintWriter" %>

<%
    request.setCharacterEncoding("UTF-8");

    // 1. 요청 정보 받기
    String action = request.getParameter("action");// insert(등록), update(수정), delete(삭제)
    String imageIdStr = request.getParameter("imageId");
    String commentIdStr = request.getParameter("commentId");
    String content = request.getParameter("content");
    
    // 로그인 확인
    String userId = (String) session.getAttribute("loginId");
    if (userId == null) {
        response.setContentType("text/html; charset=UTF-8");
        PrintWriter script = response.getWriter();
        script.println("<script>");
        script.println("alert('로그인이 필요한 서비스입니다.');");
        script.println("history.back();");
        script.println("</script>");
        script.close();
        return;
    }

    // 서비스 준비
    CommentService service = new CommentService();
    boolean isSuccess = false;
    
    // 2. (등록 / 수정 / 삭제)
    if ("insert".equals(action)) {
        // 등록
        CommentDTO dto = new CommentDTO();
        dto.setImageId(Integer.parseInt(imageIdStr));
        dto.setUserId(userId);
        dto.setContent(content);
        
        isSuccess = service.addComment(dto);
        
    } else if ("update".equals(action)) {
        // 수정
        int commentId = Integer.parseInt(commentIdStr);
        isSuccess = service.modifyComment(commentId, content);
        
    } else if ("delete".equals(action)) {
        // 삭제
        int commentId = Integer.parseInt(commentIdStr);
        // 본인 확인 로직이 필요하다면 여기서 추가
        isSuccess = service.removeComment(commentId);
    }

    // 3. 처리 후 원래 보던 이미지 상세 페이지로 돌아가기
    if (isSuccess) {
        response.sendRedirect("ImageDetail.jsp?id=" + imageIdStr);
    } else {
        response.setContentType("text/html; charset=UTF-8");
        PrintWriter script = response.getWriter();
        script.println("<script>");
        script.println("alert('댓글 처리에 실패했습니다.');");
        script.println("history.back();");
        script.println("</script>");
        script.close();
    }
%>