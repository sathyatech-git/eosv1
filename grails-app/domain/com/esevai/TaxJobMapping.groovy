package com.esevai

class TaxJobMapping implements Serializable {

    static mapping = {
        table 'tax_job_mapping'
    }

    TaxNameConfig taxName
    BusinessTypeConfig businessType
    JobNameConfig jobName
    BigDecimal sgstPercent = 0.00
    BigDecimal cgstPercent = 0.00
    BigDecimal igstPercent = 0.00
    BigDecimal taxPercent = 0.00
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        taxName nullable: true
        businessType nullable: true
        jobName nullable: false, unique: ['taxName', 'businessType']
        sgstPercent nullable: false, min: 0.0, max: 100.0
        cgstPercent nullable: false, min: 0.0, max: 100.0
        igstPercent nullable: false, min: 0.0, max: 100.0
        taxPercent nullable: false, min: 0.0, max: 100.0
        active nullable: true
    }
}
