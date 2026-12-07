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
    String status = 'ACTIVE' // 'ACTIVE', 'PENDING_APPROVAL', 'REJECTED', 'LOCKED', 'DISABLED'
    String userType = 'USER' // 'ADMIN' (Admin), 'USER' (Agent / E-Sevai Shop Owner), 'CUSTOMER' (Customer / Shop Staff)

    // Account Activation & Onboarding (Section 1 of Flowchart)
    String activationToken
    Date activationTokenExpiry
    Boolean isProfileCompleted = false

    // Security & 2FA / Session Timeout
    Boolean twoFactorEnabled = false
    String twoFactorMethod = 'EMAIL' // 'EMAIL', 'MOBILE'
    Boolean requireOtpOnLogin = false
    String loginOtp
    Date loginOtpExpiry
    Integer failedLoginAttempts = 0
    Date lastLogin
    Date lockedUntil

    // User Preferences
    String preferredLanguage = 'en'
    String themePreference = 'DARK' // 'DARK', 'LIGHT'

    Date dateCreated
    Date lastUpdated

    static belongsTo = [shop: ESevaiShop]
    static hasMany = [roles: Role]

    // Spring Security Core integration
    Set<Role> getAuthorities() {
        (UserRole.executeQuery('select ur.role from UserRole ur where ur.user = :u', [u: this]) ?: []) as Set<Role>
    }

    boolean isEnabled() {
        status == 'ACTIVE'
    }

    boolean isAccountExpired() {
        false
    }

    boolean isAccountLocked() {
        status == 'LOCKED'
    }

    boolean isPasswordExpired() {
        false
    }

    boolean isAdmin() {
        if (username == 'admin' || userType == 'ADMIN') return true
        if (userType) return false
        authorities.any { it.name == 'ADMIN' || it.authority == 'ROLE_ADMIN' }
    }

    boolean isShopOwner() {
        if (userType == 'USER') return true
        if (userType) return false
        authorities.any { it.name == 'USER' || it.authority == 'ROLE_USER' }
    }

    boolean isEmployee() {
        if (userType == 'CUSTOMER') return true
        if (userType) return false
        authorities.any { it.name == 'CUSTOMER' || it.authority == 'ROLE_CUSTOMER' }
    }

    boolean isCustomer() {
        userType == 'CUSTOMER' && !shop
    }

    static constraints = {
        username blank: false, unique: true
        passwordHash nullable: true
        fullName nullable: true
        email nullable: true, email: true
        mobile nullable: true
        status inList: ['ACTIVE', 'PENDING_APPROVAL', 'REJECTED', 'LOCKED', 'DISABLED']
        userType inList: ['ADMIN', 'USER', 'CUSTOMER']
        shop nullable: true
        activationToken nullable: true
        activationTokenExpiry nullable: true
        isProfileCompleted nullable: true
        twoFactorEnabled nullable: true
        twoFactorMethod nullable: true
        requireOtpOnLogin nullable: true
        loginOtp nullable: true
        loginOtpExpiry nullable: true
        failedLoginAttempts nullable: true
        lastLogin nullable: true
        lockedUntil nullable: true
        preferredLanguage nullable: true
        themePreference nullable: true
    }
}
