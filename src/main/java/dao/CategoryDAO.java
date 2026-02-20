package dao;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dto.CategoryDTO;
import getconnection.GetConnection;

public class CategoryDAO {
    
    private static CategoryDAO cDAO;
    
    private CategoryDAO() { }
    
    public static CategoryDAO getInstance() {
        if(cDAO == null) {
            cDAO = new CategoryDAO();
        }
        return cDAO;
    }//getInstance
    
    public List<CategoryDTO> selectAll() throws SQLException, IOException {
        List<CategoryDTO> list = new ArrayList<>();
        
        GetConnection db = GetConnection.getInstance();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            con = db.getConn();
            
            String selectAllCategorySql = "select * from category order by category_id asc";
            
            pstmt = con.prepareStatement(selectAllCategorySql);
            rs = pstmt.executeQuery();
            
            while(rs.next()) {
                CategoryDTO dto = new CategoryDTO(
                    rs.getInt("category_id"),
                    rs.getString("category_name")
                );
                list.add(dto);
            }
        } finally {
        	db.dbClose(con, pstmt, rs);
        }
        return list;
    }//selectAll
    
	/**
	 * 특정 카테고리에 속한 상품명 목록 조회
	 */
	public List<String> selectProductNamesByCategory(int categoryId) throws SQLException {
		List<String> list = new ArrayList<>();
		GetConnection gc = GetConnection.getInstance();
		Connection con = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			con = gc.getConn();
			String sql = "SELECT TITLE FROM IMAGE WHERE CATEGORY_ID = ?";
			
			pstmt = con.prepareStatement(sql);
			pstmt.setInt(1, categoryId);
			rs = pstmt.executeQuery();

			while (rs.next()) {
				list.add(rs.getString("TITLE"));
			}
		} catch (IOException e) {
			e.printStackTrace();
		} finally {
			gc.dbClose(con, pstmt, rs);
		}
		return list;
	}
	
	/**
	 * 카테고리 추가 
	 */
	public boolean insertCategory(CategoryDTO cDTO) {
		GetConnection gc = GetConnection.getInstance();
		Connection con = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		int nextId = 1;

		try {
			con = gc.getConn();
			
			// 1. 현재 가장 큰 ID 값을 조회
			String maxIndex = "SELECT NVL(MAX(category_id), 0) FROM category";
			pstmt = con.prepareStatement(maxIndex);
			rs = pstmt.executeQuery();
			if(rs.next()) {
				nextId = rs.getInt(1) + 1; 
			}
			pstmt.close(); // 다음 쿼리를 위해 닫기

			// 2. INSERT 실행
			String sql = "INSERT INTO category (category_id, category_name) VALUES (?, ?)";
			pstmt = con.prepareStatement(sql);
			pstmt.setInt(1, nextId);
			pstmt.setString(2, cDTO.getCategoryName());
			
			return pstmt.executeUpdate() == 1;
			
		} catch (SQLException | IOException e) {
			e.printStackTrace();
		} finally {
			try {
				gc.dbClose(con, pstmt, rs);
			} catch (SQLException e) {
				e.printStackTrace();
			} 
		}
		return false;
	}
	
	/**
	 * 카테고리명 수정
	 */
	public int updateCategory(CategoryDTO cDTO) throws SQLException {
		int result = 0;
		GetConnection gc = GetConnection.getInstance();
		Connection con = null;
		PreparedStatement pstmt = null;

		try {
			con = gc.getConn();
			String sql = "UPDATE category SET category_name = ? WHERE category_id = ?";
			
			pstmt = con.prepareStatement(sql);
			pstmt.setString(1, cDTO.getCategoryName());
			pstmt.setInt(2, cDTO.getCategoryId()); 
			
			result = pstmt.executeUpdate();
		} catch (IOException e) {
			e.printStackTrace();
		} finally {
			gc.dbClose(con, pstmt, null); 
		}
		return result;
	}
	
	/**
	 * 카테고리 삭제
	 */
	public int deleteCategory(int categoryId) throws SQLException {
		int result = 0;
		GetConnection gc = GetConnection.getInstance();
		Connection con = null;
		PreparedStatement pstmt = null;

		try {
			con = gc.getConn();
			String sql = "DELETE FROM category WHERE category_id = ?"; 

			pstmt = con.prepareStatement(sql);
			pstmt.setInt(1, categoryId); 
			
			result = pstmt.executeUpdate();
		} catch (IOException e) {
			e.printStackTrace();
		} finally {
			gc.dbClose(con, pstmt, null); 
		}
		return result;
	}
	
	public List<CategoryDTO> selectCategoryList() throws SQLException {
		List<CategoryDTO> list = new ArrayList<CategoryDTO>();
		GetConnection gc = GetConnection.getInstance();
		Connection con = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null; 

		try {
			con = gc.getConn(); 
				String sql = "SELECT category_id, category_name FROM category";

			pstmt = con.prepareStatement(sql);
			rs = pstmt.executeQuery(); 

			while (rs.next()) {
				CategoryDTO cDTO = new CategoryDTO();
				cDTO.setCategoryId(rs.getInt("CATEGORY_id")); 
				cDTO.setCategoryName(rs.getString("CATEGORY_NAME"));
				list.add(cDTO);
			}
		} catch (IOException e) {
			e.printStackTrace();
		} finally {
			gc.dbClose(con, pstmt, rs); 
		}
		return list;
	}
    
	
}