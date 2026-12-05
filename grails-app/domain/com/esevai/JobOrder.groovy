package com.esevai

class JobOrder implements Serializable {

    static mapping = {
        table 'job_order'
    }

    String jobNumber
    String customerName
    String customerMobile
    String serviceName
    BigDecimal feeAmount = 0.00
    String priority = 'NORMAL' // 'NORMAL', 'URGENT'
    String status = 'PENDING'  // 'PENDING', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED'
    String remarks

    ESevaiShop shop
    User createdBy

    Date dateCreated
    Date lastUpdated

    static constraints = {
        jobNumber blank: false, unique: true
        customerName blank: false, maxSize: 150
        customerMobile blank: false, maxSize: 20
        serviceName blank: false, maxSize: 180
        feeAmount nullable: false, min: 0.0
        priority inList: ['NORMAL', 'URGENT']
        status inList: ['PENDING', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED']
        remarks nullable: true, maxSize: 500
        shop nullable: true
        createdBy nullable: false
    }
}
