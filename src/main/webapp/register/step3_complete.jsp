<%@page import="service.JoinService"%>
<%@page import="dto.MemberDTO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 파라미터 수신
    String userId = request.getParameter("userid");
    String userPw = request.getParameter("userpw");
    String userName = request.getParameter("username");
    String email = request.getParameter("email");
    
    String p1 = request.getParameter("phone1");
    String p2 = request.getParameter("phone2");
    String p3 = request.getParameter("phone3");
    String phone = "";
    if(p1 != null && p2 != null && p3 != null) {
        phone = p1 + "-" + p2 + "-" + p3;
    }

    // 에러 메시지 관리 변수
    String errorMsg = null;
    boolean goBack = true; // true: history.back(), false: 특정 페이지로 이동

    // 2. 비정상 접근(파라미터 누락) 체크
    if(userId == null || userPw == null) {
        errorMsg = "잘못된 접근입니다.";
        goBack = false; 
    }

    // 3. 서비스 객체 생성 및 중복 체크 (에러가 없을 때만 실행)
    JoinService service = new JoinService();

    if (errorMsg == null) {
        if(service.checkIdDuplicate(userId)) {
            errorMsg = "이미 사용 중인 [아이디] 입니다.\\n다른 아이디를 사용해주세요.";
        } else if(service.checkEmailDuplicate(email)) {
            errorMsg = "이미 가입된 [이메일] 입니다.\\n다른 이메일을 사용해주세요.";
        } else if(service.checkPhoneDuplicate(phone)) {
            errorMsg = "이미 가입된 [전화번호] 입니다.";
        }
    }

    // ============================================================
    // ★ [핵심] 에러 발생 시 알림창만 띄우고 JSP 실행 종료 (return)
    //    -> 이렇게 하면 아래쪽 HTML과 섞이지 않아 태그 오류가 사라집니다.
    // ============================================================
    if (errorMsg != null) {
%>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script>
        $(document).ready(function() {
            Swal.fire({
                icon: 'warning',
                title: '가입 실패',
                text: '<%= errorMsg %>',
                confirmButtonColor: '#000',
                confirmButtonText: '확인',
                allowOutsideClick: false
            }).then((result) => {
                <% if(goBack) { %>
                    history.back();
                <% } else { %>
                    // 로그인 페이지나 이전 단계로 이동 (경로에 맞게 수정하세요)
                    location.href = 'step2_info.jsp'; 
                <% } %>
            });
        });
    </script>
<%
        return; // ★ 여기서 파일 실행을 멈춤! 아래 HTML은 실행되지 않음.
    }
    
    // 4. 모든 중복 검사 통과 -> 가입 진행
    MemberDTO dto = new MemberDTO();
    dto.setUserId(userId);
    dto.setPassword(userPw);
    dto.setName(userName);
    dto.setEmail(email);
    dto.setPhone(phone);
    dto.setProfileImage(null); 

    boolean isJoinSuccess = service.joinMember(dto);
    
    // 5. DB 에러 처리
    if(!isJoinSuccess) {
%>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script>
        Swal.fire({
            icon: 'error',
            title: '시스템 오류',
            text: '회원가입에 실패했습니다. 관리자에게 문의해주세요.',
            confirmButtonColor: '#000'
        }).then(() => { history.back(); });
    </script>
<%
        return;
    }
    
    // 6. 성공 시 HTML 출력 (여기서부터 진짜 페이지 시작)
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 가입완료</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<script src="https://cdn.jsdelivr.net/npm/canvas-confetti@1.6.0/dist/confetti.browser.min.js"></script>

<style>
/* ... Reset & Basics ... */
body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; background-color: #fff; }
a { text-decoration: none; color: inherit; }

.container {
   width: 100%;
   max-width: 1200px;
   margin: 0 auto;
   padding: 0 20px;
}

.content {
   max-width: 800px;
   margin: 60px auto 100px;
}

.page-title {
   text-align: center;
   font-size: 32px;
   font-weight: 500;
   margin-bottom: 50px;
}

