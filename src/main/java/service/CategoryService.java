package service;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import dao.CategoryDAO;
import dto.CategoryDTO;

public class CategoryService {
    private static CategoryService cs;

    private CategoryService() {
    }

    public static CategoryService getInstance() {
        if (cs == null) {
            cs = new CategoryService();
        }
        return cs;
    }
    
    /**
     * 포함된거 조회
     */
    public String getProductListString(int categoryId) {
        StringBuilder sb = new StringBuilder();
        try {
            List<String> list = CategoryDAO.getInstance().selectProductNamesByCategory(categoryId);
            
            if (list == null || list.isEmpty()) {
                return "해당 카테고리에 등록된 상품이 없습니다.";
            }

            for (String title : list) {
                sb.append("- ").append(title).append("\n");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return "데이터 로드 중 오류가 발생했습니다.";
        }
        return sb.toString();
    }
    /**
     * 전체 카테고리 목록 조회
     * @throws IOException 
     */
    public List<CategoryDTO> findAllCategories() throws IOException {
        List<CategoryDTO> list = null;
        CategoryDAO cDAO = CategoryDAO.getInstance();
        try {
            list = cDAO.selectAll();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * 카테고리 등록 또는 수정
     */
    public boolean saveCategory(CategoryDTO cDTO) {
        CategoryDAO cDAO = CategoryDAO.getInstance();
        boolean result = false; 
        
        try {
            if (cDTO.getCategoryId() == 0) { 
            	result = cDAO.insertCategory(cDTO);
            } else { 
            	result = cDAO.updateCategory(cDTO) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return result;
    }

    /**
     * 카테고리 삭제
     */
    public boolean removeCategory(int categoryId) {
        CategoryDAO cDAO = CategoryDAO.getInstance();
        int result = 0;
        try {
            result = cDAO.deleteCategory(categoryId);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result > 0;
    }
}