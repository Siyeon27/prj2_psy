<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");
    String userId = request.getParameter("userId");
    
    // [경로 수정] 컨텍스트 경로 가져오기 (리다이렉트용)
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 비밀번호 재설정</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

<style>
/* ... 기존 스타일 유지 ... */
body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; background-color: #fff; }
.container { width: 100%; max-width: 1200px; margin: 0 auto; padding: 0 20px; }
.find-content { padding-top: 140px; padding-bottom: 100px; }
.auth-box { width: 100%; max-width: 580px; margin: 0 auto; border: 1px solid #e5e5e5; padding: 70px 60px; background: #fff; border-radius: 8px; box-shadow: 0 10px 30px rgba(0,0,0,0.08); }
.page-title { font-size: 36px; font-weight: 600; margin-bottom: 50px; color: #111; text-align: center; letter-spacing: -1px; }
.input-group { margin-bottom: 25px; text-align: left; }
.input-label { display: block; font-size: 15px; font-weight: 500; color: #333; margin-bottom: 10px; }
.static-id { font-size: 18px; font-weight: 700; color: #000; margin-top: 5px; margin-bottom: 30px; padding-left: 5px; }
.form-input { width: 100%; height: 60px; padding: 0 20px; border: 1px solid #ddd; box-sizing: border-box; font-size: 16px; outline: none; transition: all 0.2s; background-color: #fafafa; border-radius: 4px; }
.form-input:focus { border-color: #000; background-color: #fff; }
.help-text { font-size: 13px; color: #888; margin-top: 8px; line-height: 1.4; }
.btn-group { display: flex; gap: 15px; margin-top: 40px; }
.btn { flex: 1; height: 60px; font-size: 16px; font-weight: 600; cursor: pointer; border-radius: 4px; transition: all 0.2s; }
.btn-black { background: #000; border: 1px solid #000; color: #fff; }
.btn-black:hover { background: #333; border-color: #333; }
.btn-white { background: #fff; border: 1px solid #333; color: #333; }
.btn-white:hover { background: #f5f5f5; }

/* ★★★ 흔들림 애니메이션 (Ssambbong Effect) ★★★ */
@keyframes shake {
    0% { transform: translateX(0); }
    25% { transform: translateX(-5px); border-color: #ff4d4f; }
    50% { transform: translateX(5px); }
    75% { transform: translateX(-5px); }
    100% { transform: translateX(0); border-color: #ddd; }
}
.shake-input {
    animation: shake 0.4s ease-in-out;
    border-color: #ff4d4f !important; /* 흔들릴 때 빨간 테두리 강제 적용 */
}
</style>

<script>
    // 페이지 로드 시 userId 체크 (Java 로직 대체)
    $(document).ready(function() {
        <% if(userId == null || userId.equals("")) { %>
            Swal.fire({
                icon: 'error',
                title: '잘못된 접근',
                text: '유효하지 않은 접근입니다. 로그인 페이지로 이동합니다.',
                confirmButtonColor: '#000',
                confirmButtonText: '확인',
                allowOutsideClick: false
            }).then((result) => {
                if (result.isConfirmed) {
                    location.href = '<%=contextPath%>/login/login.jsp';
                }
            });
        <% } %>
    });

    // 공통 에러 표시 함수 (Alert + Shake)
    function showValidationError(msg, targetSelector) {
        Swal.fire({
            icon: 'warning',
            title: '입력 확인',
            text: msg,
            confirmButtonColor: '#000', // 페이지 테마에 맞춘 블랙 버튼
            confirmButtonText: '확인'
        });

        if (targetSelector) {
            var $target = $(targetSelector);
            $target.addClass('shake-input');
            $target.focus();
            
            // 다음 번에도 흔들릴 수 있게 클래스 제거
            setTimeout(function() {
                $target.removeClass('shake-input');
            }, 500);
        }
        return false;
    }

    function checkPw() {
        var pw = $("input[name='newPw']").val();
        var pwConfirm = $("input[name='newPwConfirm']").val();
        
        // 1. 비밀번호 일치 확인
        if (pw != pwConfirm) {
            return showValidationError("비밀번호가 일치하지 않습니다.\n다시 확인해 주세요.", "input[name='newPwConfirm']");
        }

        // 2. 공백 확인
        if (pw.search(/\s/) != -1) {
            return showValidationError("비밀번호는 공백을 포함할 수 없습니다.", "input[name='newPw']");
        }

        // 3. 길이 확인 (10 ~ 16자)
        if (pw.length < 10 || pw.length > 16) {
             return showValidationError("비밀번호는 10자 이상, 16자 이하로 입력해주세요.", "input[name='newPw']");
        }

        // 4. 조합 확인 (영문, 숫자, 특수문자 중 2가지 이상 혼합)
        var num = pw.search(/[0-9]/g);
        var eng = pw.search(/[a-zA-Z]/g);
        var spe = pw.search(/[`~!@@#$%^&*|₩₩₩'₩";:₩/?]/gi);

        var count = 0;
        if(num >= 0) count++;
        if(eng >= 0) count++;
        if(spe >= 0) count++;

        if (count < 2) {
            return showValidationError("비밀번호는 영문, 숫자, 특수문자 중 2가지 이상을 혼합해야 합니다.", "input[name='newPw']");
        }

        return true;
    }
</script>
</head>
<body>

    <% if(userId != null && !userId.equals("")) { %>
    
    <jsp:include page="/common/header.jsp" />

    <div class="container find-content">
        <div class="auth-box">
            <h1 class="page-title">비밀번호 재설정</h1>
            
            <form action="updatePwAction.jsp" method="post" onsubmit="return checkPw()">
                
                <div class="input-group" style="margin-bottom: 10px;">
                    <label class="input-label">아이디</label>
                    <div class="static-id"><%= userId %></div>
                    <input type="hidden" name="userId" value="<%= userId %>">
                </div>

                <div class="input-group">
                    <label class="input-label">새 비밀번호</label>
                    <input type="password" name="newPw" class="form-input" placeholder="새로운 비밀번호를 입력해 주세요" required>
                    <p class="help-text">(영문 대소문자/숫자/특수문자 중 2가지 이상 조합, 10자~16자)</p>
                </div>

                <div class="input-group">
                    <label class="input-label">새 비밀번호 확인</label>
                    <input type="password" name="newPwConfirm" class="form-input" placeholder="비밀번호를 한번 더 입력해 주세요" required>
                </div>

                <div class="btn-group">
                    <button type="submit" class="btn btn-black">비밀번호 변경</button>
                    <button type="button" class="btn btn-white" onclick="location.href='<%=contextPath%>/login/login.jsp'">취소</button>
                </div>
            </form>
        </div>
    </div>
    
    <% } %> </body>
</html>