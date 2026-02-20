package service;

import dao.FindDAO;
import dto.MemberDTO;
import util.SHA256; // [필수] 암호화 유틸 임포트

import java.io.IOException;
import java.sql.SQLException;
import java.util.regex.Pattern; 

public class FindService {

    private FindDAO dao = FindDAO.getInstance();
    
    public FindService() {}
    
    // 아이디 찾기 (기존 유지)
    public MemberDTO findIdByEmail(String name, String email) {
        MemberDTO member = null;
        try {
            member = dao.selectMemberByNameEmail(name, email);
        } catch (SQLException | IOException e) {
            e.printStackTrace();
        }
        return member;
    }
    
    // 비밀번호 찾기 전 회원 정보 확인 (기존 유지)
    public boolean verifyUser(String userId, String name, String email) {
        boolean result = false;
        try {
            result = dao.isValidMemberForPw(userId, name, email);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return result;
    }

    // [최종 수정됨] 비밀번호 변경 로직 (암호화 적용)
    // 리턴값 의미 -> 1:성공, -1:규칙위반, -2:기존비번과동일, 0:DB에러
    public int changePassword(String userId, String newPw) {
        
        // 1. [유효성 검사]는 '평문' 상태에서 해야 함 (길이, 특수문자 등)
        if (!isValidPassword(newPw)) {
            System.out.println("[Error] 비밀번호 보안 규칙 위배");
            return -1; 
        }

        try {
            // 2. [암호화] 검사를 통과했으므로 비밀번호를 암호화
            String encNewPw = SHA256.getSHA256(newPw);

            // 3. [중복 검사] DB에 있는 '암호화된 비번' 가져오기
            String currentHash = dao.selectCurrentPassword(userId);
            
            // 가져온 해시값과 방금 암호화한 값을 비교
            if (currentHash != null && currentHash.equals(encNewPw)) {
                return -2; // 암호화된 결과가 같으면 같은 비밀번호임 -> 거절
            }

            // 4. [업데이트] '암호화된 비번'으로 DB 업데이트
            int result = dao.updatePassword(userId, encNewPw);
            if (result > 0) {
                return 1; // 성공
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        
        return 0; // 시스템 에러 또는 업데이트 실패
    }

    // 비밀번호 유효성 검사 로직 (평문 검사)
    private boolean isValidPassword(String password) {
        if (password == null) return false;

        // 1. 공백 체크
        if (password.contains(" ")) return false;

        // 2. 길이 체크 (10 ~ 16자)
        if (password.length() < 10 || password.length() > 16) return false;

        // 3. 조합 체크 (영문, 숫자, 특수문자 중 2가지 이상)
        int count = 0;
        if (Pattern.matches(".*[a-zA-Z].*", password)) count++; // 영문
        if (Pattern.matches(".*[0-9].*", password)) count++;    // 숫자
        if (Pattern.matches(".*[!@#$%^&*()_+\\-=\\[\\]{};':\"\\\\|,.<>/?].*", password)) count++; // 특수문자

        return count >= 2;
    }
}