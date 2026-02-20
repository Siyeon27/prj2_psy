package service;

import java.sql.SQLException;

import dao.AnswerDAO;
import dto.AnswerDTO;

public class AnswerService {
    private static AnswerService instance;
    private AnswerDAO answerDAO;

    private AnswerService() {
        this.answerDAO = AnswerDAO.getInstance();
    }

    public static AnswerService getInstance() {
        if (instance == null) {
            instance = new AnswerService();
        }
        return instance;
    }

    /**
     * [조회] 질문 당 답변 가져옴
     * (텍스트 코드의 showAnswerByInquiry 기능)
     */
    public AnswerDTO getAnswer(int inquiryId) {
        AnswerDTO dto = null;
        try {
            dto = answerDAO.selectAnswerByInquiry(inquiryId);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return dto;
    }

    /**
     * [확인] 답변이 있으면 문의에 답변 달아줌 (존재 여부 확인)
     * (텍스트 코드의 countAnswerByInquiry 기능)
     */
    public boolean hasAnswer(int inquiryId) {
        boolean hasAnswer = false;
        try {
            int count = answerDAO.selectAnswerCount(inquiryId);
            if (count > 0) hasAnswer = true;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return hasAnswer;
    }

    /**
     * [등록] 관리자 답변 등록
     */
    public boolean registerAnswer(int inquiryId, String adminId, String content) {
        boolean isSuccess = false;
        AnswerDTO dto = new AnswerDTO();
        dto.setInquiryId(inquiryId);
        dto.setUserId(adminId);
        dto.setContent(content);

        try {
            int result = answerDAO.insertAnswer(dto);
            if (result > 0) isSuccess = true;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSuccess;
    }
    
    /**
     * [수정] 관리자 답변 수정 (추가됨)
     */
    public boolean modifyAnswer(int inquiryId, String content) {
        boolean isSuccess = false;
        AnswerDTO dto = new AnswerDTO();
        dto.setInquiryId(inquiryId);
        dto.setContent(content);

        try {
            int result = answerDAO.updateAnswer(dto);
            if (result > 0) isSuccess = true;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return isSuccess;
    }
}