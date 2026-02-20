<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Crepic - 회원 탈퇴</title>
<link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>
    /* --- Reset & Base --- */
    body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; color: #333; }
    * { box-sizing: border-box; }
    a { text-decoration: none; color: inherit; }
    ul { list-style: none; padding: 0; margin: 0; }
    p, h1, h2, h3 { margin: 0; }

    /* --- Layout Wrapper --- */
    .main-wrapper {
        display: flex;
        width: 100%;
        min-height: calc(100vh - 200px);
        border-top: 1px solid #eee;
    }

    /* --- Right Content Area --- */
    .content-body {
        flex-grow: 1;
        background-color: #F7F7F7; /* 배경색 */
        padding: 60px;
        display: flex;
        justify-content: center;
        align-items: flex-start; /* 상단 정렬 기준 */
    }

    /* --- White Card (중앙 박스) --- */
    .white-card {
        background: #fff;
        width: 100%;
        max-width: 800px;
        border-radius: 12px;
        padding: 80px 100px;
        box-shadow: 0 2px 8px rgba(0,0,0,0.02);
        display: flex;
        flex-direction: column;
        align-items: flex-start;
        
        /* [수정] 박스를 아래로 내리기 위해 상단 여백 추가 */
        margin-top: 80px; 
    }

    /* 타이틀 영역 */
    .page-title {
        font-size: 24px;
        font-weight: 700;
        margin-bottom: 10px;
        color: #222;
    }

    .page-desc {
        font-size: 14px;
        color: #666;
        margin-bottom: 40px;
        line-height: 1.5;
    }

    /* 폼 영역 */
    .withdraw-form {
        width: 100%;
    }

    .form-group {
        margin-bottom: 30px;
    }

    .input-label {
        font-size: 14px;
        font-weight: 700;
        color: #333;
        margin-bottom: 10px;
        display: block;
    }

    /* 텍스트 영역 (Textarea) */
    .form-textarea {
        width: 100%;
        height: 150px;
        padding: 15px;
        border: 1px solid #e0e0e0;
        border-radius: 4px;
        font-size: 14px;
        resize: none;
        outline: none;
        transition: border-color 0.2s;
        font-family: 'Noto Sans KR', sans-serif;
    }
    .form-textarea:focus { border-color: #3b82f6; }
    .form-textarea::placeholder { color: #bbb; }

    /* 탈퇴 버튼 (붉은색) */
    .btn-withdraw {
        width: 100%;
        height: 50px;
        background-color: #dc2626;
        border: none;
        color: #fff;
        font-size: 15px;
        font-weight: 600;
        border-radius: 4px;
        cursor: pointer;
        transition: background-color 0.2s;
    }
    .btn-withdraw:hover {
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
            
            <div class="white-card">
                <h2 class="page-title">회원 탈퇴</h2>
                <p class="page-desc">
                    계정을 삭제하시려면 탈퇴 사유를 입력해주세요. 회원 탈퇴는 되돌릴 수 없습니다.
                </p>

                <form action="withdraw_confirm.jsp" method="post" class="withdraw-form">
                    
                    <div class="form-group">
                        <label class="input-label">탈퇴 사유 (선택 사항)</label>
                        <textarea name="withdrawalReason" class="form-textarea" placeholder="탈퇴 사유를 자세히 입력해주세요."></textarea>
                    </div>

                    <button type="submit" class="btn-withdraw">회원 탈퇴</button>

                </form>
            </div>

        </main>

    </div>

    <jsp:include page="/common/footer.jsp" />

</body>
</html>