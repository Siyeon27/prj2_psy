package dto;

public class CreditProductDTO {
    private int productId;  // 상품 ID
    private String name;    // 상품명
    private int price;      // 결제 금액 (원)
    private int amount;     // 충전되는 크레딧 (C)

    public CreditProductDTO() {}

    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public int getPrice() { return price; }
    public void setPrice(int price) { this.price = price; }

    public int getAmount() { return amount; }
    public void setAmount(int amount) { this.amount = amount; }
}