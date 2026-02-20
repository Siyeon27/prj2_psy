<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // 파라미터로 전달된 에러 정보 수신
    String code = request.getParameter("code");
    String message = request.getParameter("message");
    
    // 기본 메시지 설정
    if (code == null) code = "UNKNOWN_ERROR";
    if (message == null) message = "알 수 없는 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>결제 실패 - Crepic</title>
    <link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style type="text/css">
        body { margin: 0; padding: 0; background-color: #f5f6f7; }
        #wrap { display: flex; flex-direction: column; min-height: 100vh; }
        .main-wrapper { display: flex; width: 100%; min-height: calc(100vh - 200px); border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; padding: 40px; display: flex; flex-direction: column; align-items: center; justify-content: center; }
        
        /* 실패 박스 스타일 */
        .fail-container { 
            width: 100%; max-width: 600px; 
            background: #fff; border-radius: 12px; 
            box-shadow: 0 4px 12px rgba(0,0,0,0.05); 
            padding: 50px 40px; text-align: center; border: 1px solid #eee;
        }

        .fail-icon { font-size: 60px; color: #ef4444; margin-bottom: 20px; } /* 붉은색 */
        .fail-title { font-size: 24px; font-weight: bold; color: #333; margin-bottom: 10px; }
        .fail-desc { font-size: 15px; color: #666; margin-bottom: 30px; line-height: 1.6; }

        /* 에러 정보 박스 */
        .error-box { background-color: #fef2f2; border: 1px solid #fee2e2; border-radius: 8px; padding: 15px; margin-bottom: 30px; text-align: left; }
        .error-label { font-size: 13px; color: #991b1b; font-weight: bold; margin-bottom: 5px; }
        .error-msg { font-size: 14px; color: #b91c1c; word-break: break-all; }

        /* 버튼 영역 */
        .btn-area { display: flex; gap: 10px; justify-content: center; }
        .btn-home { background: #fff; border: 1px solid #ddd; color: #333; padding: 12px 30px; border-radius: 4px; text-decoration: none; font-weight: 500; transition: all 0.2s; }
        .btn-retry { background: #ef4444; border: 1px solid #ef4444; color: #fff; padding: 12px 30px; border-radius: 4px; text-decoration: none; font-weight: 500; transition: all 0.2s; }
        
        .btn-home:hover { background: #f5f5f5; color: #333; }
        .btn-retry:hover { background: #dc2626; color: #fff; }
    </style>
</head>
<body>

<div id="wrap">
    <jsp:include page="../common/header.jsp"/>
    
    <div class="main-wrapper">
        <jsp:include page="../common/sidebar.jsp">
            <jsp:param name="activeMenu" value="payment"/>
        </jsp:include>

        <main class="content-body">
            <div class="fail-container">
                <i class="fa-solid fa-circle-exclamation fail-icon"></i>
                <h2 class="fail-title">결제에 실패했습니다</h2>
                <p class="fail-desc">
                    요청하신 결제 처리가 완료되지 않았습니다.<br>
                    아래 원인을 확인하시거나 다시 시도해 주세요.
                </p>

                <div class="error-box">
                    <div class="error-label">오류 코드: <%= code %></div>
                    <div class="error-msg"><%= message %></div>
                </div>

                <div class="btn-area">
                    <a href="payment.jsp" class="btn-home">이전으로</a>
                    <a href="payment.jsp" class="btn-retry">다시 결제하기</a>
                    </div>
            </div>
        </main>
    </div>

    <jsp:include page="../common/footer.jsp"/>
</div>

</body>
</html>