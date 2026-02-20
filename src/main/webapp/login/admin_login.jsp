<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.LoginService" %>
<%@ page import="dto.MemberDTO" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.io.IOException" %>

<%
    /* ==================================================================
       [관리자 로그인 로직 처리 영역]
       ================================================================== */
    request.setCharacterEncoding("UTF-8");

    // 1. 이미 관리자로 로그인 된 상태라면
    if(session.getAttribute("adminId") != null) {
        response.sendRedirect("../admin_dashboard/dashboard.jsp"); 
        return;
    }

    // 2. 로그인 버튼 클릭 시
    if("POST".equalsIgnoreCase(request.getMethod())) {
        
        String userId = request.getParameter("userId");
        String userPw = request.getParameter("userPw");
        
        if(userId != null && userPw != null) {
            
            LoginService service = new LoginService();
            
            try {
                // 관리자 로그인 메서드 호출
                MemberDTO admin = service.loginAdmin(userId, userPw);
                
                if(admin != null) {
                    // --- 로그인 성공 ---
                    session.setAttribute("adminId", admin.getUserId());
                    session.setAttribute("isAdmin", true);
                    session.setMaxInactiveInterval(1800); // 30분
                    
                    response.sendRedirect("../admin_dashboard/dashboard.jsp"); 
                    return;
                } else {
                    // --- 로그인 실패 ---
%>
                    <script>
                        alert("관리자 정보가 일치하지 않거나 권한이 없습니다.");
                        history.back();
                    </script>
<%
                    return;
                }
            } catch (Exception e) {
                e.printStackTrace();
%>
                <script>
                    alert("시스템 오류가 발생했습니다.\n잠시 후 다시 시도해주세요.");
                    history.back();
                </script>
<%
                return;
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 관리자 로그인</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<style>
/* --- 스타일 정의 --- */
body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; background-color: #fff; }
.container { width: 100%; max-width: 1200px; margin: 0 auto; padding: 0 20px; }
.login-content { padding-top: 140px; padding-bottom: 100px; }

/* 박스 스타일 */
.auth-box {
    width: 100%; max-width: 580px; margin: 0 auto;
    border: 1px solid #e5e5e5; padding: 70px 60px;
    background: #fff; text-align: center;
    border-radius: 8px; box-shadow: 0 10px 30px rgba(0,0,0,0.08);
}

/* 타이틀 */
.page-title { 
    font-size: 36px; 
    font-weight: 700; 
    margin-bottom: 50px; 
    color: #111; 
    letter-spacing: -1px; 
}

/* 입력 필드 그룹 */
.input-group { margin-bottom: 15px; }

/* 입력 필드 */
.form-input {
    width: 100%; height: 60px; padding: 0 20px;
    border: 1px solid #ddd; box-sizing: border-box;
    font-size: 16px; outline: none; transition: all 0.2s;
    border-radius: 4px; background-color: #fafafa;
}
.form-input:focus { border-color: #000; background-color: #fff; }
.form-input::placeholder { color: #bbb; }

/* 버튼 공통 */
.btn {
    width: 100%; height: 65px; font-size: 18px; font-weight: 600;
    cursor: pointer; box-sizing: border-box; display: block;
    transition: all 0.2s; border-radius: 4px;
    
    /* 찾기 링크가 사라져서 생긴 여백을 메우기 위해 위쪽 여백 추가 */
    margin-top: 40px; 
    margin-bottom: 12px; 
}

/* 로그인 버튼 */
.btn-login { background: #000; color: #fff; border: 1px solid #000; }
.btn-login:hover { background: #333; border-color: #333; }

</style>
</head>
<body>

    <jsp:include page="/common/header.jsp" />

    <div class="container login-content">
        <div class="auth-box">
            <h1 class="page-title">관리자로그인</h1>

            <form action="" method="post">
                <div class="input-group">
                    <input type="text" name="userId" class="form-input" placeholder="아이디" required autofocus>
                </div>
                <div class="input-group">
                    <input type="password" name="userPw" class="form-input" placeholder="비밀번호" required>
                </div>

                <button type="submit" class="btn btn-login">로그인</button>
            </form>
        </div>
    </div>

</body>
</html>