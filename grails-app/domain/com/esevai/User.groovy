package com.esevai

class User implements Serializable {

    static mapping = {
        table 'app_user'
    }

    String username
    String passwordHash
    String fullName
    String email
    String mobile
    String userType = 'USER' // 'USER' (Agent / E-Sevai Shop Owner), 'CUSTOMER' (Citizen / Customer)
    Boolean permitted = false
    String approvalStatus = 'PENDING' // 'PENDING', 'APPROVED', 'REJECTED'
    String status = 'PENDING_APPROVAL' // 'ACTIVE', 'PENDING_APPROVAL', 'REJECTED', 'LOCKED', 'DISABLED'

    // E-Sevai Center / Registration Details
    String shopName
    String shopCode
    String licenseNumber
    String address
    String district
    String pincode
    String subscriptionPlan = 'STANDARD'
    String rejectionReason
    String upiId

    Integer failedLoginAttempts = 0
    Date lockedUntil
    Date lastLogin

    Date dateCreated
    Date lastUpdated

    boolean isAdmin() { false }
    boolean isShopOwner() { userType == 'USER' }
    boolean isEmployee() { false }
    boolean isCustomer() { userType == 'CUSTOMER' }

    static constraints = {
        username blank: false, unique: true, maxSize: 150
        passwordHash nullable: true
        fullName nullable: true, maxSize: 120
        email nullable: true, email: true, maxSize: 150
        mobile nullable: true, maxSize: 20
        userType inList: ['USER', 'CUSTOMER']
        permitted nullable: false
        approvalStatus inList: ['PENDING', 'APPROVED', 'REJECTED']
        status inList: ['ACTIVE', 'PENDING_APPROVAL', 'REJECTED', 'LOCKED', 'DISABLED']
        shopName nullable: true, maxSize: 150
        shopCode nullable: true, unique: true, maxSize: 40
        licenseNumber nullable: true, maxSize: 80
        address nullable: true, maxSize: 400
        district nullable: true, maxSize: 80
        pincode nullable: true, maxSize: 12
        subscriptionPlan nullable: true, maxSize: 40
        rejectionReason nullable: true, maxSize: 400
        upiId nullable: true, maxSize: 120
        failedLoginAttempts nullable: true
        lockedUntil nullable: true
        lastLogin nullable: true
    }
}
