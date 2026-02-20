<%@page import="service.DashboardService"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="java.time.LocalDate"%>
<%
    DashboardService ds = DashboardService.getInstance();
    Map<String, Object> dashData = ds.getDashboardData();

    // 1. 데이터 추출 및 Null 방어
    Map<String, Object> summary = (Map<String, Object>) dashData.get("summary");
    if (summary == null) summary = new HashMap<String, Object>();
    
    String[] summaryKeys = { "totalUsers", "todaySales", "activeProducts" };
    for (String key : summaryKeys) {
        if (summary.get(key) == null) summary.put(key, 0);
    }

    List<Map<String, Object>> monthlySales = (List<Map<String, Object>>) dashData.get("monthlySales");
    if (monthlySales == null) monthlySales = new ArrayList<>();

    List<Map<String, Object>> categoryStats = (List<Map<String, Object>>) dashData.get("categoryStats");
    if (categoryStats == null) categoryStats = new ArrayList<>();

    List<Map<String, Object>> downloadTrend = (List<Map<String, Object>>) dashData.get("downloadTrend");
    if (downloadTrend == null) downloadTrend = new ArrayList<>();

    List<Map<String, Object>> userMonthly = (List<Map<String, Object>>) dashData.get("userMonthly");
    if (userMonthly == null) userMonthly = new ArrayList<>();

    // 2. 다운로드 추이: 7일치 꽉 채우기
    List<Map<String, Object>> fullTrend = new ArrayList<>();
    LocalDate today = LocalDate.now();
    for (int i = 6; i >= 0; i--) {
        String targetDate = today.minusDays(i).toString();
        int count = 0;
        for (Map<String, Object> realData : downloadTrend) {
            if (targetDate.equals(realData.get("date"))) {
                count = Integer.parseInt(String.valueOf(realData.get("count")));
                break;
            }
        }
        Map<String, Object> tempMap = new HashMap<>();
        tempMap.put("date", targetDate);
        tempMap.put("count", count);
        fullTrend.add(tempMap);
    }

    // 3. JavaScript용 JSON 데이터 생성

    // [다운로드 추이]
    StringBuilder trendSb = new StringBuilder("[");
    for (int i = 0; i < fullTrend.size(); i++) {
        Map<String, Object> m = fullTrend.get(i);
        trendSb.append(String.format("{\"date\":\"%s\", \"count\":%d}", m.get("date"), m.get("count")));
        if (i < fullTrend.size() - 1) trendSb.append(",");
    }
    trendSb.append("]");

    // [카테고리 통계]
    StringBuilder catSb = new StringBuilder("[");
    for (int i = 0; i < categoryStats.size(); i++) {
        Map<String, Object> m = categoryStats.get(i);
        catSb.append(String.format("{\"category\":\"%s\", \"count\":%d}", m.get("category"), m.get("count")));
        if (i < categoryStats.size() - 1) catSb.append(",");
    }
    catSb.append("]");

    // [월간 매출 - 필터링 및 JSON]
    StringBuilder monthJsonSb = new StringBuilder("[");
    List<Map<String, Object>> filteredMonthlySales = new ArrayList<>();
    for (Map<String, Object> m : monthlySales) {
        if (m.get("month") == null || "null".equals(String.valueOf(m.get("month")))) continue;
        
        long totalVal = (m.get("total") != null) ? Long.parseLong(String.valueOf(m.get("total"))) : 0;
        if (filteredMonthlySales.size() > 0) monthJsonSb.append(",");
        monthJsonSb.append(String.format("{\"month\":\"%s\", \"total\":%d}", m.get("month"), totalVal));
        
        Map<String, Object> safeMap = new HashMap<>();
        safeMap.put("month", m.get("month"));
        safeMap.put("total", totalVal);
        filteredMonthlySales.add(safeMap);
    }
    monthJsonSb.append("]");

    // [월간 가입자 - 필터링 및 JSON] - 필터링 로직 수정
    StringBuilder userMonthSb = new StringBuilder("[");
    List<Map<String, Object>> filteredUserMonthly = new ArrayList<>();
    for (Map<String, Object> m : userMonthly) {
        if (m.get("month") == null || "null".equals(String.valueOf(m.get("month")))) continue;

        int countVal = (m.get("count") != null) ? Integer.parseInt(String.valueOf(m.get("count"))) : 0;
        if (filteredUserMonthly.size() > 0) userMonthSb.append(",");
        userMonthSb.append(String.format("{\"month\":\"%s\", \"count\":%d}", m.get("month"), countVal));
        
        Map<String, Object> safeMap = new HashMap<>();
        safeMap.put("month", m.get("month"));
        safeMap.put("count", countVal);
        filteredUserMonthly.add(safeMap);
    }
    userMonthSb.append("]");

    // 4. 세팅 및 전달
    request.setAttribute("summary", summary);
    request.setAttribute("categoryStats", categoryStats);
    request.setAttribute("downloadTrend", fullTrend);
    request.setAttribute("monthlySales", filteredMonthlySales); 
    request.setAttribute("userMonthly", filteredUserMonthly); // 가입자 테이블용

    // 변수명 정리 (Main JSP에서 사용할 변수들)
    String finalTrendJson = trendSb.toString();
    String finalCatJson = catSb.toString();
    String finalMonthJson = monthJsonSb.toString();
    String finalUserMonthJson = userMonthSb.toString();
%>