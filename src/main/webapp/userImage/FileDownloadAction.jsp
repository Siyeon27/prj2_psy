<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.io.*, java.net.*, service.DownloadService" %>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 세션에서 아이디 확인 및 파라미터 받기
    String userId = (String) session.getAttribute("loginId");
    String downloadIdStr = request.getParameter("downloadId");

    if (userId == null || downloadIdStr == null) {
        out.println("<script>alert('잘못된 접근입니다.'); history.back();</script>");
        return;
    }

    int downloadId = Integer.parseInt(downloadIdStr);
    DownloadService dService = new DownloadService();
    
    // 2. DB에서 저장된 FILE_URL 가져오기
    String fileUrl = dService.getFileUrl(userId, downloadId);

    if (fileUrl == null) {
        out.println("<script>alert('다운로드 권한이 없거나 기간이 만료되었습니다.'); history.back();</script>");
        return;
    }

    // 3. 이클립스 서버 실제 경로 찾기 
    String savePath = application.getRealPath(fileUrl);
    File file = new File(savePath);

    if (!file.exists()) {
        System.out.println("[파일 미검출] 확인 경로: " + savePath);
        out.println("<script>alert('서버에 실제 파일이 존재하지 않습니다.'); history.back();</script>");
        return;
    }
    
    // ==========================================================
    // ★★★ [핵심 수정] JSP 출력 스트림 초기화 (파일 깨짐 방지) ★★★
    // ==========================================================
    out.clear(); 
    out = pageContext.pushBody(); 
    response.reset(); // 응답 헤더 초기화

    // 4. 브라우저에 다운로드 지시
    // 파일명 인코딩 (한글 깨짐 방지 강화)
    String originalName = file.getName();
    String userAgent = request.getHeader("User-Agent");
    String downloadName = "";
    
    if (userAgent.indexOf("MSIE") > -1 || userAgent.indexOf("Trident") > -1) {
        downloadName = URLEncoder.encode(originalName, "UTF-8").replaceAll("\\+", "%20");
    } else {
        downloadName = new String(originalName.getBytes("UTF-8"), "ISO-8859-1");
    }

    response.setContentType("application/octet-stream");
    response.setHeader("Content-Disposition", "attachment; filename=\"" + downloadName + "\"");
    response.setHeader("Content-Length", String.valueOf(file.length()));

    // 5. 파일을 바이트 단위로 읽어서 클라이언트로 전송 
    BufferedInputStream bis = null;
    BufferedOutputStream bos = null;

    try {
        bis = new BufferedInputStream(new FileInputStream(file));
        bos = new BufferedOutputStream(response.getOutputStream());
        
        byte[] buffer = new byte[8192];
        int readCount;
        while ((readCount = bis.read(buffer)) != -1) {
            bos.write(buffer, 0, readCount);
        }
        bos.flush();
    } catch (Exception e) {
        // 다운로드 도중 취소하거나 에러 발생 시 콘솔에만 로그 남김 (이미 스트림이 열려서 script alert 불가능)
        System.out.println("[다운로드 에러] " + e.getMessage());
    } finally {
        if (bos != null) try { bos.close(); } catch (Exception e) {}
        if (bis != null) try { bis.close(); } catch (Exception e) {}
    }
%>