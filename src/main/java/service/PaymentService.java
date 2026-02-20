package service;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Base64;
import java.util.HashMap;
import java.util.List;
import java.util.Properties;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;

import dao.CreditProductDAO;
import dao.PaymentDAO;
import dto.CreditProductDTO;
import dto.PaymentDTO;

public class PaymentService {
    private static PaymentService instance;
    private PaymentDAO paymentDAO;
    private CreditProductDAO creditProductDAO;
    private String secretKey; 

    public PaymentService() {
        paymentDAO = PaymentDAO.getInstance();
        creditProductDAO = CreditProductDAO.getInstance();
        loadProperties();
    }

    public static PaymentService getInstance() {
        if (instance == null) instance = new PaymentService();
        return instance;
    }

    private void loadProperties() {
        Properties prop = new Properties();
        try (InputStream input = getClass().getClassLoader().getResourceAsStream("properties/payment.properties")) {
            if (input == null) {
                this.secretKey = "test_sk_xxxxxxxx"; // 임시 키
                return;
            }
            prop.load(input);
            this.secretKey = prop.getProperty("toss.secret.key");
        } catch (IOException ex) {
            ex.printStackTrace();
        }
    }

    // ============================================================
    // [1] 결제 승인 프로세스 (사용자용)
    // ============================================================

    public String createPendingOrder(String userId, int productId, String orderName, int amount) throws Exception {
        String timestamp = String.valueOf(System.currentTimeMillis());
        String uuid = java.util.UUID.randomUUID().toString().replace("-", "").substring(0, 8);
        String orderId = "ORD_" + timestamp + "_" + uuid;
        
        PaymentDTO dto = new PaymentDTO();
        dto.setOrderId(orderId);
        dto.setUserId(userId);
        dto.setProductId(productId);
        dto.setOrderName(orderName);
        dto.setTotalAmount(amount);
        
        if (paymentDAO.insertPendingOrder(dto) > 0) return orderId;
        else throw new Exception("주문 생성 실패");
    }

    public PaymentDTO processPaymentConfirm(String paymentKey, String orderId, long amount, String userId) throws Exception {
        int originalAmount = paymentDAO.getOriginalAmount(orderId);
        if (originalAmount == 0 || originalAmount != amount) throw new Exception("결제 정보 불일치");
        
        JSONObject jsonResult = callTossConfirmApi(paymentKey, orderId, amount);
        if (jsonResult.containsKey("code")) throw new Exception("승인 실패: " + jsonResult.get("message"));

        String method = (String) jsonResult.get("method");
        String orderName = (String) jsonResult.get("orderName");
        
        int chargedCredit = (int)amount;
        CreditProductDTO product = findProductByAmount((int)amount);
        if(product != null) chargedCredit = product.getAmount();

        PaymentDTO dto = new PaymentDTO();
        dto.setPaymentKey(paymentKey);
        dto.setOrderId(orderId);
        dto.setUserId(userId);
        dto.setMethod(method);
        dto.setOrderName(orderName);
        
        dto.setTotalAmount((int)amount);
        dto.setChargedCredit(chargedCredit);
        
        if (paymentDAO.updatePaymentAndChargeCredit(dto, chargedCredit) > 0) return dto;
        else throw new Exception("시스템 저장 오류");
    }

    // ============================================================
    // [2] 내역 조회 및 환불 (사용자/관리자 공통)
    // ============================================================

