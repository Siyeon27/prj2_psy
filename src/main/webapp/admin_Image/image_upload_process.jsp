<%@page import="java.util.Arrays"%>
<%@page import="java.util.List"%>
<%@page import="service.ImageService"%>
<%@page import="dto.ImageDTO"%>
<%@page import="java.nio.file.StandardCopyOption"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.io.File"%>
<%@page import="org.json.simple.JSONObject"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@ page language="java"
    contentType="application/json; charset=UTF-8"
    pageEncoding="UTF-8"
    trimDirectiveWhitespaces="true"%>

<%
    JSONObject json = new JSONObject();

    try {
        // 1. 경로 설정
        String rootPath = request.getServletContext().getRealPath("/");
        String tempUploadPath = rootPath + "upload";
        
        File tempDir = new File(tempUploadPath);
        if (!tempDir.exists()) tempDir.mkdirs();

        // 2. 파일 업로드 실행
        int maxSize = 100 * 1024 * 1024; 
        MultipartRequest multi = new MultipartRequest(request, tempUploadPath, maxSize, "UTF-8", new DefaultFileRenamePolicy());

        // 3. 파라미터 수집
        String folderName = multi.getParameter("category_folder");
        if (folderName == null || folderName.isEmpty()) folderName = "picture";

        String fileName = multi.getFilesystemName("uploadFile");
        String keywordsStr = multi.getParameter("keywords"); // "사과,포도,바나나"

        if (fileName == null) {
            json.put("result", "error");
            json.put("message", "파일이 업로드되지 않았습니다.");
        } else {
            // 4. 최종 폴더로 파일 이동
            String webPath = "/upload/images/" + folderName + "/" + fileName;
            String finalMainPath = rootPath + "upload" + File.separator + "images" + File.separator + folderName;
            File finalDir = new File(finalMainPath);
            if (!finalDir.exists()) finalDir.mkdirs();

            File sourceFile = multi.getFile("uploadFile");
            File targetFile = new File(finalDir, fileName);
            Files.move(sourceFile.toPath(), targetFile.toPath(), StandardCopyOption.REPLACE_EXISTING);

            // ---------------------------------------------------------
            // 5. ImageDTO 세팅 및 Service 호출
            // ---------------------------------------------------------
            ImageDTO iDTO = new ImageDTO();
            iDTO.setFileUrl(webPath);
            iDTO.setFileSize((int)targetFile.length());
            // 필요한 경우 추가 파라미터 세팅 (예: iDTO.setTitle(multi.getParameter("productName"));)
            
            // [중요] 키워드 문자열을 List<String>으로 변환하여 DTO에 주입
            if (keywordsStr != null && !keywordsStr.trim().isEmpty()) {
                String[] kwArr = keywordsStr.split(",");
                List<String> kwList = Arrays.asList(kwArr);
                iDTO.setKeywords(kwList); // ImageDTO의 List<String> 필드에 저장
            }

            // ImageService의 완성된 메서드 호출
            ImageService service = ImageService.getInstance();
            // registerImageWithKeywords 내부에서 insertProduct와 insertKeywords를 순서대로 호출함
            boolean success = service.registerImageWithKeywords(iDTO, iDTO.getKeywords());

            if (success) {
                json.put("result", "success");
                json.put("url", webPath);
                // iDTO가 업데이트 되었다면 생성된 ID도 포함 가능
                json.put("message", "이미지와 키워드가 성공적으로 저장되었습니다.");
            } else {
                json.put("result", "error");
                json.put("message", "DB 저장 중 오류가 발생했습니다.");
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
        json.put("result", "error");
        json.put("message", "서버 에러: " + e.getMessage());
    }

    out.print(json.toJSONString());
%>