package util;

import java.util.Properties;
import java.util.Random;

import javax.mail.Message;
import javax.mail.MessagingException;
import javax.mail.PasswordAuthentication;
import javax.mail.Session;
import javax.mail.Transport;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeMessage;

public class EmailUtil {
    
    // 6자리 난수 생성
    public static String createAuthCode() {
        Random rand = new Random();
        StringBuilder key = new StringBuilder();
        for(int i=0; i<6; i++) {
            key.append(rand.nextInt(10));
        }
        return key.toString();
    }

    // 메일 발송
    public static void sendAuthCode(String toEmail, String authCode) {
        System.out.println("==========================================");
        System.out.println("[EmailUtil] 발송된 인증번호: " + authCode);
        System.out.println("==========================================");
        
        String host = "smtp.gmail.com";
        final String user = "wnstj8967@gmail.com"; 
        final String password = "kqxg kohn cbtx olnf"; // 앱 비밀번호
        
        Properties props = new Properties();
        props.put("mail.smtp.host", host);
        props.put("mail.smtp.port", "587"); 
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true"); 

        Session session = Session.getInstance(props, new javax.mail.Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(user, password);
            }
        });

        try {
            MimeMessage message = new MimeMessage(session);
            message.setFrom(new InternetAddress(user, "Crepic 관리자")); // 보낸 사람 이름 설정
            message.addRecipient(Message.RecipientType.TO, new InternetAddress(toEmail));
            
            // 메일 제목
            message.setSubject("[Crepic] 인증번호를 확인해주세요.");
            
            // --- [디자인된 HTML 내용 시작] ---
            StringBuilder html = new StringBuilder();
            html.append("<div style='font-family: \"Apple SD Gothic Neo\", \"Malgun Gothic\", sans-serif; margin: 0; padding: 20px; background-color: #f9f9f9;'>");
            html.append("  <div style='max-width: 400px; margin: 0 auto; background-color: #ffffff; border-radius: 12px; overflow: hidden; box-shadow: 0 4px 12px rgba(0,0,0,0.1); border: 1px solid #e0e0e0;'>");
            
            // 1. 헤더 (브랜드 컬러 바)
            html.append("    <div style='background-color: #333333; padding: 20px; text-align: center;'>"); // 원하는 브랜드 색상으로 변경 가능 (예: #4A90E2)
            html.append("      <h1 style='margin: 0; color: #ffffff; font-size: 24px; letter-spacing: 2px;'>Crepic</h1>");
            html.append("    </div>");
            
            // 2. 본문 내용
            html.append("    <div style='padding: 30px 20px; text-align: center;'>");
            html.append("      <h2 style='margin-top: 0; margin-bottom: 10px; color: #333333; font-size: 20px;'>비밀번호 찾기 인증</h2>");
            html.append("      <p style='color: #666666; font-size: 14px; line-height: 1.6;'>안녕하세요.<br>아래 인증번호 6자리를 입력하여<br>본인 인증을 완료해주세요.</p>");
            
            // 3. 인증번호 박스 (강조)
            html.append("      <div style='background-color: #f0f2f5; padding: 15px; margin: 25px 0; border-radius: 8px;'>");
            html.append("        <span style='font-size: 28px; font-weight: bold; letter-spacing: 6px; color: #333333;'>" + authCode + "</span>");
            html.append("      </div>");
            
            html.append("      <p style='color: #999999; font-size: 12px;'>본인이 요청하지 않았다면 이 메일을 무시해주세요.</p>");
            html.append("    </div>");
            
            // 4. 푸터
            html.append("    <div style='background-color: #f5f5f5; padding: 15px; text-align: center; border-top: 1px solid #eeeeee;'>");
            html.append("      <p style='margin: 0; color: #aaaaaa; font-size: 11px;'>© 2025 Crepic. All rights reserved.</p>");
            html.append("    </div>");
            
            html.append("  </div>");
            html.append("</div>");
            // --- [디자인된 HTML 내용 끝] ---
            
            message.setContent(html.toString(), "text/html; charset=UTF-8");
            
            Transport.send(message);
            System.out.println("[성공] 메일 발송 완료");
            
        } catch (Exception e) { // Exception으로 넓게 잡아서 인코딩 에러 등도 방지
            e.printStackTrace();
            System.out.println("[실패] 메일 발송 중 에러 발생");
        }
    }
}