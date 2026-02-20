<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.MemberService" %>
<%@ page import="dto.MemberDTO" %>
<%
    request.setCharacterEncoding("UTF-8");
    
    // 1. 세션 체크
    String loginId = (String) session.getAttribute("loginId");
    if (loginId == null) {
        response.sendRedirect("../login/login.jsp");
        return;
    }
    
    // 2. 이전 페이지에서 넘어온 사유 받기 (화면 출력용 & 로직 전달용)
    String withdrawalReason = request.getParameter("withdrawalReason");
    if(withdrawalReason == null) withdrawalReason = "";

    // 3. POST 요청 처리 (최종 확인 버튼 클릭 시 실행)
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        
        // hidden input으로 넘어온 사유를 다시 받음
        String reason = request.getParameter("withdrawalReason");
        
        MemberService service = MemberService.getInstance();
        
        // 탈퇴 기록을 남기기 위해 현재 회원 정보(이메일, 전화번호)를 조회
        MemberDTO member = service.getMemberInfo(loginId);
        
        if (member != null) {
            // ★ Service를 통해 탈퇴 로직 실행 (트랜잭션: 기록 + 상태변경)
            boolean result = service.withdrawMember(loginId, reason, member.getEmail(), member.getPhone());
            
            if (result) {
                // 성공 시 세션 만료시키고 메인으로 이동
                session.invalidate();
%>
                <script>
                    alert("회원 탈퇴가 완료되었습니다.\n그동안 이용해 주셔서 감사합니다.");
                    location.href = "../userImage/ImageMain.jsp";
                </script>
<%
                return;
            } else {
%>
                <script>
                    alert("탈퇴 처리에 실패했습니다.\n잠시 후 다시 시도해주세요.");
                    history.back();
                </script>
<%
                return;
            }
        } else {
%>
            <script>
                alert("회원 정보를 찾을 수 없습니다.");
                history.back();
            </script>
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
<title>Crepic - 회원 탈퇴 확인</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>
    /* --- Reset & Base --- */
    body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; color: #333; }
    * { box-sizing: border-box; }
    a { text-decoration: none; color: inherit; }
    ul { list-style: none; padding: 0; margin: 0; }

    /* --- Layout Wrapper --- */
    .main-wrapper {
        display: flex;
        width: 100%;
        min-height: calc(100vh - 200px);
        border-top: 1px solid #eee;
    }

    /* --- Content Body --- */
    .content-body {
        flex-grow: 1;
        background-color: #F7F7F7;
        padding: 60px;
        display: flex;
        justify-content: center;
        align-items: center; /* 화면 정중앙 정렬 */
    }

    /* --- White Card --- */
    .confirm-card {
        background: #fff;
        width: 100%;
        max-width: 600px; /* 이미지처럼 아담한 사이즈 */
        border-radius: 12px;
        padding: 80px 40px;
        box-shadow: 0 2px 8px rgba(0,0,0,0.02);
        text-align: center;
        display: flex;
        flex-direction: column;
        align-items: center;
    }

    /* 아이콘 영역 (모니터 + 자물쇠 느낌 구현) */
    .icon-area {
        margin-bottom: 30px;
        position: relative;
        width: 80px;
        height: 70px;
        display: flex;
        justify-content: center;
        align-items: center;
    }
    
    /* 모니터 아이콘 */
    .icon-monitor {
        font-size: 70px;
        color: #333;
    }
    
    /* 붉은 자물쇠 (모니터 위에 겹침) */
    .icon-lock-overlay {
        font-size: 24px;
        color: #dc2626;
        position: absolute;
        top: 40%;
        left: 50%;
        transform: translate(-50%, -50%);
        background: #fff; /* 배경을 흰색으로 해서 모니터 선을 가림 */
        border-radius: 4px;
        padding: 2px 5px;
        box-shadow: 0 0 0 2px #fff; /* 여백 확보 */
    }

    /* 텍스트 스타일 */
    .warning-title {
        font-size: 24px;
        font-weight: 700;
        color: #dc2626; /* 붉은색 타이틀 */
        margin-bottom: 15px;
    }

    .warning-desc {
        font-size: 15px;
        color: #666;
        margin-bottom: 40px;
        line-height: 1.5;
    }

    /* 버튼 스타일 */
    .btn-final-confirm {
        width: 100%;
        max-width: 320px; /* 버튼 너비 제한 */
        height: 50px;
        background-color: #dc2626;
        border: none;
        color: #fff;
        font-size: 16px;
        font-weight: 700;
        border-radius: 6px;
        cursor: pointer;
        transition: background-color 0.2s;
    }
    .btn-final-confirm:hover {
        background-color: #b91c1c;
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
            
            <div class="confirm-card">
                
                <div class="icon-area">
                    <i class="fa-solid fa-desktop icon-monitor"></i>
                    <i class="fa-solid fa-lock icon-lock-overlay"></i>
                </div>

                <h2 class="warning-title">정말로 회원 탈퇴를 하시겠습니까?</h2>
                <p class="warning-desc">
                    이 작업은 되돌릴 수 없습니다. 신중하게 결정해 주세요.
                </p>

                <form action="" method="post" style="width:100%;">
                    <input type="hidden" name="withdrawalReason" value="<%= withdrawalReason %>">
                    <button type="submit" class="btn-final-confirm">회원 탈퇴 확인</button>
                </form>

            </div>

        </main>

    </div>

    <jsp:include page="/common/footer.jsp" />

</body>
</html>