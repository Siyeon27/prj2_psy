<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="service.InquiryService" %>
<%@ page import="dto.InquiryDTO" %>
<%@ page import="com.oreilly.servlet.MultipartRequest" %>
<%@ page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy" %>
<%@ page import="java.io.File" %>
<%@ page import="java.sql.SQLException" %>
<%
    request.setCharacterEncoding("UTF-8");
    String ctx = request.getContextPath();
    
    // 1. [보안] 로그인 체크
    // (로그인 시 세션에 저장한 키가 "loginId"인지 "userId"인지 확인하여 일치시켜주세요)
    String userId = (String) session.getAttribute("loginId"); 
    
    if (userId == null) {
        out.println("<script>");
        out.println("alert('로그인이 필요한 서비스입니다.');");
        out.println("location.href='" + ctx + "/login/login.jsp';");
        out.println("</script>");
        return;
    }

    // 2. 파일 업로드 설정
    // 저장 경로: webapp/inquiry_uploads 폴더
    String saveDirectory = application.getRealPath("/inquiry_uploads");
    //String saveDirectory = "C:/dev/workspace/shopping_prj/src/main/webapp/inquiry_uploads";
    int maxSize = 10 * 1024 * 1024; // 최대 업로드 크기: 10MB
    String encoding = "UTF-8";
    
    // 폴더가 없으면 자동 생성
    File dir = new File(saveDirectory);
    if (!dir.exists()) {
        dir.mkdirs();
    }

    try {
        // 3. MultipartRequest 생성 (이 시점에 파일 업로드 수행됨)
        // DefaultFileRenamePolicy: 중복 파일명 발생 시 자동으로 숫자 붙임 (ex: file1.jpg, file2.jpg)
        MultipartRequest mr = new MultipartRequest(request, saveDirectory, maxSize, encoding, new DefaultFileRenamePolicy());

        // 4. 파라미터 받기 (request가 아닌 mr 객체 사용)
        String title = mr.getParameter("title");
        String type = mr.getParameter("type");
        String content = mr.getParameter("content");
        String imgIdStr = mr.getParameter("imageId");
        
        // 업로드된 파일의 '저장된 이름' 가져오기 (form의 input name="file1")
        String filesystemName = mr.getFilesystemName("file1");

        // 5. 유효성 검사 (제목, 내용 필수)
        if (title == null || title.trim().isEmpty() || content == null || content.trim().isEmpty()) {
            // 실패 시 업로드된 파일이 있다면 삭제하는 로직을 추가할 수도 있음
            if (filesystemName != null) {
                File failedFile = new File(saveDirectory, filesystemName);
                if (failedFile.exists()) failedFile.delete();
            }
            out.println("<script>alert('제목과 내용을 모두 입력해주세요.'); history.back();</script>");
            return;
        }

        // 이미지 ID 파싱 (없으면 0)
        int imageId = 0;
        if(imgIdStr != null && !imgIdStr.isEmpty()) {
            try { 
                imageId = Integer.parseInt(imgIdStr); 
            } catch(NumberFormatException e) {
                imageId = 0;
            }
        }
        
        // 6. DTO 생성 및 값 설정
        InquiryDTO dto = new InquiryDTO();
        dto.setUserId(userId);      // 세션 ID 사용
        dto.setImageId(imageId);    // 관련 이미지 ID
        dto.setTitle(title);
        dto.setType(type);
        dto.setContent(content);
        
        // 첨부파일이 있는 경우에만 설정
        if (filesystemName != null) {
            dto.setFileName(filesystemName);
        }
        
        // 7. Service 호출 (DB 저장)
        InquiryService service = InquiryService.getInstance();
        boolean isSuccess = service.registerInquiry(dto);
        
        // 8. 결과 처리
        if (isSuccess) {
%>
            <script>
                alert("문의가 정상적으로 등록되었습니다.");
                location.href = "my_inquiry.jsp"; // 목록 페이지로 이동
            </script>
<%
        } else {
            // DB 저장 실패 시 업로드된 파일 삭제 (쓰레기 파일 방지)
            if (filesystemName != null) {
                File failedFile = new File(saveDirectory, filesystemName);
                if (failedFile.exists()) failedFile.delete();
            }
%>
            <script>
                alert("문의 등록에 실패했습니다. 잠시 후 다시 시도해주세요.");
                history.back();
            </script>
<%
        }

    } catch (Exception e) {
        e.printStackTrace();
        // 파일 용량 초과 등 예외 발생 시 처리
%>
        <script>
            alert("파일 업로드 중 오류가 발생했습니다.\\n(파일 크기는 10MB를 넘을 수 없습니다.)");
            history.back();
        </script>
<%
    }
%>