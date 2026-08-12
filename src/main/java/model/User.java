package model;

import java.util.Date;

public class User {
    private String username;
    private String role;
    private String fullName;
    private String phone;
    private String email;
    private Date dob;
    private int borrowedCount; // tổng sách đang mượn
    private String cardNumber;

    // getters + setters
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public Date getDob() { return dob; }
    public void setDob(Date dob) { this.dob = dob; }
    public int getBorrowedCount() { return borrowedCount; }
    public void setBorrowedCount(int borrowedCount) { this.borrowedCount = borrowedCount; }
    public String getCardNumber(){ return cardNumber; }
    public void setCardNumber(String cardNumber){ this.cardNumber = cardNumber; }
}