<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.LoginService" %>
<%@ page import="dto.MemberDTO" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.io.IOException" %>
<%@ page import="java.net.URLEncoder" %>

<%
    /* ==================================================================
       [로직 처리 영역]
       ================================================================== */
    request.setCharacterEncoding("UTF-8");

    String msg = null;    // 알림창 메시지
    String icon = null;   // 알림창 아이콘 (success, error, warning)
    String enteredId = ""; // 로그인 실패 시 아이디 입력칸 유지용
    
    // [추가] 이전 페이지에서 넘어온 돌아갈 주소 받기
    String returnUrl = request.getParameter("returnUrl");

    // 1. 이미 로그인 된 사용자라면
    if(session.getAttribute("loginId") != null) {
        // 돌아갈 주소가 있다면 거기로, 없다면 메인으로
        if(returnUrl != null && !returnUrl.trim().equals("")) {
             response.sendRedirect(returnUrl);
        } else {
             response.sendRedirect("../userImage/ImageMain.jsp"); 
        }
        return;
    }

    // 2. 로그인 버튼 클릭 시 (POST 요청 처리)
    if("POST".equalsIgnoreCase(request.getMethod())) {
        
        String userId = request.getParameter("userId");
        String userPw = request.getParameter("userPw");
        
        // 입력값 유지 및 XSS 방지 처리
        if(userId != null) {
            enteredId = userId.replaceAll("\"", "&quot;").replaceAll("<", "&lt;").replaceAll(">", "&gt;");
        }
        
        if(userId != null && userPw != null) {
            LoginService service = new LoginService();
            
            try {
                MemberDTO member = service.loginUser(userId, userPw);
                
                if(member != null) {
                    // --- [로그인 성공] ---
                    
                    // [보안] 세션 고정 공격 방지 (기존 세션 파기 후 재생성)
                    session.invalidate();
                    session = request.getSession(true);
                    
                    session.setAttribute("loginId", member.getUserId());
                    session.setMaxInactiveInterval(1800); // 30분
                    
                    // [핵심] 돌아갈 주소(returnUrl)가 있으면 거기로 리다이렉트
                    if(returnUrl != null && !returnUrl.trim().equals("") && !returnUrl.equals("null")) {
                        response.sendRedirect(returnUrl);
                    } else {
                        // 없으면 메인으로 이동
                        response.sendRedirect("../userImage/ImageMain.jsp"); 
                    }
                    return; 
                } else {
                    // --- [실패: 아이디/비번 불일치] ---
                    msg = "아이디 또는 비밀번호가 일치하지 않습니다.";
                    icon = "error";
                }
            } catch (Exception e) {
                e.printStackTrace();
                // --- [에러: DB 등 시스템 오류] ---
                msg = "시스템 오류가 발생했습니다.\\n잠시 후 다시 시도해주세요.";
                icon = "warning";
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 로그인</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

<style>
/* --- 스타일 유지 --- */
body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; background-color: #fff; }
.container { width: 100%; max-width: 1200px; margin: 0 auto; padding: 0 20px; }
.login-content { padding-top: 140px; padding-bottom: 100px; }
.auth-box {
    width: 100%; max-width: 580px; margin: 0 auto;
    border: 1px solid #e5e5e5; padding: 70px 60px;
    background: #fff; text-align: center;
    border-radius: 8px; box-shadow: 0 10px 30px rgba(0,0,0,0.08);
}
.page-title { font-size: 36px; font-weight: 600; margin-bottom: 50px; color: #111; letter-spacing: -1px; }
.input-group { margin-bottom: 15px; }
.form-input {
    width: 100%; height: 60px; padding: 0 20px;
    border: 1px solid #ddd; box-sizing: border-box;
    font-size: 16px; outline: none; transition: all 0.2s;
    border-radius: 4px; background-color: #fafafa;
}
.form-input:focus { border-color: #000; background-color: #fff; }
.form-input::placeholder { color: #bbb; }
.find-links {
    display: flex; justify-content: flex-end; align-items: center;
    margin-top: 15px; margin-bottom: 40px; font-size: 14px; color: #666;
}
.find-links a { text-decoration: none; color: #666; transition: color 0.2s; }
.find-links a:hover { color: #000; text-decoration: underline; }
.separator { margin: 0 12px; color: #ddd; }
.btn {
    width: 100%; height: 65px; font-size: 18px; font-weight: 600;
    cursor: pointer; box-sizing: border-box; display: block;
    margin-bottom: 12px; transition: all 0.2s; border-radius: 4px;
}
.btn-login { background: #000; color: #fff; border: 1px solid #000; }
.btn-login:hover { background: #333; border-color: #333; }
.btn-signup { background: #fff; color: #000; border: 1px solid #ddd; }
.btn-signup:hover { background: #f5f5f5; border-color: #bbb; }
</style>
</head>
<body>

    <jsp:include page="/common/header.jsp" />

    <div class="container login-content">
        <div class="auth-box">
            <h1 class="page-title">로그인</h1>

            <form action="login.jsp" method="post">
                <% if(returnUrl != null && !returnUrl.trim().equals("")) { %>
                    <input type="hidden" name="returnUrl" value="<%= returnUrl %>">
                <% } %>

                <div class="input-group">
                    <input type="text" name="userId" class="form-input" placeholder="아이디" required autofocus value="<%= enteredId %>">
                </div>
                <div class="input-group">
                    <input type="password" name="userPw" class="form-input" placeholder="비밀번호" required>
                </div>

                <div class="find-links">
                    <a href="../find/find_id.jsp">아이디 찾기</a>
                    <span class="separator">|</span>
                    <a href="../find/find_pw.jsp">비밀번호 찾기</a>
                </div>

                <button type="submit" class="btn btn-login">로그인</button>
                
                <button type="button" class="btn btn-signup" onclick="location.href='../register/step1_agreement.jsp'">회원가입</button>
            </form>
        </div>
    </div>

    <% if(msg != null) { %>
    <script>
        Swal.fire({
            icon: '<%= icon %>',
            title: '로그인 실패',
            text: '<%= msg %>',
            confirmButtonColor: '#000',
            confirmButtonText: '확인'
        });
    </script>
    <% } %>

</body>
</html>