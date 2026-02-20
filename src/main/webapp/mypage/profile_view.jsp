<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.io.File" %>
<%@ page import="java.io.FileInputStream" %>
<%@ page import="java.io.OutputStream" %>
<%
    // 1. 보고 싶은 파일 이름 받기
    String fileName = request.getParameter("name");
    
    if (fileName == null || fileName.trim().isEmpty()) {
        return;
    }

    // 2. [중요] 아까 설정했던 "내 컴퓨터 실제 저장 경로"를 똑같이 적으세요.
    String localPath = "C:/dev/workspace/shopping_prj/src/main/webapp/profileimage";
    
    File file = new File(localPath, fileName);

    // 3. 파일이 존재하면 이미지 데이터를 스트림으로 전송
    if (file.exists()) {
        // 브라우저에게 "이건 HTML이 아니라 JPEG 이미지야"라고 알려줌
        response.setContentType("image/jpeg");
        
        FileInputStream fis = null;
        OutputStream os = null;
        
        try {
            fis = new FileInputStream(file);
            os = response.getOutputStream();
            
            byte[] buffer = new byte[1024];
            int count = 0;
            while ((count = fis.read(buffer)) != -1) {
                os.write(buffer, 0, count);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (fis != null) try { fis.close(); } catch(Exception e) {}
            if (os != null) try { os.close(); } catch(Exception e) {}
        }
        
        // jsp 에서는 outputstream 사용 후 아래 로직 필수 (에러 방지)
        out.clear();
        out = pageContext.pushBody();
    }
%>