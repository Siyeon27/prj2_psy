<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String inputCode = request.getParameter("code");
    String realCode = (String) session.getAttribute("authCode");
    
    if (inputCode != null && inputCode.equals(realCode)) {
        // 인증 성공 시 세션에서 코드 삭제 (재사용 방지)
        session.removeAttribute("authCode");
        out.print("true");
    } else {
        out.print("false");
    }
%>