package service;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

import dao.CreditDAO;
import dao.DownloadDAO;
import dao.ImageDAO;
import dao.UsageDAO;
import dto.ImageDTO;
import dto.UsageDTO;
import getconnection.GetConnection;

public class UsageService {
    
    private CreditDAO creditDAO = CreditDAO.getInstance();
    private UsageDAO usageDAO = UsageDAO.getInstance();
    private DownloadDAO downloadDAO = DownloadDAO.getInstance();
    private ImageDAO imageDAO = ImageDAO.getInstance();

    // 이미지 구매 (트랜잭션)
    public String purchaseImage(String userId, int imageId) {
        Connection con = null;
        GetConnection db = GetConnection.getInstance();
        
        try {
            con = db.getConn();
            con.setAutoCommit(false); // ★ 트랜잭션 시작

            // 1. 가격 확인
            ImageDTO img = imageDAO.selectOne(imageId);
            if (img == null) throw new Exception("이미지 정보가 없습니다.");
            int price = img.getPrice();

            // 2. 잔액 확인
            int myCredit = creditDAO.selectCurrentCredit(userId);
            if (myCredit < price) return "잔액부족"; 

            // 3. 크레딧 차감
            int deductResult = creditDAO.updateCredit(con, userId, -price);
            if (deductResult == 0) throw new Exception("크레딧 차감 실패");

            // 4. 구매 기록
            int usageResult = usageDAO.insertUsage(con, userId, imageId, price);
            if (usageResult == 0) throw new Exception("구매 이력 저장 실패");

            // 5. 다운로드 권한 부여
            int downloadResult = downloadDAO.insertDownload(con, userId, imageId);
            if (downloadResult == 0) throw new Exception("다운로드 권한 생성 실패");

            con.commit();
            return "성공";

        } catch (Exception e) {
            e.printStackTrace();
            try { if (con != null) con.rollback(); } catch (SQLException ex) {}
            return "오류발생";
        } finally {
            try { if (con != null) { con.setAutoCommit(true); con.close(); } } catch (Exception ex) {}
        }
    }
    
     // 구매 내역 조회 (수정됨: 정렬 파라미터 추가)
    public List<UsageDTO> getUsageHistory(String userId, String sort) {
        try {
            // DAO에 sort 파라미터 전달
            return usageDAO.selectUsageList(userId, sort);
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }
}