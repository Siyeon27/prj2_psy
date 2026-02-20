<%@page import="service.WithdrawalService"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.List"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
	/* ==================================================================
	[보안: 관리자 세션 체크]
	- 세션이 없으면 login 폴더의 admin_login.jsp로 이동
	================================================================== */
	if (session.getAttribute("adminId") == null) {
%>
	 <script>
	     alert("관리자 로그인이 필요한 페이지입니다.");
	     // 현재 폴더(admin_member)에서 상위(..)로 나간 후 login 폴더로 진입
	     location.href = "../login/admin_login.jsp"; 
	 </script>
<%
	 return; // 이후 로직 실행 중단
	}
%>

<%
	// 1. Service에 전달할 맵 생성
	HashMap<String, Object> input = new HashMap<String, Object>();
	
	/* [수정 중요] 
	 Ajax에서 data: { user_id: ..., startdate: ..., enddate: ... } 로 보냈으므로
	 request.getParameter("user_id") 로 받아야 합니다.
	*/
	
	// 2. 아이디 검색어 수신
	String userId = request.getParameter("user_id");
	
	// 값이 존재할 경우 맵에 추가 (Service가 "user_id"라는 키를 찾음)
	if(userId != null){
		input.put("user_id", userId);
	}

	// 3. 날짜 검색어 수신
	String startdateStr = request.getParameter("startdate");
	String enddateStr = request.getParameter("enddate");
	
	if(startdateStr != null && enddateStr != null){
		input.put("startdate", startdateStr);
		input.put("enddate", enddateStr);
	}
	
	// 4. 서비스 호출 및 JSON 결과 출력
	WithdrawalService ws = new WithdrawalService();
	
	// 브라우저에게 응답 형식이 JSON임을 알림 (선택사항이나 권장)
	response.setContentType("application/json; charset=UTF-8"); 
	
	out.print(ws.searchWithdrawals(input));
%>