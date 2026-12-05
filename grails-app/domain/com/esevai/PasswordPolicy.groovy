package com.esevai

class PasswordPolicy implements Serializable {

    static mapping = {
        table 'password_policy'
    }

    Integer minLength = 8
    Boolean requireUppercase = true
    Boolean requireLowercase = true
    Boolean requireNumber = true
    Boolean requireSpecial = true
    Integer maxFailedAttempts = 5
    Integer lockMinutes = 15
    Integer expiryDays = 90
    Boolean active = true
    Date dateCreated
    Date lastUpdated
}
