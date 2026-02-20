<%@page import="java.nio.file.StandardCopyOption"%>
<%@page import="java.nio.file.Files"%>
<%@page import="service.ImageService"%>
<%@page import="dto.ImageDTO"%>
<%@page import="java.io.File"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    // 1. 경로 설정
    String rootPath = request.getServletContext().getRealPath("/"); 
    String uploadPath = rootPath + "upload"; 
    
    File uploadDir = new File(uploadPath);
    if(!uploadDir.exists()) uploadDir.mkdirs();

    int maxSize = 100 * 1024 * 1024; 
    String encoding = "UTF-8";

    try {
        MultipartRequest multi = new MultipartRequest(request, uploadPath, maxSize, encoding, new DefaultFileRenamePolicy());

        // 2. 파라미터 수집
        String productName = multi.getParameter("productName");
        String categoryIdStr = multi.getParameter("category");
        String categoryFolder = multi.getParameter("category_folder"); 
        String priceStr = multi.getParameter("price");
        String summary = multi.getParameter("summary");
        String extension = multi.getParameter("extension");
        String displayStatus = multi.getParameter("displayStatus");
        
       

        if (categoryFolder == null || categoryFolder.isEmpty()) {
            categoryFolder = "etc"; 
        }

        // 3. 메인 이미지 처리
        String mainFileName = multi.getFilesystemName("uploadFile"); 
        String dbMainUrl = "";
        long fileSize = 0;

        if (mainFileName != null) {
            String mainRelativePath = "upload/images/" + categoryFolder;
            File mainDir = new File(rootPath + mainRelativePath);
            if(!mainDir.exists()) mainDir.mkdirs();

            File tempMain = multi.getFile("uploadFile");
            File targetMain = new File(mainDir, mainFileName);
            
            fileSize = tempMain.length(); 
            Files.move(tempMain.toPath(), targetMain.toPath(), StandardCopyOption.REPLACE_EXISTING);
            dbMainUrl = "/" + mainRelativePath + "/" + mainFileName;
        }

        // 4. 썸네일 이미지 처리
        String thumbFileName = multi.getFilesystemName("thumbFile");
        String dbThumbUrl = "";
        
        if (thumbFileName != null) {
            String thumbRelativePath = "upload/thumbnails/" + categoryFolder;
            File thumbDir = new File(rootPath + thumbRelativePath);
            if(!thumbDir.exists()) thumbDir.mkdirs();

            File tempThumb = multi.getFile("thumbFile");
            File targetThumb = new File(thumbDir, thumbFileName);
            
            Files.move(tempThumb.toPath(), targetThumb.toPath(), StandardCopyOption.REPLACE_EXISTING);
            dbThumbUrl = "/" + thumbRelativePath + "/" + thumbFileName;
        }

        // 5. 유효성 검사 및 DTO 세팅
        if (productName == null || dbMainUrl.isEmpty()) {
            out.println("<script>alert('상품명 또는 메인 이미지가 누락되었습니다.'); history.back();</script>");
            return;
        }

        ImageDTO iDTO = new ImageDTO();
        iDTO.setTitle(productName);
        iDTO.setFileUrl(dbMainUrl);      
        iDTO.setThumbnailUrl(dbThumbUrl); 
        iDTO.setCategoryId(Integer.parseInt(categoryIdStr));
        
        
        int price = 0;
        if(priceStr != null && !priceStr.isEmpty()) {
            price = Integer.parseInt(priceStr.replaceAll("[^0-9]", ""));
        }
        iDTO.setPrice(price);
        iDTO.setSummary(summary);
        iDTO.setExtension(extension);
        iDTO.setOnSale(displayStatus);
        iDTO.setFileSize((int)fileSize); 
        iDTO.setViews(0);
        
        // [추가] 팝업에서 부모창 hidden 필드(keywords)를 거쳐 넘어온 키워드 받기
        String keywords = multi.getParameter("keywords"); 
        if (keywords != null && !keywords.trim().isEmpty()) {
            // 콤마로 쪼개서 리스트로 변환 (java.util.Arrays 필요)
            iDTO.setKeywords(java.util.Arrays.asList(keywords.split(",")));
        } else {
            // 키워드가 없을 경우 빈 리스트 또는 null 처리 (DAO 설정에 따라 선택)
            iDTO.setKeywords(new java.util.ArrayList<String>()); 
        }

        // 6. DB 저장
        ImageService is = ImageService.getInstance();
        boolean flag = is.addProduct(iDTO);

        if(flag) {
            out.println("<script>alert('상품이 성공적으로 등록되었습니다.'); location.href='product_main.jsp';</script>");
        } else {
            out.println("<script>alert('데이터베이스 저장에 실패했습니다.'); history.back();</script>");
        }

    } catch (Exception e) {
        e.printStackTrace();
        out.println("<script>alert('오류 발생: " + e.getMessage() + "'); history.back();</script>");
    }
%>