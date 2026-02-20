<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.FindService" %>
<%@ page import="dto.MemberDTO" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
    // 1. 파라미터 수신
    request.setCharacterEncoding("UTF-8");
    String name = request.getParameter("userName");
    String email = request.getParameter("userContact");

    // 2. 서비스 호출
    FindService findService = new FindService();
    MemberDTO member = findService.findIdByEmail(name, email);

    // 3. 결과 처리 로직
    String maskedId = "";
    String joinDateStr = "";
    boolean isFound = (member != null);

    if (isFound) {
        String userId = member.getUserId();
        
        // ID 마스킹 처리
        if (userId.length() > 3) {
            maskedId = userId.substring(0, 3);
            for (int i = 0; i < userId.length() - 3; i++) {
                maskedId += "*";
            }
        } else {
            maskedId = userId; 
        }

        // 날짜 포맷팅
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
        joinDateStr = sdf.format(member.getJoinDate());
    } 
    // 실패 시 alert을 띄우고 return 하던 코드를 제거했습니다.
    // 아래 HTML에서 isFound 변수로 화면을 분기합니다.
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 아이디 찾기 결과</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<style>
/* --- 공통 스타일 --- */
body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; background-color: #fff; }
.container { width: 100%; max-width: 1200px; margin: 0 auto; padding: 0 20px; }
.find-content { padding-top: 140px; padding-bottom: 100px; }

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
    margin-bottom: 30px;
    color: #111;
    letter-spacing: -1px;
}

/* --- 결과 메시지 (성공) --- */
.result-msg { margin-bottom: 40px; line-height: 1.6; color: #333; font-size: 16px; }
.result-msg strong { font-weight: 500; color: #000; }
.result-count { color: #666; font-size: 15px; margin-top: 5px; }

/* --- 정보 테이블 --- */
.info-box { border-top: 1px solid #eee; padding: 20px 0; margin-bottom: 20px; }
.info-row { display: flex; justify-content: center; margin-bottom: 15px; font-size: 15px; }
.info-row:last-child { margin-bottom: 0; }
.info-label { width: 80px; color: #888; text-align: left; font-weight: 500; }
.info-val { width: 200px; text-align: left; color: #333; font-weight: 500; }

/* --- 아이디 선택 박스 --- */
.id-select-box {
    background-color: #f9f9f9; padding: 25px 20px; border-radius: 4px;
    margin-bottom: 50px; text-align: left; display: flex;
    align-items: center; justify-content: center;
}
.radio-wrapper { display: flex; align-items: center; cursor: pointer; font-size: 15px; color: #333; }
.radio-wrapper input[type="radio"] { width: 20px; height: 20px; margin-right: 12px; accent-color: #000; cursor: pointer; }
.id-text { font-weight: 600; margin-right: 8px; }
.date-text { color: #888; font-size: 14px; }

/* --- 버튼 그룹 --- */
.btn-group { display: flex; gap: 15px; }
.btn {
    flex: 1; height: 60px; font-size: 16px; font-weight: 600;
    cursor: pointer; border-radius: 4px; transition: all 0.2s;
}
.btn-white { background: #fff; border: 1px solid #ddd; color: #333; }
.btn-white:hover { background: #f5f5f5; border-color: #ccc; }
.btn-black { background: #000; border: 1px solid #000; color: #fff; }
.btn-black:hover { background: #333; border-color: #333; }

/* --- 실패(No Result) 스타일 추가 --- */
.no-result-wrap { padding: 20px 0 40px; }
.icon-circle {
    width: 60px; height: 60px; border-radius: 50%; border: 2px solid #ddd;
    display: inline-flex; align-items: center; justify-content: center;
    margin-bottom: 25px; color: #ddd; font-size: 30px; font-weight: bold;
}
.fail-title { font-size: 22px; font-weight: 600; color: #222; margin-bottom: 15px; }
.fail-desc { font-size: 15px; color: #888; margin-bottom: 40px; line-height: 1.5; }
</style>
</head>
<body>

    <jsp:include page="/common/header.jsp" />

    <div class="container find-content">
        <div class="auth-box">
            
            <% if (isFound) { %>
                <h1 class="page-title">아이디 찾기</h1>
                
                <div class="result-msg">
                    <strong>고객님 아이디 찾기가 완료 되었습니다.</strong>
                    <div class="result-count">가입된 아이디가 총 1개 있습니다.</div>
                </div>

                <div class="info-box">
                    <div class="info-row">
                        <span class="info-label">이름</span>
                        <span class="info-val"><%= member.getName() %></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">이메일</span>
                        <span class="info-val"><%= member.getEmail() %></span>
                    </div>
                </div>

                <div class="info-box" style="border-top: 1px solid #eee; border-bottom: 1px solid #eee; padding: 25px 0;">
                    <label class="radio-wrapper" style="justify-content: center;">
                        <input type="radio" name="foundId" checked>
                        <span class="id-text"><%= maskedId %></span>
                        <span class="date-text">( 개인회원, <%= joinDateStr %> 가입 )</span>
                    </label>
                </div>

                <div class="btn-group">
                    <button type="button" class="btn btn-white" onclick="location.href='../login/login.jsp'">로그인</button>
                    <button type="button" class="btn btn-black" onclick="location.href='find_pw.jsp'">비밀번호 찾기</button>
                </div>

            <% } else { %>
                <h1 class="page-title">아이디 찾기</h1>
                
                <div class="no-result-wrap">
                    <div class="icon-circle">!</div>
                    
                    <div class="fail-title">일치하는 회원 정보가 없습니다.</div>
                    <div class="fail-desc">
                        입력하신 정보와 일치하는 회원을 찾을 수 없습니다.<br>
                        입력 내용을 다시 확인해 주세요.
                    </div>
                    
                    <div class="btn-group">
                        <button type="button" class="btn btn-white" onclick="history.back()">다시 찾기</button>
                        <button type="button" class="btn btn-black" onclick="location.href='../register/step1_agreement.jsp'">회원가입</button>
                    </div>
                </div>
            <% } %>

        </div>
    </div>

</body>
</html>