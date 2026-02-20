<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.FindService" %>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 파라미터 수신
    String userId = request.getParameter("userId");
    String userName = request.getParameter("userName");
    String userContact = request.getParameter("userContact"); // 이메일

    // 2. 유효한 회원인지 DB 확인
    FindService service = new FindService();
    boolean isValid = false;
    
    // Null 체크 (직접 접근 방지)
    if(userId != null && userName != null && userContact != null) {
        isValid = service.verifyUser(userId, userName, userContact);
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 비밀번호 찾기 인증</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<style>
/* --- 기본 설정 --- */
body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; background-color: #fff; }
.container { width: 100%; max-width: 1200px; margin: 0 auto; padding: 0 20px; }

/* --- 레이아웃 --- */
.find-content { padding-top: 140px; padding-bottom: 100px; }
.auth-box { 
    width: 100%; max-width: 580px; margin: 0 auto; 
    border: 1px solid #e5e5e5; padding: 70px 60px; 
    background: #fff; border-radius: 8px; 
    box-shadow: 0 10px 30px rgba(0,0,0,0.08); 
    text-align: center; /* 기본 중앙 정렬 */
}
.page-title { font-size: 36px; font-weight: 600; margin-bottom: 50px; color: #111; letter-spacing: -1px; }

/* --- 폼 스타일 (내부는 좌측 정렬) --- */
.form-inner { text-align: left; }
.section-wrap { margin-bottom: 30px; }
.section-label { font-size: 15px; font-weight: 600; color: #333; margin-bottom: 12px; display: block; }

/* 라디오 버튼 */
.radio-wrap { display: flex; align-items: center; margin-bottom: 10px; }
.radio-wrap input[type="radio"] { width: 20px; height: 20px; margin-right: 8px; accent-color: #000; }
.radio-text { font-size: 15px; }

/* 이메일 행 */
.email-row { display: flex; align-items: center; gap: 15px; margin-bottom: 10px; }
.email-val { font-size: 16px; font-weight: 700; color: #000; }

/* 인증번호 받기 버튼 & 비활성화 스타일 */
.btn-auth-send { 
    padding: 8px 15px; font-size: 13px; background: #fff; 
    border: 1px solid #333; color: #333; cursor: pointer; 
    transition: all 0.2s; min-width: 110px;
}
.btn-auth-send:hover { background: #f5f5f5; }
.btn-disabled {
    background: #f0f0f0 !important; color: #aaa !important; 
    border: 1px solid #ddd !important; cursor: not-allowed !important;
}

/* 입력창 */
.auth-input { 
    width: 100%; height: 55px; padding: 0 15px; 
    border: 1px solid #ddd; box-sizing: border-box; 
    font-size: 15px; outline: none; transition: all 0.2s; 
    background-color: #fafafa; border-radius: 4px; 
}
.auth-input:focus { border-color: #000; background-color: #fff; }

/* 도움말 텍스트 */
.help-text { font-size: 13px; color: #888; margin-top: 10px; line-height: 1.5; }

/* 에러 메시지 (인라인) */
.error-msg { color: #e74c3c; font-size: 13px; margin-top: 8px; font-weight: 500; display: none; }
.input-error { border-color: #e74c3c !important; background-color: #fff8f8; }

/* 하단 버튼 그룹 */
.btn-group { display: flex; gap: 15px; margin-top: 40px; }
.btn { 
    flex: 1; height: 60px; font-size: 16px; font-weight: 600; 
    cursor: pointer; border-radius: 4px; transition: all 0.2s; 
}
.btn-black { background: #000; border: 1px solid #000; color: #fff; }
.btn-black:hover { background: #333; border-color: #333; }
.btn-white { background: #fff; border: 1px solid #333; color: #333; }
.btn-white:hover { background: #f5f5f5; }

/* --- 결과 없음(실패) 화면 스타일 --- */
.no-result-wrap { padding: 20px 0 10px; }
.icon-circle { 
    width: 60px; height: 60px; border-radius: 50%; border: 2px solid #ddd; 
    display: inline-flex; align-items: center; justify-content: center; 
    margin-bottom: 25px; color: #ddd; font-size: 30px; font-weight: bold; 
}
.fail-title { font-size: 22px; font-weight: 600; color: #222; margin-bottom: 15px; }
.fail-desc { font-size: 15px; color: #888; margin-bottom: 40px; line-height: 1.5; }

/* --- 토스트 팝업 --- */
#toast-container {
    position: fixed; bottom: 50px; left: 50%; transform: translateX(-50%);
    background: rgba(0, 0, 0, 0.85); color: #fff; padding: 15px 30px;
    border-radius: 30px; font-size: 15px; z-index: 9999;
    opacity: 0; visibility: hidden; transition: opacity 0.3s, visibility 0.3s;
    box-shadow: 0 5px 15px rgba(0,0,0,0.2); white-space: nowrap;
}
#toast-container.show { opacity: 1; visibility: visible; }
</style>

<script>
$(document).ready(function() {
    var isAuthSent = false;     // 인증번호 발송 여부
    var timer = null;           // 타이머 객체
    var timeLeft = 30;          // 타이머 시간 (초)

    // [UI] 토스트 메시지 출력
    function showToast(msg) {
        var toast = $("#toast-container");
        toast.text(msg);
        toast.addClass("show");
        setTimeout(function(){ toast.removeClass("show"); }, 3000);
    }

    // [UI] 인라인 에러 표시
    function showError(msg) {
        $(".auth-input").addClass("input-error");
        $(".error-msg").text(msg).show();
    }

    // [UI] 에러 초기화 (입력 시)
    $(".auth-input").on("input", function() {
        $(this).removeClass("input-error");
        $(".error-msg").hide();
    });

    // [기능] 타이머 함수 (30초 쿨타임)
    function startCooldown() {
        var $btn = $(".btn-auth-send");
        
        // 버튼 비활성화
        $btn.addClass("btn-disabled").prop("disabled", true);
        $btn.text(timeLeft + "초 후 재전송");

        timer = setInterval(function() {
            timeLeft--;
            if (timeLeft <= 0) {
                // 시간 종료 -> 버튼 활성화
                clearInterval(timer);
                $btn.removeClass("btn-disabled").prop("disabled", false);
                $btn.text("인증번호 받기");
                timeLeft = 30; // 시간 초기화
            } else {
                $btn.text(timeLeft + "초 후 재전송");
            }
        }, 1000);
    }

    // 1. 인증번호 받기 버튼 클릭
    $(".btn-auth-send").click(function() {
        // 비활성 상태면 클릭 무시
        if ($(this).hasClass("btn-disabled")) return;

        var email = "<%= userContact %>";
        
        // 타이머 시작 (중복 클릭 방지)
        startCooldown();

        // 메일 발송 AJAX
        $.ajax({
            type: "POST",
            url: "ajax_send_auth.jsp",
            data: { email: email },
            success: function(response) {
                if(response.trim() === "success") {
                    showToast("인증번호가 메일로 발송되었습니다.");
                    isAuthSent = true;
                    $(".auth-input").focus();
                } else {
                    showToast("메일 발송 실패. 잠시 후 다시 시도해주세요.");
                    // 실패 시 타이머를 계속 돌릴지, 멈출지는 정책에 따라 결정 (여기선 유지)
                }
            },
            error: function() {
                showToast("시스템 오류가 발생했습니다.");
            }
        });
    });

    // 2. 확인 버튼 클릭 (폼 제출)
    $("#authForm").submit(function(e) {
        e.preventDefault(); // 기본 submit 막기

        if (!isAuthSent) {
            showToast("먼저 인증번호 받기를 진행해주세요.");
            return;
        }

        var inputCode = $("input[name='authCode']").val();
        
        if (inputCode == "") {
            showError("인증번호를 입력해주세요.");
            return;
        }

        // 인증번호 검증 AJAX
        $.ajax({
            type: "POST",
            url: "ajax_verify_auth.jsp",
            data: { code: inputCode },
            success: function(res) {
                if(res.trim() === "true") {
                    // 성공 시 실제 폼 제출 -> 다음 페이지 이동
                    document.getElementById("authForm").submit();
                } else {
                    // 실패 시 에러 메시지 표시
                    showError("인증번호가 일치하지 않습니다. 다시 확인해주세요.");
                }
            },
            error: function() {
                showToast("인증 확인 중 오류가 발생했습니다.");
            }
        });
    });
});
</script>
</head>
<body>
    <jsp:include page="/common/header.jsp" />

    <div id="toast-container"></div>

    <div class="container find-content">
        <div class="auth-box">
            
            <% if (isValid) { %>
                <h1 class="page-title">비밀번호 찾기</h1>
                
                <form id="authForm" action="find_pw_reset.jsp" method="post" class="form-inner">
                    <input type="hidden" name="userId" value="<%= userId %>">

                    <div class="section-wrap">
                        <span class="section-label">본인확인 인증</span>
                        <label class="radio-wrap">
                            <input type="radio" checked disabled>
                            <span class="radio-text">이메일</span>
                        </label>
                    </div>

                    <div class="section-wrap">
                        <span class="section-label">이메일</span>
                        <div class="email-row">
                            <span class="email-val"><%= userContact %></span>
                            <button type="button" class="btn-auth-send">인증번호 받기</button>
                        </div>
                    </div>

                    <div class="section-wrap">
                        <span class="section-label">인증번호</span>
                        <input type="text" name="authCode" class="auth-input" placeholder="인증번호 입력" required>
                        <div class="error-msg">인증번호가 일치하지 않습니다.</div>
                        
                        <p class="help-text">
                            1회 발송된 인증번호의 유효 시간은 60분이며,<br>
                            인증번호 발송 버튼을 누른 후 30초 간은 재전송이 불가능합니다.
                        </p>
                    </div>

                    <div class="btn-group">
                        <button type="submit" class="btn btn-black">확인</button>
                        <button type="button" class="btn btn-white" onclick="history.back()">취소</button>
                    </div>
                </form>

            <% } else { %>
                <h1 class="page-title">비밀번호 찾기</h1>
                
                <div class="no-result-wrap">
                    <div class="icon-circle">!</div>
                    <div class="fail-title">일치하는 회원 정보가 없습니다.</div>
                    <div class="fail-desc">
                        입력하신 정보와 일치하는 회원을 찾을 수 없습니다.<br>
                        입력 내용을 다시 확인해 주세요.
                    </div>
                    <div class="btn-group">
                        <button type="button" class="btn btn-black" onclick="history.back()">다시 입력하기</button>
                        <button type="button" class="btn btn-white" onclick="location.href='../register/join.jsp'">회원가입</button>
                    </div>
                </div>
            <% } %>

        </div>
    </div>

</body>
</html>