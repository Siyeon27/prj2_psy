package dao;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dto.CreditProductDTO;
import getconnection.GetConnection;

public class CreditProductDAO {
    private static CreditProductDAO instance;

    private CreditProductDAO() {}

    public static CreditProductDAO getInstance() {
        if (instance == null) {
            instance = new CreditProductDAO();
        }
        return instance;
    }

    /**
     * 판매 중인 크레딧 상품 목록 조회 (가격 낮은 순)
     */
    public List<CreditProductDTO> selectProductList() throws SQLException, IOException {
        List<CreditProductDTO> list = new ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        GetConnection db = GetConnection.getInstance();

        try {
            con = db.getConn();
            String sql = "SELECT product_id, name, price, amount FROM CREDIT_PRODUCT ORDER BY price ASC";
            pstmt = con.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                CreditProductDTO dto = new CreditProductDTO();
                dto.setProductId(rs.getInt("product_id"));
                dto.setName(rs.getString("name"));
                dto.setPrice(rs.getInt("price"));
                dto.setAmount(rs.getInt("amount"));
                list.add(dto);
            }
        } finally {
            db.dbClose(con, pstmt, rs);
        }
        return list;
    }
}