    public List<PaymentDTO> getMyPaymentHistory(String userId, int page, int pageSize, String sort) {
        int startRow = (page - 1) * pageSize + 1;
        int endRow = page * pageSize;
        try {
            return paymentDAO.selectHistoryList(userId, startRow, endRow, sort);
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    // [환불] 관리자 및 사용자 공용
    public void cancelPayment(String userId, String paymentKey, String cancelReason, int cancelAmount, String orderId) throws Exception {
        // 1. 토스 API 취소 호출
        JSONObject jsonResult = callTossCancelApi(paymentKey, cancelReason);
        if (jsonResult.containsKey("code")) throw new Exception("취소 실패: " + jsonResult.get("message"));
        
        // 2. DB 업데이트 및 포인트 차감 (PaymentDAO가 내부적으로 CreditDAO 호출)
        int result = paymentDAO.cancelPaymentAndDeductCredit(userId, orderId, cancelAmount);
        if (result < 0) throw new Exception("환불 처리 중 오류 발생 (잔액 부족 등)");
    }

    // ============================================================
    // [3] 관리자 기능 (JSP 지원을 위해 기존 메서드명 유지)
    // ============================================================

    // [관리자] 검색 (credit_process.jsp용 JSON 반환)
    public String creditOrderSearched(HashMap<String, Object> searchKey) {
        JSONObject jsonObj = new JSONObject();
        StringBuilder query = new StringBuilder(" AND ");
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy/MM/dd");
        JSONArray jsonArr = new JSONArray();

        try {
            if(searchKey.containsKey("user_id")) query.append("c.user_id LIKE '%").append(searchKey.get("user_id")).append("%' AND ");
            if(searchKey.containsKey("startdate")) query.append("c.approved_at BETWEEN TO_DATE('").append(searchKey.get("startdate")).append("', 'YYYY-MM-DD') AND TO_DATE('").append(searchKey.get("enddate")).append("', 'YYYY-MM-DD') + 0.99999 AND ");

            String queryStr = query.toString();
            if(queryStr.endsWith("AND ")) queryStr = queryStr.substring(0, queryStr.length() - 4);

            List<PaymentDTO> list = paymentDAO.selectSearchOrder(queryStr);
            
            for(PaymentDTO dto : list) {
                JSONObject json = new JSONObject();
                json.put("order_id", dto.getOrderId());
                json.put("user_id", dto.getUserId());
                json.put("name", dto.getOrderName());
                // JSP에서 'price'와 'total_amount'를 구분해서 쓰므로 맞춤
                json.put("price", dto.getTotalAmount()); 
                json.put("payment_method", dto.getMethod());
                json.put("total_amount", dto.getChargedCredit()); // 충전된 크레딧 양
                json.put("payment_status", dto.getStatus());
                if(dto.getApprovedAt() != null) json.put("approved_at", sdf.format(dto.getApprovedAt()));
                if(dto.getCanceledAt() != null) json.put("canceled_at", sdf.format(dto.getCanceledAt()));
                else json.put("canceled_at", "-");
                
                jsonArr.add(json);
            }
            jsonObj.put("pdList", jsonArr);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return jsonObj.toJSONString();
    }

    // [관리자] 전체 목록 (credit.jsp용)
    public List<PaymentDTO> creditOrder() {
        try {
            return paymentDAO.selectPaymentList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    // [관리자] 상세 조회 (credit_detail.jsp용)
    public PaymentDTO creditOrderDetail(String orderId) {
        try {
            return paymentDAO.creditOrderDetail(orderId);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // [공통] 결제 키 조회
    public String getPaymentKey(String orderId) {
        try {
            return paymentDAO.selectPaymentKey(orderId);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
    
    // ============================================================
    //  상품 목록 조회 (JSP에서 호출하는 메서드)
    // ============================================================
    public List<CreditProductDTO> getCreditProductList() {
        List<CreditProductDTO> list = null;
        try {
            list = creditProductDAO.selectProductList();
        } catch (Exception e) {
            e.printStackTrace();
            list = new ArrayList<>();
        }
        return list;
    }
    
    //  내 결제 내역 총 개수
    public int getMyPaymentCount(String userId) {
        int count = 0;
        try {
            count = paymentDAO.selectTotalCount(userId);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return count;
    }

    // --- Helper Methods ---
    private CreditProductDTO findProductByAmount(int price) {
        try {
            List<CreditProductDTO> list = creditProductDAO.selectProductList();
            for(CreditProductDTO p : list) if(p.getPrice() == price) return p;
        } catch(Exception e) {}
        return null;
    }

    private JSONObject callTossConfirmApi(String paymentKey, String orderId, long amount) throws Exception {
        return callApi("https://api.tosspayments.com/v1/payments/confirm", "{\"paymentKey\":\""+paymentKey+"\",\"orderId\":\""+orderId+"\",\"amount\":"+amount+"}");
    }

    private JSONObject callTossCancelApi(String paymentKey, String reason) throws Exception {
        return callApi("https://api.tosspayments.com/v1/payments/" + paymentKey + "/cancel", "{\"cancelReason\":\""+reason+"\"}");
    }

    private JSONObject callApi(String urlStr, String jsonBody) throws Exception {
        String auth = Base64.getEncoder().encodeToString((secretKey + ":").getBytes(StandardCharsets.UTF_8));
        HttpURLConnection conn = (HttpURLConnection) new URL(urlStr).openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Authorization", "Basic " + auth);
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setDoOutput(true);
        try(OutputStream os = conn.getOutputStream()) { os.write(jsonBody.getBytes("UTF-8")); }
        
        int code = conn.getResponseCode();
        InputStream is = code == 200 ? conn.getInputStream() : conn.getErrorStream();
        JSONParser parser = new JSONParser();
        try(BufferedReader br = new BufferedReader(new InputStreamReader(is, "UTF-8"))) {
            return (JSONObject) parser.parse(br);
        }
    }
}