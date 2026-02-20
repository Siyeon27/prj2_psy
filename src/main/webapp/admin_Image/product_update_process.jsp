<%@page import="service.ImageService"%>
<%@page import="dto.ImageDTO"%>
<%@page import="java.io.File"%>
<%@page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy"%>
<%@page import="com.oreilly.servlet.MultipartRequest"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    String uploadRoot = request.getServletContext().getRealPath("/upload");
    int maxSize = 100 * 1024 * 1024;
    
    try {
        MultipartRequest multi = new MultipartRequest(request, uploadRoot, maxSize, "UTF-8", new DefaultFileRenamePolicy());

        // 1. 기존 데이터 로드
        String idParam = multi.getParameter("image_ID");
        if (idParam == null) {
            out.println("<script>alert('상품 ID가 누락되었습니다.'); history.back();</script>");
            return;
        }
        int imageId = Integer.parseInt(idParam);
        ImageService is = ImageService.getInstance();
        ImageDTO iDTO = is.getProductDetailById(imageId);

        if (iDTO == null) {
            out.println("<script>alert('상품 정보를 찾을 수 없습니다.'); history.back();</script>");
            return;
        }

        // 2. 텍스트 데이터 업데이트
        iDTO.setTitle(multi.getParameter("title"));
        iDTO.setSummary(multi.getParameter("summary"));
        iDTO.setPrice(Integer.parseInt(multi.getParameter("price").replace(",", "")));
        iDTO.setExtension(multi.getParameter("extension"));
        iDTO.setOnSale(multi.getParameter("displayStatus"));
        
        int categoryId = Integer.parseInt(multi.getParameter("category_ID"));
        iDTO.setCategoryId(categoryId);
        
        String folderName = multi.getParameter("category_folder"); 
        if (folderName == null || folderName.isEmpty()) {
            // 전달받은 folderName이 없을 경우 기존 로직 수행
            if(categoryId == 1) folderName = "picture";
            else if(categoryId == 2) folderName = "template";
            else if(categoryId == 3) folderName = "illust";
            else if(categoryId == 4) folderName = "3d";
            else if(categoryId == 5) folderName = "icon";
            else folderName = "etc"; // 새로 추가된 카테고리 대비 기본값
        }

        // 3. 썸네일 처리
        String thumbFileName = multi.getFilesystemName("thumbFile");
        if (thumbFileName != null) {
            String thumbPhysPath = uploadRoot + File.separator + "thumbnails" + File.separator + folderName;
            File thumbDir = new File(thumbPhysPath);
            if (!thumbDir.exists()) thumbDir.mkdirs();

            String extension_part = thumbFileName.substring(thumbFileName.lastIndexOf("."));
            String name_part = thumbFileName.substring(0, thumbFileName.lastIndexOf("."));
            String newFileName = name_part + "_" + System.currentTimeMillis() + extension_part;

            File oldFile = new File(uploadRoot + File.separator + thumbFileName);
            File newFile = new File(thumbPhysPath + File.separator + newFileName);

            if (oldFile.renameTo(newFile)) {
                iDTO.setThumbnailUrl("/upload/thumbnails/" + folderName + "/" + newFileName);
            }
        }

     // 4. 메인 이미지 처리 (사용자 요청 사항: 상세 경로 형식으로 강제 변환)
        String mainUrl = multi.getParameter("mainUrl");

        if (mainUrl != null && !mainUrl.trim().isEmpty()) {
            // 파일명만 추출 (경로가 포함되어 있더라도 마지막 슬래시 뒤의 파일명만 가져옴)
            String fileName = mainUrl.substring(mainUrl.lastIndexOf("/") + 1);
            
            // DB에 저장될 최종 경로 조립: /upload/images/카테고리폴더/파일명
            String finalDbPath = "/upload/images/" + folderName + "/" + fileName;
            
            iDTO.setFileUrl(finalDbPath);
            System.out.println("DB 저장 예정 경로: " + finalDbPath); // 서버 콘솔 확인용
        }

        // 5. DB 업데이트
        boolean flag = is.updateProduct(iDTO);

        if (flag) {
            out.println("<script>alert('성공적으로 수정되었습니다.'); location.href='product_main.jsp';</script>");
        } else {
            out.println("<script>alert('수정 실패'); history.back();</script>");
        }

    } catch (Exception e) {
        e.printStackTrace();
        out.println("<script>alert('오류 발생: " + e.getMessage() + "'); history.back();</script>");
    }
%>