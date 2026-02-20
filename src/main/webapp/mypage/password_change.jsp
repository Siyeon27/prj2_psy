<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.MemberService" %>
<%@ page import="java.util.regex.Pattern" %> 

<%
    // 1. 세션 체크
    String loginId = (String) session.getAttribute("loginId");
    if (loginId == null) {
        response.sendRedirect("../login/login.jsp");
        return;
    }

    // 2. POST 요청 처리 (변경 버튼 클릭 시)
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        request.setCharacterEncoding("UTF-8");
        String currentPw = request.getParameter("currentPw");
        String newPw = request.getParameter("newPw");
        String confirmPw = request.getParameter("confirmPw");
        
        // --- [서버단 유효성 검사 1차] ---
        
        // (1) 새 비밀번호와 확인용 비밀번호 일치 여부
        if (!newPw.equals(confirmPw)) {
%>
            <script>alert("새 비밀번호 확인이 일치하지 않습니다."); history.back();</script>
<%
            return;
        }

        // (2) 현재 비밀번호와 새 비밀번호가 문자열 상으로 같은지 확인
        if (currentPw.equals(newPw)) {
%>
            <script>alert("현재 사용 중인 비밀번호로는 변경할 수 없습니다."); history.back();</script>
<%
            return;
        }

        MemberService service = MemberService.getInstance();
        
        // (3) 현재 비밀번호가 DB 정보와 일치하는지 확인
        // (MemberService 내부에서 암호화하여 비교함)
        if (!service.checkPassword(loginId, currentPw)) {
%>
            <script>alert("현재 비밀번호가 일치하지 않습니다."); history.back();</script>
<%
            return;
        }
        
        // (4) 비밀번호 변경 실행
        // MemberService가 int 값을 반환함 (1:성공, -1:규칙위반, -2:기존비번동일, 0:에러)
        int result = service.changePassword(loginId, newPw);
        
        if (result == 1) {
            // 성공
%>
            <script>
                alert("비밀번호가 성공적으로 변경되었습니다.\n보안을 위해 다시 로그인해주세요.");
                location.href = "../login/logout.jsp"; // 로그아웃 처리
            </script>
<%
            return;
        } else if (result == -2) {
            // [중요] 기존 비밀번호와 암호화된 값이 같을 때
%>
            <script>
                alert("현재 사용 중인 비밀번호와 동일합니다.\n새로운 비밀번호로 변경해주세요.");
                history.back();
            </script>
<%
            return;
        } else if (result == -1) {
            // 보안 규칙 위반
%>
            <script>
                alert("비밀번호 보안 규칙에 위배됩니다.\n(공백 불가, 10~16자, 영문/숫자/특수문자 중 2가지 이상 조합)");
                history.back();
            </script>
<%
            return;
        } else {
            // 기타 DB 에러
%>
            <script>alert("비밀번호 변경에 실패했습니다. 관리자에게 문의하세요."); history.back();</script>
<%
            return;
        }
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 비밀번호 변경</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>
    /* --- Reset & Base --- */
    body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; color: #333; }
    * { box-sizing: border-box; }
    a { text-decoration: none; color: inherit; }
    ul { list-style: none; padding: 0; margin: 0; }

    /* --- Layout Wrapper (전체 레이아웃) --- */
    .main-wrapper {
        display: flex;
        width: 100%;
        min-height: calc(100vh - 200px);
        border-top: 1px solid #eee;
    }

    /* --- 2. Right Content Area (회색 배경) --- */
    .content-body {
        flex-grow: 1;
        background-color: #F7F7F7; /* 배경색 */
        padding: 60px;
        display: flex;
        justify-content: center;
        align-items: flex-start;
    }

    /* --- 3. White Card (중앙 박스) --- */
    .white-card {
        background: #fff;
        width: 100%;
        max-width: 1000px; /* 넓은 박스 */
        border-radius: 12px;
        padding: 100px 0; /* 위아래 여백 넉넉하게 */
        box-shadow: 0 2px 8px rgba(0,0,0,0.02);
        display: flex;
        flex-direction: column;
        align-items: center;
    }

    .page-title {
        font-size: 24px;
        font-weight: 700;
        margin-bottom: 50px;
        color: #222;
        text-align: center;
    }

    /* 폼 컨테이너 (박스 내부 중앙 정렬용) */
    .form-container {
        width: 400px; /* 입력창 너비 고정 */
    }

    .form-group {
        margin-bottom: 25px;
    }

    .input-label {
        display: block;
        font-size: 13px;
        font-weight: 700;
        color: #444;
        margin-bottom: 8px;
    }

    .form-input {
        width: 100%;
        height: 50px;
        padding: 0 15px;
        border: 1px solid #e0e0e0;
        border-radius: 4px;
        font-size: 14px;
        transition: border-color 0.2s;
    }
    .form-input:focus { outline: none; border-color: #3b82f6; }
    .form-input::placeholder { color: #bbb; }
    
    .help-text {
        font-size: 12px;
        color: #888;
        margin-top: 5px;
    }

    /* 변경 버튼 스타일 (흰색 배경 + 파란 테두리) */
    .btn-change {
        width: 100%;
        height: 50px;
        background-color: #fff;
        border: 1px solid #3b82f6;
        color: #3b82f6;
        font-size: 15px;
        font-weight: 600;
        border-radius: 4px;
        cursor: pointer;
        margin-top: 20px;
        transition: all 0.2s;
    }
    .btn-change:hover {
        background-color: #3b82f6;
        color: #fff;
    }

</style>

<script>
    function checkPw() {
        var currentPw = $("input[name='currentPw']").val();
        var newPw = $("input[name='newPw']").val();
        var confirmPw = $("input[name='confirmPw']").val();
        
        // 1. 현재 비밀번호와 새 비밀번호가 같은지 확인
        if (currentPw === newPw) {
            alert("현재 사용 중인 비밀번호로는 변경할 수 없습니다.");
            $("input[name='newPw']").val("").focus();
            $("input[name='confirmPw']").val("");
            return false;
        }

        // 2. 새 비밀번호 일치 확인
        if (newPw != confirmPw) {
            alert("새 비밀번호가 일치하지 않습니다.");
            $("input[name='confirmPw']").focus();
            return false;
        }

        // 3. 공백 확인
        if (newPw.search(/\s/) != -1) {
            alert("비밀번호는 공백을 포함할 수 없습니다.");
            return false;
        }

        // 4. 길이 확인 (10 ~ 16자)
        if (newPw.length < 10 || newPw.length > 16) {
             alert("비밀번호는 10자 이상, 16자 이하로 입력해주세요.");
             return false;
        }

        // 5. 조합 확인 (영문, 숫자, 특수문자 중 2가지 이상 혼합)
        var num = newPw.search(/[0-9]/g);
        var eng = newPw.search(/[a-zA-Z]/g);
        var spe = newPw.search(/[`~!@@#$%^&*|₩₩₩'₩";:₩/?]/gi);

        var count = 0;
        if(num >= 0) count++;
        if(eng >= 0) count++;
        if(spe >= 0) count++;

        if (count < 2) {
            alert("비밀번호는 영문, 숫자, 특수문자 중 2가지 이상을 혼합해야 합니다.");
            return false;
        }

        return true;
    }
</script>

</head>
<body>

    <jsp:include page="/common/header.jsp" />

    <div class="main-wrapper">
        
        <jsp:include page="/common/sidebar.jsp">
            <jsp:param name="activeMenu" value="myInfo" />
        </jsp:include>

        <main class="content-body">
            
            <div class="white-card">
                <h2 class="page-title">비밀번호 변경</h2>

                <div class="form-container">
                    <form action="" method="post" onsubmit="return checkPw()">
                        
                        <div class="form-group">
                            <label class="input-label">현재 비밀번호</label>
                            <input type="password" name="currentPw" class="form-input" placeholder="현재 비밀번호를 입력하세요" required>
                        </div>

                        <div class="form-group">
                            <label class="input-label">새 비밀번호</label>
                            <input type="password" name="newPw" class="form-input" placeholder="새 비밀번호를 입력하세요" required>
                            <p class="help-text">(영문/숫자/특수문자 2가지 이상 조합, 10자~16자)</p>
                        </div>

                        <div class="form-group">
                            <label class="input-label">새 비밀번호 확인</label>
                            <input type="password" name="confirmPw" class="form-input" placeholder="새 비밀번호를 다시 입력하세요" required>
                        </div>

                        <button type="submit" class="btn-change">변경</button>

                    </form>
                </div>

            </div>

        </main>

    </div>

    <jsp:include page="/common/footer.jsp" />

</body>
</html>