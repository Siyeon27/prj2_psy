package service;

import java.io.IOException;
import java.sql.SQLException;

import dao.LoginDAO;
import dto.MemberDTO;
import util.SHA256; 

public class LoginService {

	// ============================================================
	// 1. 일반 회원 로그인 로직
	// ============================================================
	public MemberDTO loginUser(String userId, String inputPw) throws SQLException, IOException {
		
		// 1. DAO를 통해 ID에 해당하는 회원 정보 가져오기
		LoginDAO dao = LoginDAO.getInstance();
		MemberDTO member = dao.getMemberById(userId);
		
		// 2. ID가 존재하지 않는 경우
		if (member == null) {
			return null;
		}
		
		// 3. 비밀번호 검증
		// 사용자가 입력한 비번을 암호화 (회원가입 때 사용한 getSHA256 메서드 사용)
		String cryptoPw = SHA256.getSHA256(inputPw);
		
		// DB에 저장된 암호화된 비번과 비교
		if (member.getPassword().equals(cryptoPw)) {
			// 로그인 성공!
			// 세션에 담을 때 보안을 위해 비번 정보는 지워줌
			member.setPassword(null);
			return member;
		}
		
		// 4. 비밀번호가 틀린 경우
		return null;
	}

	// ============================================================
	// 2. 관리자 로그인 로직 (추가됨)
	// ============================================================
	public MemberDTO loginAdmin(String userId, String inputPw) throws SQLException, IOException {
		
		// 1. 위의 loginUser 메서드를 재사용하여 아이디/비번 1차 검증
		MemberDTO member = loginUser(userId, inputPw);
		
		// 2. 아이디가 없거나 비번이 틀린 경우 -> 즉시 실패
		if (member == null) {
			return null;
		}

		// 3. [핵심] 관리자 권한 확인 (USER_TYPE 체크)
		// DB의 USER_TYPE 컬럼 값이 "ADMIN" 인지 확인
		String userType = member.getUserType();
		
		if (userType != null && userType.equals("A")) {
			// 관리자가 맞음 -> 회원 정보 리턴
			return member; 
		}

		// 4. 아이디/비번은 맞지만 관리자가 아님 (일반 회원) -> 로그인 실패 처리
		return null;
	}
}