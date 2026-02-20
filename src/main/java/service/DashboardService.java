package service;

import java.sql.SQLException;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import dao.DashboardDAO;

public class DashboardService {
    private static DashboardService ds;

    private DashboardService() {
    }

    public static DashboardService getInstance() {
        if (ds == null) {
            ds = new DashboardService();
        }
        return ds;
    }

    /**
     * 대시보드에 필요한 모든 데이터를 한 번에 조회
     * @return 요약정보, 월간매출, 다운로드통계 등을 포함한 Map
     */
    public Map<String, Object> getDashboardData() {
        Map<String, Object> dashboardData = new HashMap<>();
        DashboardDAO dDAO = DashboardDAO.getInstance();

        try {
            // 1. 상단 요약 정보 (회원수, 오늘 매출 등)
            dashboardData.put("summary", dDAO.selectSummary());

            // 2. 오늘 하루 크레딧 충전량
            dashboardData.put("todayCharge", dDAO.selectDailyChargeSales(LocalDate.now()));

            // 3. 월간 충전 통계 (차트용)
            dashboardData.put("monthlySales", dDAO.selectChargeMonthly());

            // 4. 카테고리별 이미지 다운로드 비율 (차트용)
            dashboardData.put("categoryStats", dDAO.selectImageDownloadStats());

            // 5. 최근 7일 다운로드 추이 (차트용)
            dashboardData.put("downloadTrend", dDAO.selectDailyDownloadTrend());
            //6.월간 가입자 데이터
            dashboardData.put("userMonthly", dDAO.selectUserMonthly());

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return dashboardData;
    }

    /**
     * 특정 날짜의 매출만 별도로 확인할 때 사용
     */
    public int getDailySales(LocalDate date) {
        int sales = 0;
        DashboardDAO dDAO = DashboardDAO.getInstance();
        try {
            sales = dDAO.selectDailyChargeSales(date);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return sales;
    }
    
    
}