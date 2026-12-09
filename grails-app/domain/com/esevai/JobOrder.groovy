package com.esevai

class JobOrder implements Serializable {

    static mapping = {
        table 'job_order'
    }

    String jobNumber
    String businessType = 'E_SEVAI' // 'E_SEVAI', 'XEROX_PRINT', 'SCAN_DTP', 'ONLINE_APPLICATION'
    String customerName
    String customerMobile
    String serviceName
    Integer quantity
    BigDecimal unitPrice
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
        businessType nullable: true, inList: ['E_SEVAI', 'XEROX_PRINT', 'SCAN_DTP', 'ONLINE_APPLICATION']
        customerName nullable: true, blank: true, maxSize: 150
        customerMobile nullable: true, blank: true, maxSize: 20
        serviceName blank: false, maxSize: 180
        quantity nullable: true, min: 1
        unitPrice nullable: true, min: 0.0
        feeAmount nullable: false, min: 0.0
        priority inList: ['NORMAL', 'URGENT']
        status inList: ['PENDING', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED']
        remarks nullable: true, maxSize: 500
        shop nullable: true
        createdBy nullable: false
    }
}
