<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="dto.MemberDTO" %>
<%@ page import="service.MemberService" %>
<%@ page import="com.oreilly.servlet.MultipartRequest" %>
<%@ page import="com.oreilly.servlet.multipart.DefaultFileRenamePolicy" %>
<%@ page import="java.io.File" %>
<%@ page import="java.util.Base64" %>
<%@ page import="java.io.FileOutputStream" %>
<%
    String ctx = request.getContextPath();
    String loginId = (String) session.getAttribute("loginId");

    // 1. 로그인 체크
    if (loginId == null) {
%>
        <script>
            alert("로그인이 필요한 페이지입니다.");
            location.href = "<%=ctx%>/login/login.jsp";
        </script>
<%
        return;
    }

    // ★★★ [수정됨] 2. 비밀번호 인증 시간 체크 (2분 제한) ★★★
    Long authTime = (Long) session.getAttribute("myInfoAuthTime");
    long currentTime = System.currentTimeMillis();
    
    // 인증 기록이 없거나, 2분(120,000ms)이 지났으면 다시 비밀번호 확인 페이지로
    if (authTime == null || (currentTime - authTime) > (2 * 60 * 1000)) {
        
        // 시간 초과된 세션값 삭제
        session.removeAttribute("myInfoAuthTime");
        
        response.sendRedirect("password_confirm.jsp");
        return;
    }
    
    // (선택) 페이지를 계속 쓰고 있으면 시간을 연장해주고 싶다면 아래 주석 해제
    // session.setAttribute("myInfoAuthTime", currentTime);
    
    // -----------------------------------------------------------

    MemberService service = MemberService.getInstance();
    
    // ==========================================
    // [POST 요청 처리] 이하 로직 기존과 동일
    // ==========================================
    String contentType = request.getContentType();
    if (contentType != null && contentType.toLowerCase().startsWith("multipart/")) {
        try {
            String localPath = "C:/dev/workspace/shopping_prj/src/main/webapp/profileimage";
            File saveDir = new File(localPath);
            if (!saveDir.exists()) saveDir.mkdirs(); 
            
            int sizeLimit = 10 * 1024 * 1024;
            MultipartRequest multi = new MultipartRequest(request, saveDir.getAbsolutePath(), sizeLimit, "UTF-8", new DefaultFileRenamePolicy());
            
            String userName = multi.getParameter("userName");
            String p1 = multi.getParameter("phone1");
            String p2 = multi.getParameter("phone2");
            String p3 = multi.getParameter("phone3");
            String isDeleteImage = multi.getParameter("isDeleteImage");

            String phone = "";
            if(p1 != null && p2 != null && p3 != null && !p1.isEmpty()) {
                phone = p1 + "-" + p2 + "-" + p3;
            }
            
            if (!phone.isEmpty()) {
                MemberDTO currentMe = service.getMemberInfo(loginId);
                String myCurrentPhone = (currentMe != null) ? currentMe.getPhone() : "";

                if (!phone.equals(myCurrentPhone)) {
                    boolean isDuplicate = service.isPhoneDuplicate(loginId, phone);
                    if (isDuplicate) {
%>
                        <script>
                            alert("이미 사용 중인 전화번호입니다.\n다른 번호로 시도해 주세요.");
                            history.back();
                        </script>
<%
                        return;
                    }
                }
            }

            String croppedImageData = multi.getParameter("croppedImage");
            String originalFileName = multi.getFilesystemName("profileImage");
            String finalFileName = null;
            boolean shouldDelete = "true".equals(isDeleteImage);

            if (croppedImageData != null && !croppedImageData.isEmpty() && croppedImageData.startsWith("data:image")) {
                String base64Image = croppedImageData.split(",")[1];
                byte[] imageBytes = Base64.getDecoder().decode(base64Image);
                finalFileName = loginId + "_" + System.currentTimeMillis() + ".jpg";
                File file = new File(saveDir, finalFileName);
                FileOutputStream fos = new FileOutputStream(file);
                fos.write(imageBytes);
                fos.flush();
                fos.close();
                if (originalFileName != null) {
                    File rawFile = new File(saveDir, originalFileName);
                    if (rawFile.exists()) rawFile.delete(); 
                }
            } else if (originalFileName != null) {
                finalFileName = originalFileName;
            }

            MemberDTO updateDto = new MemberDTO();
            updateDto.setUserId(loginId);
            updateDto.setName(userName);
            updateDto.setPhone(phone);
            
            boolean isUpdated = service.updateMemberInfo(updateDto);
            
            if (shouldDelete) {
                MemberDTO oldInfo = service.getMemberInfo(loginId);
                if (oldInfo != null && oldInfo.getProfileImage() != null) {
                    File oldFile = new File(saveDir, oldInfo.getProfileImage());
                    if (oldFile.exists()) oldFile.delete();
                }
                service.updateProfileImage(loginId, null);
            } else if (finalFileName != null) {
                service.updateProfileImage(loginId, finalFileName);
            }

            if (isUpdated) {
%>
                <script>
                    alert("회원 정보가 수정되었습니다.");
                    location.href = "my_info.jsp";
                </script>
<%
                return;
            } else {
%>
                <script>alert("정보 수정에 실패했습니다."); history.back();</script>
<%
                return;
            }
        } catch (Exception e) {
            e.printStackTrace();
%>
            <script>alert("오류 발생: <%=e.getMessage()%>"); history.back();</script>
<%
            return;
        }
    }

    MemberDTO myInfoMember = service.getMemberInfo(loginId);
    if (myInfoMember == null) {
%>
    <script>alert("회원 정보를 불러올 수 없습니다."); location.href = "<%=ctx%>/login/logout.jsp";</script>
<%
        return;
    }

    String userName = myInfoMember.getName();
    String userId = myInfoMember.getUserId();
    String userEmail = (myInfoMember.getEmail() != null) ? myInfoMember.getEmail() : "";
    String profileImg = myInfoMember.getProfileImage();
    
    String ph1 = "", ph2 = "", ph3 = "";
    String phoneStr = myInfoMember.getPhone();
    if (phoneStr != null && phoneStr.contains("-")) {
        String[] parts = phoneStr.split("-");
        if (parts.length >= 1) ph1 = parts[0];
        if (parts.length >= 2) ph2 = parts[1];
        if (parts.length >= 3) ph3 = parts[2];
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Crepic - 내 정보 관리</title>
    <link rel="shortcut icon" href="<%= request.getContextPath() %>/common/images/favicon.ico">
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body { margin: 0; padding: 0; font-family: 'Noto Sans KR', sans-serif; color: #333; }
        * { box-sizing: border-box; }
        a { text-decoration: none; color: inherit; }
        button { cursor: pointer; border: none; background: none; font-family: inherit; }
        .main-wrapper { display: flex; width: 100%; min-height: 100vh; border-top: 1px solid #eee; }
        .content-body { flex-grow: 1; background-color: #eee; padding: 60px 20px; display: flex; flex-direction: column; align-items: center; position: relative; }
        .page-header-title { font-size: 26px; font-weight: 400; margin-bottom: 40px; color: #333; text-align: center; }
        .info-card { background: #fff; width: 100%; max-width: 700px; border-radius: 10px; padding: 60px 80px; box-shadow: 0 2px 10px rgba(0,0,0,0.05); text-align: center; position: relative; }
        .profile-pic-area { position: relative; width: 100px; height: 100px; margin: 0 auto 50px auto; }
        .profile-circle { width: 100%; height: 100%; border-radius: 50%; background-color: #3b82f6; display: flex; justify-content: center; align-items: center; color: #fff; font-size: 50px; font-weight: 500; overflow: hidden; cursor: pointer; position: relative; }
        .profile-circle img { width: 100%; height: 100%; object-fit: cover; }
        .profile-circle:hover::after { content: '편집'; position: absolute; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.3); display: flex; justify-content: center; align-items: center; font-size: 14px; }
        .btn-del-profile { position: absolute; top: 0; right: -10px; color: #3b82f6; font-size: 14px; background: #fff; border-radius: 50%; width: 20px; height: 20px; display: flex; justify-content: center; align-items: center; box-shadow: 0 1px 3px rgba(0,0,0,0.2); z-index: 10; }
        .form-row { display: flex; align-items: center; margin-bottom: 25px; text-align: left; }
        .form-label { width: 160px; font-size: 15px; font-weight: 700; color: #444; flex-shrink: 0; }
        .required-mark { color: #ff5a5a; margin-right: 2px; }
        .form-value { flex-grow: 1; font-size: 15px; color: #333; display: flex; align-items: center; }
        .input-text { width: 100%; height: 45px; border: 1px solid #ccc; border-radius: 4px; padding: 0 10px; font-size: 15px; }
        .input-text:read-only { background-color: #f8f8f8; color: #666; }
        .input-text:focus { outline: none; border-color: #333; }
        .btn-small-outline { border: 1px solid #3b82f6; color: #3b82f6; background: #fff; padding: 8px 20px; border-radius: 4px; font-size: 13px; font-weight: 500; display: inline-block; width: 100%; text-align: center; height: 45px; line-height: 29px; }
        .btn-small-outline:hover { background: #f0f7ff; }
        .bottom-btn-group { margin-top: 50px; }
        .btn-main { display: block; width: 200px; height: 50px; margin: 10px auto; font-size: 16px; font-weight: 600; border-radius: 4px; background: #fff; border: 1px solid #3b82f6; color: #3b82f6; transition: all 0.2s; }
        .btn-main:hover { background: #3b82f6; color: #fff; }
    </style>
    <script>
        function triggerFileInput() { document.getElementById('profileFile').click(); }
        function openCropPopup(input) {
            if (input.files && input.files[0]) {
                var reader = new FileReader();
                reader.onload = function(e) {
                    sessionStorage.setItem('tempCropImage', e.target.result);
                    window.open('profile_edit_popup.jsp', 'ProfileEdit', 'width=600,height=700,status=no,toolbar=no,scrollbars=no');
                };
                reader.readAsDataURL(input.files[0]);
                document.getElementById('isDeleteImage').value = "false"; 
            }
        }
        function updateProfilePreview(croppedDataUrl) {
            var imgTag = document.querySelector('.profile-circle img');
            var circleDiv = document.querySelector('.profile-circle');
            if (imgTag) { imgTag.src = croppedDataUrl; } 
            else { circleDiv.innerHTML = '<img src="' + croppedDataUrl + '" style="width:100%; height:100%; object-fit:cover; border-radius:50%;">'; }
            document.getElementById('croppedImageInput').value = croppedDataUrl;
            document.getElementById('isDeleteImage').value = "false"; 
        }
        function deleteProfileImage() {
            if(!confirm('프로필 이미지를 삭제하시겠습니까?\n(하단 "수정 하기" 버튼을 눌러야 최종 반영됩니다)')) return;
            var circleDiv = document.querySelector('.profile-circle');
            circleDiv.innerHTML = '<i class="fa-solid fa-user"></i>';
            document.getElementById('croppedImageInput').value = "";
            document.getElementById('profileFile').value = ""; 
            document.getElementById('isDeleteImage').value = "true";
        }
    </script>
</head>
<body>
    <jsp:include page="/common/header.jsp" />
    <div class="main-wrapper">
        <jsp:include page="/common/sidebar.jsp">
            <jsp:param name="activeMenu" value="myInfo" />
        </jsp:include>
        <main class="content-body">
            <h2 class="page-header-title">내 정보 관리</h2>
            <div class="info-card">
                <div class="profile-pic-area">
                    <div class="profile-circle" onclick="triggerFileInput()" title="이미지 변경">
                        <% if (profileImg != null && !profileImg.trim().isEmpty()) { %>
                           <img src="profile_view.jsp?name=<%=profileImg%>&t=<%=System.currentTimeMillis()%>" alt="프로필 이미지">
                        <% } else { %>
                            <i class="fa-solid fa-user"></i>
                        <% } %>
                    </div>
                    <% if (profileImg != null && !profileImg.trim().isEmpty()) { %>
                    <button class="btn-del-profile" type="button" onclick="deleteProfileImage()">
                        <i class="fas fa-times"></i>
                    </button>
                    <% } %>
                </div>
                <form action="my_info.jsp" method="post" enctype="multipart/form-data">
                    <input type="file" id="profileFile" name="profileImage" style="display:none;" accept="image/*" onchange="openCropPopup(this)">
                    <input type="hidden" id="croppedImageInput" name="croppedImage">
                    <input type="hidden" id="isDeleteImage" name="isDeleteImage" value="false">
                    <div class="form-row">
                        <div class="form-label"><span class="required-mark">*</span>이메일</div>
                        <div class="form-value"><%= userEmail %></div>
                    </div>
                    <div class="form-row">
                        <div class="form-label"><span class="required-mark">*</span>이름 <span style="font-size:12px; color:#999; font-weight:400;">(실명/법인명)</span></div>
                        <div class="form-value">
                            <input type="text" name="userName" class="input-text" value="<%= userName %>" readonly style="background:#f9f9f9;">
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-label"><span class="required-mark">*</span>아이디</div>
                        <div class="form-value">
                            <input type="text" name="userId" class="input-text" value="<%= userId %>" readonly style="background:#f9f9f9;">
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-label">비밀번호</div>
                        <div class="form-value">
                            <button type="button" class="btn-small-outline" onclick="location.href='<%=ctx%>/mypage/password_change.jsp'">수정하기</button>
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-label">전화번호 <span style="font-size:12px; color:#999; font-weight:400;">(선택 사항)</span></div>
                        <div class="form-value" style="gap: 10px;">
                            <input type="text" name="phone1" class="input-text" style="text-align:center;" value="<%= ph1 %>" maxlength="3">
                            <span>-</span>
                            <input type="text" name="phone2" class="input-text" style="text-align:center;" value="<%= ph2 %>" maxlength="4">
                            <span>-</span>
                            <input type="text" name="phone3" class="input-text" style="text-align:center;" value="<%= ph3 %>" maxlength="4">
                        </div>
                    </div>
                    <div class="bottom-btn-group">
                        <button type="submit" class="btn-main">수정 하기</button>
                        <button type="button" class="btn-main" onclick="location.href='<%=ctx%>/mypage/withdraw.jsp'">회원 탈퇴</button>
                    </div>
                </form>
            </div>
            <jsp:include page="/common/chat.jsp" />
        </main>
    </div>
    <jsp:include page="/common/footer.jsp" />
</body>
</html>