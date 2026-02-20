<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 비밀번호 찾기</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<style>
/* --- 기본 설정 --- */
body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; background-color: #fff; }
.container { width: 100%; max-width: 1200px; margin: 0 auto; padding: 0 20px; }

/* --- 위치 조정 --- */
.find-content {
    padding-top: 140px; 
    padding-bottom: 100px;
}

/* --- 박스 스타일 --- */
.auth-box {
    width: 100%;
    max-width: 580px;
    margin: 0 auto;
    border: 1px solid #e5e5e5;
    padding: 70px 60px;
    background: #fff;
    text-align: center;
    border-radius: 8px;
    box-shadow: 0 10px 30px rgba(0,0,0,0.08);
}

.page-title {
    font-size: 36px;
    font-weight: 600;
    margin-bottom: 40px;
    color: #111;
    letter-spacing: -1px;
}

/* --- 폼 요소 --- */
.input-group {
    margin-bottom: 20px;
    text-align: left;
}

.input-label {
    display: block;
    font-size: 15px;
    font-weight: 500;
    color: #333;
    margin-bottom: 10px;
}

.form-input {
    width: 100%;
    height: 60px;
    padding: 0 20px;
    border: 1px solid #ddd;
    box-sizing: border-box;
    font-size: 16px;
    outline: none;
    transition: all 0.2s;
    border-radius: 4px;
    background-color: #fafafa;
}

.form-input:focus {
    border-color: #000;
    background-color: #fff;
}

.btn-submit {
    width: 100%;
    height: 65px;
    background: #000;
    color: #fff;
    font-size: 18px;
    font-weight: 600;
    border: none;
    cursor: pointer;
    margin-top: 30px;
    transition: background 0.2s;
    border-radius: 4px;
}

.btn-submit:hover { background: #333; }

/* 하단 링크 */
.bottom-links {
    margin-top: 25px;
    font-size: 14px;
    color: #666;
}
.bottom-links a { color: #333; text-decoration: none; font-weight: 500; }
.bottom-links a:hover { text-decoration: underline; }
</style>
</head>
<body>

    <jsp:include page="/common/header.jsp" />

    <div class="container find-content">
        <div class="auth-box">
            <h1 class="page-title">비밀번호 찾기</h1>
            
            <!-- 수정된 부분: action을 find_pw_auth.jsp로 변경 -->
            <form action="find_pw_auth.jsp" method="post">
                <input type="hidden" name="findType" value="email">

                <div class="input-group">
                    <label class="input-label">아이디</label>
                    <input type="text" name="userId" class="form-input" placeholder="아이디를 입력해 주세요" required>
                </div>

                <div class="input-group">
                    <label class="input-label">이름</label>
                    <input type="text" name="userName" class="form-input" placeholder="이름을 입력해 주세요" required>
                </div>

                <div class="input-group">
                    <label class="input-label">이메일</label>
                    <input type="text" name="userContact" class="form-input" placeholder="가입하신 이메일을 입력해 주세요" required>
                </div>

                <button type="submit" class="btn-submit">확인</button>
            </form>

            <div class="bottom-links">
                아이디가 기억나지 않으세요? <a href="find_id.jsp">아이디 찾기</a>
            </div>
        </div>
    </div>

</body>
</html>