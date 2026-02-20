<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.FindService" %>
<%
    request.setCharacterEncoding("UTF-8");
    
    String userId = request.getParameter("userId");
    String newPw = request.getParameter("newPw");
    
    FindService service = new FindService();
    int result = service.changePassword(userId, newPw);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</head>
<body>
    <script>
        const result = <%= result %>;
        const contextPath = "<%= request.getContextPath() %>";

        if (result === 1) {
            <% 
                // ★ 핵심 수정: 비밀번호 변경 성공 시, 세션을 만료시켜 로그아웃 처리
                if(result == 1) {
                    session.invalidate(); 
                }
            %>
            
            Swal.fire({
                icon: 'success',
                title: '변경 완료!',
                text: '비밀번호가 변경되었습니다. 다시 로그인해주세요.',
                confirmButtonText: '로그인 페이지로',
                confirmButtonColor: '#3085d6',
                allowOutsideClick: false
            }).then((result) => {
                if (result.isConfirmed) {
                    // 이제 세션이 없으므로 로그인 페이지가 정상적으로 뜰 것입니다.
                    location.href = contextPath + "/login/login.jsp";
                }
            });

        } else if (result === -2) {
            // ... (나머지 로직 동일)
             Swal.fire({
                icon: 'warning',
                title: '변경 불가',
                text: '현재 사용 중인 비밀번호와 동일합니다.\n새로운 비밀번호를 입력해 주세요.',
                confirmButtonText: '다시 입력하기',
                confirmButtonColor: '#f39c12'
            }).then(() => {
                history.back();
            });
            
        } else if (result === -1) {
            // ...
             Swal.fire({
                icon: 'error',
                title: '보안 규칙 위반',
                html: '비밀번호 규칙에 맞지 않습니다.<br>(영문/숫자/특수문자 2가지 이상 조합, 10~16자)',
                confirmButtonText: '확인',
                confirmButtonColor: '#d33'
            }).then(() => {
                history.back();
            });
            
        } else {
            // ...
             Swal.fire({
                icon: 'error',
                title: '오류 발생',
                text: '비밀번호 변경에 실패했습니다. 관리자에게 문의하세요.',
                confirmButtonText: '돌아가기'
            }).then(() => {
                history.back();
            });
        }
    </script>
</body>
</html>