package com.esevai

class JobOrderPayment {
    String transactionNumber
    String customerName
    String customerMobile
    BigDecimal payableAmount = 0.00
    BigDecimal paidAmount = 0.00
    BigDecimal crAmount = 0.00
    BigDecimal drAmount = 0.00
    String paymentMode = 'CASH'
    String paymentStatus = 'PENDING'
    String referenceNumber
    String notes
    String cashBreakdownJson
    Boolean active = true
    Date dateCreated
    Date lastUpdated

    static constraints = {
        transactionNumber blank: false, maxSize: 40
        customerName nullable: true, maxSize: 120
        customerMobile nullable: true, maxSize: 20
        payableAmount min: 0.00
        paidAmount min: 0.00
        crAmount nullable: true, min: 0.00
        drAmount nullable: true, min: 0.00
        paymentMode nullable: true, inList: ['CASH', 'UPI', 'UPI_CASH', 'CARD', 'BANK_TRANSFER', 'PENDING']
        paymentStatus blank: false, inList: ['PENDING', 'PARTIAL', 'PAID']
        referenceNumber nullable: true, maxSize: 80
        notes nullable: true, maxSize: 500
        cashBreakdownJson nullable: true, maxSize: 4000
        active nullable: true
    }

    static mapping = {
        table 'job_order_payment'
        payableAmount scale: 2
        paidAmount scale: 2
        crAmount scale: 2
        drAmount scale: 2
        cashBreakdownJson sqlType: 'text'
    }
}