/* Step Indicator */
.step-indicator {
   display: flex;
   justify-content: center;
   gap: 40px;
   margin-bottom: 60px;
   font-size: 14px;
   color: #aaa;
}
.step-item.active { color: #333; font-weight: bold; }
.step-item:not(:last-child)::after { content: '>'; margin-left: 40px; font-weight: 300; color: #ddd; }

/* Complete Box */
.complete-box {
   border: 1px solid #e5e5e5;
   padding: 80px 0;
   text-align: center;
   margin-bottom: 30px;
   background: #fff;
    border-radius: 8px;
    box-shadow: 0 5px 20px rgba(0,0,0,0.03);
}

/* 아이콘 팝업 애니메이션 */
.icon-circle {
   width: 80px;
   height: 80px;
   background-color: #000;
   border-radius: 50%;
   display: flex;
   align-items: center;
   justify-content: center;
   margin: 0 auto 30px;
   font-size: 32px;
   color: #fff;
    animation: popUp 0.5s cubic-bezier(0.175, 0.885, 0.32, 1.275);
}

@keyframes popUp {
    0% { transform: scale(0); opacity: 0; }
    100% { transform: scale(1); opacity: 1; }
}

.complete-title {
   font-size: 26px;
   font-weight: 700;
   color: #333;
   margin-bottom: 15px;
}

.complete-sub {
   font-size: 16px;
   color: #666;
   margin-bottom: 50px;
}

.highlight {
   font-weight: bold;
   color: #000;
    text-decoration: underline;
    text-underline-offset: 4px;
}

/* Info List */
.info-list-wrapper {
   width: 400px;
   margin: 0 auto;
   border-top: 1px solid #e5e5e5;
   border-bottom: 1px solid #e5e5e5;
   padding: 30px 0;
   text-align: left;
}

.info-row {
   display: flex;
   margin-bottom: 15px;
   font-size: 15px;
}

.info-row:last-child { margin-bottom: 0; }
.info-label { width: 120px; color: #666; font-weight: 500; padding-left: 20px; }
.info-value { color: #333; font-weight: 600; }

/* Buttons */
.btn-group {
    display: flex;
    gap: 15px;
    margin-top: 40px;
    justify-content: center;
}

.btn {
   width: 200px;
   height: 55px;
   font-size: 16px;
   font-weight: 600;
   cursor: pointer;
   border-radius: 4px;
   transition: all 0.2s;
    display: flex;
    align-items: center;
    justify-content: center;
}

.btn-black {
    background: #000;
    border: 1px solid #000;
    color: #fff;
}
.btn-black:hover {
    background: #333;
    border-color: #333;
}

.btn-white {
    background: #fff;
    border: 1px solid #ccc;
    color: #333;
}
.btn-white:hover {
    background: #f9f9f9;
    border-color: #999;
}
</style>
</head>
<body>

   <jsp:include page="/common/header.jsp" />

   <div class="container content">
      <h1 class="page-title">회원 가입 완료</h1>

      <div class="step-indicator">
         <div class="step-item">1. 약관동의</div>
         <div class="step-item">2. 정보입력</div>
         <div class="step-item active">3. 가입완료</div>
      </div>

      <div class="complete-box">
         <div class="icon-circle">
            <i class="fa-solid fa-check"></i>
         </div>

         <h2 class="complete-title">회원가입이 완료 되었습니다!</h2>
         <p class="complete-sub">
            <span class="highlight"><%= dto.getName() %></span> 님, Crepic의 회원이 되신 것을 환영합니다.
         </p>

         <div class="info-list-wrapper">
            <div class="info-row">
               <span class="info-label">아이디</span> <span class="info-value"><%= dto.getUserId() %></span>
            </div>
            <div class="info-row">
               <span class="info-label">이름</span> <span class="info-value"><%= dto.getName() %></span>
            </div>
            <div class="info-row">
               <span class="info-label">이메일</span> <span class="info-value"><%= dto.getEmail() %></span>
            </div>
                <div class="info-row">
               <span class="info-label">전화번호</span> <span class="info-value"><%= dto.getPhone() %></span>
            </div>
         </div>

            <div class="btn-group">
                <a href="<%=request.getContextPath()%>/index.jsp" class="btn btn-white">메인으로 이동</a>
                <a href="<%=request.getContextPath()%>/login/login.jsp" class="btn btn-black">로그인 하러 가기</a>
            </div>
      </div>
   </div>
    
    <jsp:include page="/common/footer.jsp" />

    <script>
        // ★★★ 쌈뽕한 폭죽 효과 스크립트 ★★★
        $(document).ready(function() {
            var duration = 3 * 1000; // 3초간 지속
            var animationEnd = Date.now() + duration;
            var defaults = { startVelocity: 30, spread: 360, ticks: 60, zIndex: 0 };

            function randomInRange(min, max) {
              return Math.random() * (max - min) + min;
            }

            var interval = setInterval(function() {
              var timeLeft = animationEnd - Date.now();

              if (timeLeft <= 0) {
                return clearInterval(interval);
              }

              var particleCount = 50 * (timeLeft / duration);
              
              // 화면 양쪽에서 폭죽 발사
              confetti(Object.assign({}, defaults, { particleCount, origin: { x: randomInRange(0.1, 0.3), y: Math.random() - 0.2 } }));
              confetti(Object.assign({}, defaults, { particleCount, origin: { x: randomInRange(0.7, 0.9), y: Math.random() - 0.2 } }));
            }, 250);
        });
    </script>
</body>
</html>