package service;

import java.io.IOException;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;

import dao.WithdrawalDAO;
import dto.WithdrawalDTO;

public class WithdrawalService {
    private WithdrawalDAO dao;
    
    public WithdrawalService() {
        dao = WithdrawalDAO.getInstance();
    }
    
    // ... countWithdrawalMembers, findWithdrawalMembers 메소드는 기존과 동일 ...
    public int countWithdrawalMembers() throws SQLException {
        return dao.selectCntWithdrawal();
    }

    public List<WithdrawalDTO> findWithdrawalMembers() throws SQLException{
        return dao.selectAllWithdrawal();
    }

    /**
     * 검색 기능 로직 수정
     */
    public String searchWithdrawals(HashMap<String, Object> searchKey) throws SQLException, IOException{
        List<WithdrawalDTO> result = new ArrayList<WithdrawalDTO>();
        JSONObject jsonObj = new JSONObject();
        StringBuilder query = new StringBuilder();
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy/MM/dd");
        
        JSONArray jsonArr = new JSONArray();
        JSONObject jsonTemp = null;
        
        // [수정 핵심] 값이 null이 아니고 빈 문자열이 아닐 때만 쿼리 추가
        
        // 1. 아이디 검색
        if(searchKey.containsKey("user_id")) {
            String userId = (String) searchKey.get("user_id");
            if(userId != null && !userId.trim().equals("")) {
                query.append(" AND instr(U.USER_ID, '").append(userId).append("') != 0 ");
            }
        }
        
        // 2. 날짜 기간 검색
        if(searchKey.containsKey("startdate") && searchKey.containsKey("enddate")) {
            String startDate = (String) searchKey.get("startdate");
            String endDate = (String) searchKey.get("enddate");
            
            if(startDate != null && !startDate.equals("") && endDate != null && !endDate.equals("")) {
                query.append(" AND W.WITHDRAWAL_DATE BETWEEN TO_DATE('")
                     .append(startDate).append("', 'YYYY-MM-DD') AND TO_DATE('")
                     .append(endDate).append(" 23:59:59', 'YYYY-MM-DD HH24:MI:SS') ");
                // 오라클 기준 날짜 비교 (DB에 따라 문법이 다를 수 있음, 단순 문자열 비교면 TO_DATE 제거)
            }
        }
        
        // DAO 호출
        result = dao.selectSearchedWithdrawal(query.toString());
        
        // JSON 변환
        for(WithdrawalDTO wDTO : result) {
            jsonTemp = new JSONObject();
            jsonTemp.put("withdrawal_id", wDTO.getNo());
            jsonTemp.put("user_id", wDTO.getUserId());
            jsonTemp.put("name", wDTO.getName());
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