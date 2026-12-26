package com.esevai

class JobOrder implements Serializable {

    static mapping = {
        table 'job_order'
        customFieldsJson sqlType: 'text'
    }

    String jobNumber
    String transactionNumber
    String businessType
    String customerName
    String customerMobile
    String serviceName
    String paperSize
    String printSide
    String colorMode
    Integer quantity
    BigDecimal unitPrice
    BigDecimal feeAmount = 0.00
    String priority = 'NORMAL' // 'NORMAL', 'URGENT'
    String status = 'PENDING'  // 'PENDING', 'IN_PROGRESS', 'PAYMENT_PENDING', 'PAYMENT_IN_PROGRESS', 'COMPLETED', 'CANCELLED'
    String remarks
    String customFieldsJson
    Boolean active = true

    User createdBy
    String createdByName

    Date dateCreated
    Date lastUpdated

    static constraints = {
        jobNumber blank: false, unique: true
        transactionNumber nullable: true, blank: true, maxSize: 40
        businessType nullable: true, blank: false, maxSize: 60
        customerName nullable: true, blank: true, maxSize: 150
        customerMobile nullable: true, blank: true, maxSize: 20
        serviceName blank: false, maxSize: 180
        paperSize nullable: true, blank: true, maxSize: 30
        printSide nullable: true, blank: true, maxSize: 30
        colorMode nullable: true, blank: true, maxSize: 30
        quantity nullable: true, min: 1
        unitPrice nullable: true, min: 0.0
        feeAmount nullable: false, min: 0.0
        priority inList: ['NORMAL', 'URGENT']
        status inList: ['PENDING', 'IN_PROGRESS', 'PAYMENT_PENDING', 'PAYMENT_IN_PROGRESS', 'COMPLETED', 'CANCELLED']
        remarks nullable: true, maxSize: 500
        customFieldsJson nullable: true, blank: true
        createdBy nullable: true
        createdByName nullable: true, maxSize: 120
        active nullable: true
    }
}
