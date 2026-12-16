package com.esevai

class Admin implements Serializable {

    static mapping = {
        table 'admin'
    }

    String username
    String passwordHash
    String fullName
    String email
    String mobile
    String status = 'ACTIVE' // 'ACTIVE', 'LOCKED', 'DISABLED'
    Integer failedLoginAttempts = 0
    Date lockedUntil
    Date lastLogin

    Date dateCreated
    Date lastUpdated

    boolean isAdmin() { true }
    boolean isShopOwner() { false }
    boolean isEmployee() { false }
    String getUserType() { 'ADMIN' }

    static constraints = {
        username blank: false, unique: true, maxSize: 120
        passwordHash blank: false
        fullName nullable: true, maxSize: 120
        email nullable: true, email: true, maxSize: 150
        mobile nullable: true, maxSize: 20
        status inList: ['ACTIVE', 'LOCKED', 'DISABLED']
        failedLoginAttempts nullable: true
        lockedUntil nullable: true
        lastLogin nullable: true
    }
}
