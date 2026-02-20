<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="util.EmailUtil" %>
<%
    String email = request.getParameter("email");
    
    // 1. 인증번호 생성
    String authCode = EmailUtil.createAuthCode();
    
    // 2. 세션에 저장 (나중에 비교하기 위함)
    session.setAttribute("authCode", authCode);
    
    // 3. 메일 발송 (콘솔 출력 포함)
    EmailUtil.sendAuthCode(email, authCode);
    
    out.print("success");
%>