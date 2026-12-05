package com.esevai

class ESevaiShop implements Serializable {

    static mapping = {
        table 'esevai_shop'
    }

    String shopName
    String shopCode
    String ownerName
    String licenseNumber
    String address
    String city
    String district
    String state = 'Tamil Nadu'
    String pincode
    String contactEmail
    String contactMobile

    // Onboarding & Subscription workflow fields (from Diagram Section 1)
    String subscriptionPlan = 'STANDARD' // 'BASIC', 'STANDARD', 'PREMIUM'
    String subscriptionStatus = 'PENDING' // 'PENDING', 'ACTIVE', 'EXPIRED'
    String approvalStatus = 'PENDING' // 'PENDING', 'APPROVED', 'REJECTED'
    String rejectionReason

    Date dateCreated
    Date lastUpdated

    static hasMany = [users: User]

    static constraints = {
        shopName blank: false
        shopCode blank: false, unique: true
        ownerName blank: false
        licenseNumber nullable: true
        address nullable: true
        city nullable: true
        district nullable: true
        state nullable: true
        pincode nullable: true
        contactEmail nullable: true, email: true
        contactMobile nullable: true
        subscriptionPlan inList: ['BASIC', 'STANDARD', 'PREMIUM'], nullable: true
        subscriptionStatus inList: ['PENDING', 'ACTIVE', 'EXPIRED']
        approvalStatus inList: ['PENDING', 'APPROVED', 'REJECTED']
        rejectionReason nullable: true, maxSize: 500
    }
}
