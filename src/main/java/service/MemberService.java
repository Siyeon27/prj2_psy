package service;

import java.io.IOException;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.regex.Pattern;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;

import dao.LoginDAO;
import dao.MemberDAO;
import dao.WithdrawalDAO;
import dto.MemberDTO;
import dto.WithdrawalDTO;
import util.SHA256;

public class MemberService {

    // 1. 싱글톤 패턴 적용
    private static MemberService instance = new MemberService();
    
    // 사용할 DAO 객체들
    private MemberDAO memberDao;
    private WithdrawalDAO withdrawalDao;

    private MemberService() {
        // 생성 시 DAO 인스턴스 초기화
        memberDao = MemberDAO.getInstance();
        withdrawalDao = WithdrawalDAO.getInstance();
    }

    public static MemberService getInstance() {
        return instance;
    }

    /* ===============================================================
       [Part 1] 사용자 기능 (회원 정보 수정, 탈퇴 신청, 비밀번호 등)
       =============================================================== */

    public MemberDTO getMemberInfo(String userId) {
        if (userId == null || userId.trim().isEmpty()) {
            return null;
        }
        try {
            return LoginDAO.getInstance().getMemberById(userId);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public boolean updateMemberInfo(MemberDTO member) {
        if (member == null || member.getUserId() == null) {
            return false;
        }
        try {
            int result = memberDao.updateMember(member);
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateProfileImage(String userId, String fileName) {
        if (userId == null) return false;
        
        try {
            int result = memberDao.updateProfileImage(userId, fileName);
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean checkPassword(String userId, String inputPw) {
        if (userId == null || inputPw == null) return false;

        try {
            String cryptoPw = SHA256.getSHA256(inputPw);
            return memberDao.checkPassword(userId, cryptoPw);
        } catch (Exception e) {
            System.out.println("[에러] 비밀번호 확인 중 예외 발생");
            e.printStackTrace();
            return false;
        }
    }

    public int changePassword(String userId, String newPw) {
        if (userId == null || newPw == null) return 0;

        if (!isValidPassword(newPw)) {
            return -1; // 규칙 위반
        }

        try {
            String cryptoNewPw = SHA256.getSHA256(newPw);

            if (memberDao.checkPassword(userId, cryptoNewPw)) {
                return -2; // 기존 비밀번호와 동일
            }

            int result = memberDao.updatePassword(userId, cryptoNewPw);
            return (result > 0) ? 1 : 0;
            
        } catch (Exception e) {
            System.out.println("[에러] 비밀번호 변경 중 예외 발생");
            e.printStackTrace();
            return 0;
        }
    }

    public boolean withdrawMember(String userId, String reason, String email, String phone) {
        if (userId == null) return false;

        try {
            WithdrawalDTO wDto = new WithdrawalDTO();
            wDto.setUserId(userId);
            wDto.setEmail(email == null ? "" : email);
            wDto.setPhone(phone == null ? "" : phone);
            wDto.setReason(reason == null ? "" : reason);
            wDto.setIsWithdraw("Y"); 
            
            // WithdrawalDAO 사용
            int insertResult = withdrawalDao.insertWithdrawal(wDto);
            
            if (insertResult > 0) {
                int updateResult = memberDao.updateWithdrawal(userId);
                return updateResult > 0;
            }
        } catch (Exception e) {
            System.out.println("[에러] 회원 탈퇴 처리 중 예외 발생");
            e.printStackTrace();
            return false;
        }
        return false;
    }

    public boolean isPhoneDuplicate(String userId, String phone) {
        if (phone == null || phone.trim().isEmpty()) return false;
        try {
            return memberDao.isPhoneDuplicate(userId, phone);
        } catch (Exception e) {
            e.printStackTrace();
            return true;
        }
    }

    private boolean isValidPassword(String password) {
        if (password == null) return false;
        if (password.contains(" ")) return false;
        if (password.length() < 10 || password.length() > 16) return false;

        int count = 0;
        if (Pattern.matches(".*[a-zA-Z].*", password)) count++;
        if (Pattern.matches(".*[0-9].*", password)) count++;
        if (Pattern.matches(".*[!@#$%^&*()_+\\-=\\[\\]{};':\"\\\\|,.<>/?].*", password)) count++;

        return count >= 2;
    }

    /* ===============================================================
       [Part 2] 관리자 기능 - 활동 회원 관리 (검색, 목록, 크레딧)
       =============================================================== */

    public List<MemberDTO> searchRecentMembers() throws SQLException, IOException {
        return memberDao.selectRecentMember();
    }

    public List<MemberDTO> searchAllMembers() throws SQLException, IOException {
        return memberDao.selectAllMember();
    }

    public int countAllMember() throws SQLException, IOException {
        return memberDao.selectCntAllMembers();
    }

    public MemberDTO searchOneMember(String userId) throws SQLException, IOException {
        return memberDao.getMemberInfo(userId);
    }

    /**
     * 활동 회원 검색 (JSON 반환) - 페이징 및 정렬 기능 추가됨
     */
    @SuppressWarnings("unchecked")
    public String searchMembers(HashMap<String, Object> searchKey) throws SQLException, IOException {
        JSONObject jsonObj = new JSONObject();
        List<MemberDTO> result = new ArrayList<MemberDTO>();
        StringBuilder whereSb = new StringBuilder();
        StringBuilder sortSb = new StringBuilder();
        JSONArray jsonArr = new JSONArray();
        JSONObject jsonTemp = null;
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy/MM/dd");
        
        // 1. 검색 조건(Where) 생성
        whereSb.append("WHERE 1=1 "); // 기본 조건

        String searchType = (String) searchKey.get("searchType");
        
        if (searchType != null && !"total".equals(searchType)) {
            String colName = "";
            if("user_id".equals(searchType)) colName = "u.user_id";
            else if("name".equals(searchType)) colName = "u.name";
            else if("email".equals(searchType)) colName = "u.email";
            else if("phone".equals(searchType)) colName = "u.phone";
            
            // 키가 정확히 searchType과 같거나, search라는 키에 값이 있을 때
            String keyword = "";
            if(searchKey.containsKey(searchType)) keyword = (String) searchKey.get(searchType);
            else if(searchKey.containsKey("search")) keyword = (String) searchKey.get("search");

            if(!colName.equals("") && keyword != null && !keyword.trim().isEmpty()) {
                whereSb.append("AND instr(").append(colName).append(", '").append(keyword).append("') != 0 ");
            }
        }
        
        // 가입일 검색
        if (searchKey.containsKey("startdate") && searchKey.containsKey("enddate")) {
             String sDate = (String) searchKey.get("startdate");
             String eDate = (String) searchKey.get("enddate");
             if(sDate != null && !sDate.isEmpty()) {
                 whereSb.append("AND u.join_date BETWEEN TO_DATE('").append(sDate).append("', 'YYYY-MM-DD') ")
                        .append("AND TO_DATE('").append(eDate).append(" 23:59:59', 'YYYY-MM-DD HH24:MI:SS') ");
             }
        }

        // 2. 정렬 조건(Order By) 생성
        String align = (String) searchKey.get("align");
        if ("join_date".equals(align)) {
            sortSb.append("u.join_date ASC");
        } else if ("join_date_backwards".equals(align)) {
            sortSb.append("u.join_date DESC");
        } else if ("credit".equals(align)) {
            sortSb.append("NVL(c.current_credit, 0) DESC");
        } else if ("user_id".equals(align)) {
            sortSb.append("u.user_id ASC");
        } else {
            sortSb.append("u.join_date DESC"); // 기본값
        }

        // 3. 페이징 계산 (안전 형변환)
        int page = 1;
        int viewCount = 10;
        
        try {
            Object pObj = searchKey.get("page");
            Object vObj = searchKey.get("viewCount");
            
            if(pObj instanceof Integer) page = (Integer)pObj;
            else if(pObj != null) page = Integer.parseInt(pObj.toString());
            
            if(vObj instanceof Integer) viewCount = (Integer)vObj;
            else if(vObj != null) viewCount = Integer.parseInt(vObj.toString());
        } catch(Exception e) {
            // 변환 실패시 기본값 사용
            System.out.println("페이징 파라미터 변환 오류: " + e.getMessage());
        }

        int startNum = (page - 1) * viewCount + 1;
        int endNum = startNum + viewCount - 1;

        // 4. DAO 호출 (총 개수 조회 & 범위 조회)
        int totalCount = memberDao.selectCntBySearch(whereSb.toString());
        // sortSb.toString()을 넘겨서 DAO에서 ORDER BY를 붙임
        result = memberDao.selectMembersByPaging(whereSb.toString(), sortSb.toString(), startNum, endNum);
        
        // 5. JSON 생성
        for (MemberDTO mDTO : result) {
            jsonTemp = new JSONObject();
            jsonTemp.put("user_id", mDTO.getUserId());
            jsonTemp.put("name", mDTO.getName());
            jsonTemp.put("join_date", mDTO.getJoinDate() != null ? sdf.format(mDTO.getJoinDate()) : "");
            jsonTemp.put("email", mDTO.getEmail());
            jsonTemp.put("phone", mDTO.getPhone());
            jsonTemp.put("current_credit", mDTO.getCurrentCredit());
            
            jsonArr.add(jsonTemp);
        }
        
        jsonObj.put("memList", jsonArr);
        
        // 페이징 메타데이터 추가
        jsonObj.put("totalCount", totalCount);
        jsonObj.put("currentPage", page);
        jsonObj.put("viewCount", viewCount);
        
        // 총 페이지 수 계산
        int totalPages = (int) Math.ceil((double) totalCount / viewCount);
        jsonObj.put("totalPages", totalPages);

        return jsonObj.toJSONString();
    }

    public boolean changeCancelOrder(String userId, int price) throws SQLException {
        boolean result = false;
        try {
            result = memberDao.updateCancelOrder(userId, price) == 1;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return result;
    }
    
    public boolean changeCancelDownload(String userId, int price) throws SQLException {
        boolean result = false;
        try {
            result = memberDao.updateCancelDownload(userId, price) == 1;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return result;
    }

    /* ===============================================================
       [Part 3] 관리자 기능 - 탈퇴 회원 관리
       =============================================================== */

    public int countWithdrawalMembers() throws SQLException {
        return withdrawalDao.selectCntWithdrawal();
    }
    
    public List<WithdrawalDTO> findWithdrawalMembers() throws SQLException {
        return withdrawalDao.selectAllWithdrawal();
    }
    
    @SuppressWarnings("unchecked")
    public String searchWithdrawals(HashMap<String, Object> searchKey) throws SQLException, IOException {
        List<WithdrawalDTO> result = new ArrayList<WithdrawalDTO>();
        JSONObject jsonObj = new JSONObject();
        StringBuilder query = new StringBuilder();
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy/MM/dd");
        
        JSONArray jsonArr = new JSONArray();
        JSONObject jsonTemp = null;
        
        query.append("and "); 
            
        query.append(searchKey.containsKey("user_id") ? "instr(u.user_id,'"+searchKey.get("user_id")+"') !=0 and " : "");
        
        if(searchKey.containsKey("startdate")) {
            query.append("w.withdrawal_date between '")
            .append(searchKey.get("startdate"))
            .append("' and '")
            .append(searchKey.get("enddate"))
            .append("'");
        }
        
        String queryStr = query.toString().trim();
        
        if(queryStr.endsWith("and")) {
            queryStr = queryStr.substring(0, queryStr.length() - 3);
        }
        
        result = withdrawalDao.selectSearchedWithdrawal(queryStr);
        
        for(WithdrawalDTO wDTO : result) {
            jsonTemp = new JSONObject();
            jsonTemp.put("withdrawal_id", wDTO.getNo());
            jsonTemp.put("user_id", wDTO.getUserId());
            jsonTemp.put("phone", wDTO.getPhone());
            jsonTemp.put("email", wDTO.getEmail());
            jsonTemp.put("reason", wDTO.getReason());
            jsonTemp.put("withdrawal_date", sdf.format(wDTO.getWithdrawDate()));
            
            jsonArr.add(jsonTemp);
        }
        
        jsonObj.put("wdList", jsonArr);
        return jsonObj.toJSONString();
    }

}