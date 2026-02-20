package service;

import dao.JoinDAO;
import dto.MemberDTO;
import util.SHA256; // [추가] 위에서 만든 암호화 클래스 임포트

public class JoinService {
    
    private JoinDAO dao;
    
    public JoinService() {
        dao = JoinDAO.getInstance();
    }
    
    // ... (중복 체크 메서드들은 기존 그대로 유지) ...
    public boolean checkIdDuplicate(String userId) { return checkDuplicate(userId, "id"); }
    public boolean checkEmailDuplicate(String email) { return checkDuplicate(email, "email"); }
    public boolean checkPhoneDuplicate(String phone) { return checkDuplicate(phone, "phone"); }
    
    private boolean checkDuplicate(String value, String type) {
        // ... (기존 코드 그대로) ...
        boolean isDuplicate = false;
        try {
            int count = 0;
            if("id".equals(type)) count = dao.selectIdCount(value);
            else if("email".equals(type)) count = dao.selectEmailCount(value);
            else if("phone".equals(type)) count = dao.selectPhoneCount(value);
            if(count > 0) isDuplicate = true;
        } catch (Exception e) { 
            e.printStackTrace();
        }
        return isDuplicate;
    }
    
    // [수정된 부분] 회원 가입
    public boolean joinMember(MemberDTO dto) {
        boolean isSuccess = false;
        try {
            // 1. 비밀번호 암호화 (Service 역할)
            String rawPassword = dto.getPassword(); // 사용자가 입력한 원래 비번
            String encPassword = SHA256.getSHA256(rawPassword); // 암호화된 비번 (64글자)
            
            // 2. 암호화된 비밀번호를 DTO에 다시 세팅
            dto.setPassword(encPassword);

            // 3. DAO 호출 (이제 DB에는 암호화된 문자열이 들어갑니다)
            int result = dao.insertMember(dto);
            
            if(result == 1) {
                isSuccess = true;
            }
        } catch (Exception e) { 
            e.printStackTrace();
        }
        return isSuccess;
    }
}