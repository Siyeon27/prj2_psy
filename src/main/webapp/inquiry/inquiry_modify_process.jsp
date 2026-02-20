<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.InquiryService" %>
<%@ page import="dto.InquiryDTO" %>
<%@ page import="com.oreilly.servlet.MultipartRequest" %>
<%@ page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy" %>
<%@ page import="java.io.File" %>
<%
    request.setCharacterEncoding("UTF-8");
    String ctx = request.getContextPath();
    String userId = (String) session.getAttribute("loginId");

    if (userId == null) {
        out.println("<script>alert('로그인이 필요합니다.'); location.href='../login/login.jsp';</script>");
        return;
    }

    // 파일 저장 경로 (write_process와 동일하게 설정)
    String saveDirectory = "C:/dev/workspace/shopping_prj/src/main/webapp/inquiry_uploads";
    int maxSize = 10 * 1024 * 1024;
    File dir = new File(saveDirectory);
    if (!dir.exists()) dir.mkdirs();

    try {
        MultipartRequest mr = new MultipartRequest(request, saveDirectory, maxSize, "UTF-8", new DefaultFileRenamePolicy());
        
        String inquiryIdStr = mr.getParameter("inquiryId");
        String title = mr.getParameter("title");
        String type = mr.getParameter("type");
        String content = mr.getParameter("content");
        String newFileName = mr.getFilesystemName("file1");
        String originalFileName = mr.getParameter("originalFileName"); // 기존 파일명

        if (title == null || title.trim().isEmpty() || content == null || content.trim().isEmpty()) {
            out.println("<script>alert('제목과 내용을 입력해주세요.'); history.back();</script>");
            return;
        }

        InquiryDTO dto = new InquiryDTO();
        dto.setInquiryId(Integer.parseInt(inquiryIdStr));
        dto.setUserId(userId);
        dto.setTitle(title);
        dto.setType(type);
        dto.setContent(content);
        
        // 새 파일이 있으면 DTO에 설정 (없으면 null -> Service에서 기존 파일 유지 판단 가능하나, 여기선 파일 교체 로직에 따름)
        if (newFileName != null) {
            dto.setFileName(newFileName);
            
            // [선택 사항] 기존 파일 물리적 삭제 (DB 업데이트 성공 여부와 관계없이 덮어쓸 경우)
            // 실제로는 Service의 modifyInquiry 성공 후에 지우는 것이 안전함.
            // 여기서는 Service 로직에 맡김.
            if(originalFileName != null && !originalFileName.isEmpty()) {
                 File oldFile = new File(saveDirectory, originalFileName);
                 if(oldFile.exists()) oldFile.delete();
            }
        }

        InquiryService service = InquiryService.getInstance();
        boolean isSuccess = service.modifyInquiry(dto);

        if (isSuccess) {
%>
            <script>
                alert("수정되었습니다.");
                location.href = "inquiry_detail.jsp?seq=<%= inquiryIdStr %>";
            </script>
<%
        } else {
%>
            <script>
                alert("수정에 실패했습니다.");
                history.back();
            </script>
<%
        }
    } catch (Exception e) {
        e.printStackTrace();
%>
        <script>alert("처리 중 오류가 발생했습니다."); history.back();</script>
<%
    }
%>