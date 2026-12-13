package com.esevai

class PriceMaster {

    JobNameConfig jobNameConfig
    BigDecimal fixRate = 0.00
    BigDecimal gstPercent = 0.00
    BigDecimal gstValue = 0.00
    BigDecimal cgst = 0.00
    BigDecimal sgst = 0.00
    BigDecimal igst = 0.00
    BigDecimal grandTotal = 0.00
    Boolean active = true
    Date dateCreated
    Date lastUpdated

    static constraints = {
        jobNameConfig nullable: false, unique: true
        fixRate nullable: false, min: 0.0
        gstPercent nullable: false, min: 0.0, max: 100.0
        gstValue nullable: false, min: 0.0
        cgst nullable: false, min: 0.0
        sgst nullable: false, min: 0.0
        igst nullable: false, min: 0.0
        grandTotal nullable: false, min: 0.0
        active nullable: false
    }

    static mapping = {
        table 'price_master'
    }
}
