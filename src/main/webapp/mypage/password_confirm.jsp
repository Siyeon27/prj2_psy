<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.MemberService" %>
<%
    // 1. 세션 체크
    String loginId = (String) session.getAttribute("loginId");
    if (loginId == null) {
        response.sendRedirect("../login/login.jsp");
        return;
    }

    // 에러 메시지를 담을 변수
    String errorMsg = null;

    // 2. POST 요청 처리
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        request.setCharacterEncoding("UTF-8");
        String checkPw = request.getParameter("checkPw");
        
        MemberService service = MemberService.getInstance();
        boolean isCorrect = service.checkPassword(loginId, checkPw);
        
        if (isCorrect) {
            // 인증 성공: 시간 저장 후 이동
            session.setAttribute("myInfoAuthTime", System.currentTimeMillis());
            response.sendRedirect("my_info.jsp");
            return;
        } else {
            // 인증 실패: 바로 튕겨내지 않고 에러 메시지 세팅
            errorMsg = "비밀번호가 일치하지 않습니다.";
        }
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 비밀번호 확인</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<style>
    body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; color: #333; }
    * { box-sizing: border-box; }
    a { text-decoration: none; color: inherit; }
    .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
    .content-body { flex-grow: 1; background-color: #F7F7F7; padding: 60px; display: flex; justify-content: center; align-items: flex-start; position: relative; }
    .white-card { background: #fff; width: 100%; max-width: 1000px; border-radius: 12px; box-shadow: 0 2px 8px rgba(0,0,0,0.02); padding: 120px 0; text-align: center; }
    .auth-container { width: 420px; margin: 0 auto; }
    .icon-wrap { font-size: 48px; color: #3b82f6; margin-bottom: 25px; transform: rotate(-15deg); display: inline-block; }
    .page-title { font-size: 24px; font-weight: 700; margin-bottom: 12px; color: #222; }
    .page-desc { font-size: 14px; color: #888; margin-bottom: 50px; }
    .form-group { text-align: left; margin-bottom: 20px; }
    .input-label { font-size: 13px; font-weight: 700; color: #333; margin-bottom: 8px; display: block; }
    .form-input { width: 100%; height: 48px; padding: 0 15px; border: 1px solid #e0e0e0; border-radius: 4px; font-size: 15px; outline: none; transition: border-color 0.2s; }
    .form-input:focus { border-color: #3b82f6; }
    .btn-confirm { width: 100%; height: 48px; margin-top: 15px; background-color: #fff; border: 1px solid #3b82f6; color: #3b82f6; font-size: 15px; font-weight: 500; border-radius: 4px; cursor: pointer; transition: all 0.2s; }
    .btn-confirm:hover { background-color: #f0f7ff; }
    .link-forgot { display: block; margin-top: 20px; color: #34C5F0; font-size: 13px; font-weight: 500; }
    .link-forgot:hover { text-decoration: underline; }

    /* 틀렸을 때 흔들리는 애니메이션 정의 */
    @keyframes shake {
        0% { transform: translateX(0); }
        25% { transform: translateX(-5px); border-color: #ff4d4f; }
        50% { transform: translateX(5px); }
        75% { transform: translateX(-5px); }
        100% { transform: translateX(0); border-color: #e0e0e0; }
    }
    .shake-input {
        animation: shake 0.4s ease-in-out;
        border-color: #ff4d4f !important; /* 흔들릴 때 빨간 테두리 */
    }
</style>
</head>
<body>
    <jsp:include page="/common/header.jsp" />
    <div class="main-wrapper">
        <jsp:include page="/common/sidebar.jsp">
            <jsp:param name="activeMenu" value="myInfo" />
        </jsp:include>
        <main class="content-body">
            <div class="white-card">
                <div class="auth-container">
                    <div class="icon-wrap"><i class="fa-solid fa-key"></i></div>
                    <h2 class="page-title">비밀번호 확인</h2>
                    <p class="page-desc">사용자 정보 관리에 접속하기 전에 비밀번호를 입력해주세요.</p>
                    <form action="" method="post">
                        <div class="form-group">
                            <label class="input-label">비밀번호</label>
                            <input type="password" id="checkPw" name="checkPw" class="form-input" placeholder="비밀번호를 입력하세요" required autofocus>
                        </div>
                        <button type="submit" class="btn-confirm">확인</button>
                    </form>
                    <a href="../find/find_pw.jsp" class="link-forgot">비밀번호를 잊으셨나요?</a>
                </div>
            </div>
            <jsp:include page="/common/chat.jsp" />
        </main>
    </div>
    <jsp:include page="/common/footer.jsp" />

    <script>
    <% if (errorMsg != null) { %>
        $(document).ready(function() {
            // 1. SweetAlert2 실행
            Swal.fire({
                icon: 'error',               // 아이콘 타입 (success, error, warning, info, question)
                title: '인증 실패',
                text: '<%= errorMsg %>',
                confirmButtonColor: '#3b82f6', // 버튼 색상을 사이트 테마와 맞춤
                confirmButtonText: '다시 시도',
                background: '#fff',
                iconColor: '#ff4d4f'
            });

            // 2. 입력창 흔들기 (시각적 피드백)
            var $input = $("#checkPw");
            $input.addClass("shake-input");
            
            // 3. 입력창 초기화 및 포커스
            $input.val("");
            $input.focus();

            // 애니메이션 끝난 후 클래스 제거 (나중에 다시 작동하게 하기 위해)
            setTimeout(function() {
                $input.removeClass("shake-input");
            }, 500);
        });
    <% } %>
    </script>
</body>
</html>