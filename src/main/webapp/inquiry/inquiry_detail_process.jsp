<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.InquiryService" %>
<%@ page import="dto.InquiryDTO" %>
<%@ page import="java.io.File" %>
<%
    // 1. [보안] 로그인 체크
    String userId = (String) session.getAttribute("loginId");
    if (userId == null) {
        out.println("<script>alert('로그인이 필요합니다.'); location.href='../login/login.jsp';</script>");
        return;
    }

    // 2. 파라미터 확인
    String seqParam = request.getParameter("seq");
    if (seqParam == null || seqParam.isEmpty()) {
        out.println("<script>history.back();</script>");
        return;
    }
    int inquiryId = Integer.parseInt(seqParam);

    // 3. 서비스 준비
    InquiryService service = InquiryService.getInstance();
    
    // 4. [중요] 삭제 전, 파일명을 알기 위해 상세 정보를 먼저 조회
    InquiryDTO dto = service.getInquiryDetail(inquiryId);
    
    // 유효성 검사 (존재 여부, 본인 확인)
    if (dto == null) {
        out.println("<script>alert('존재하지 않는 글입니다.'); history.back();</script>");
        return;
    }
    if (!userId.equals(dto.getUserId())) {
        out.println("<script>alert('본인의 글만 삭제할 수 있습니다.'); history.back();</script>");
        return;
    }
    if (dto.getAnswerContent() != null) {
        out.println("<script>alert('답변이 완료된 글은 삭제할 수 없습니다.'); history.back();</script>");
        return;
    }

    // 5. DB 데이터 삭제 시도
    boolean isDeleted = service.deleteInquiry(inquiryId);

    if (isDeleted) {
        // 6. [파일 삭제] DB 삭제 성공 시, 실제 업로드된 파일도 삭제
        String fileName = dto.getFileName();
        
        if (fileName != null && !fileName.isEmpty()) {
            String saveDirectory = application.getRealPath("/inquiry_uploads"); 
            
            // [개발용 절대 경로] 배포 시 위의 경로를 사용해야 함.
            //String saveDirectory = "C:\\dev\\workspace\\shopping_prj\\src\\main\\webapp\\inquiry_uploads";
            
            File file = new File(saveDirectory, fileName);
            if (file.exists()) {
                file.delete(); // 파일 삭제
            }
        }
%>
        <script>
            alert("삭제되었습니다.");
            location.href = "my_inquiry.jsp";
        </script>
<%
    } else {
%>
        <script>
            alert("삭제에 실패했습니다.");
            history.back();
        </script>
<%
    }
%>