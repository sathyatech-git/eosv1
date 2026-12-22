package com.esevai

class BusinessJobMapping implements Serializable {

    static mapping = {
        table 'business_job_mapping'
    }

    BusinessTypeConfig businessType
    JobNameConfig jobName
    BigDecimal serviceRate
    String routingType
    EsevaiMayyam mayyam
    String partnerName
    BigDecimal partyRate
    BigDecimal serviceCharge
    Boolean gstApplied
    Boolean routingConfigured = false
    BigDecimal sgstPercent
    BigDecimal igstPercent
    BigDecimal cgstPercent
    Integer displayOrder = 1
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        businessType nullable: false
        jobName nullable: false, unique: 'businessType'
        serviceRate nullable: true, min: 0.0
        routingType nullable: true, inList: ['INSOURCE', 'OUTSOURCE']
        mayyam nullable: true
        partnerName nullable: true, blank: true, maxSize: 160
        partyRate nullable: true, min: 0.0
        serviceCharge nullable: true, min: 0.0
        gstApplied nullable: true
        routingConfigured nullable: true
        sgstPercent nullable: true, min: 0.0
        igstPercent nullable: true, min: 0.0
        cgstPercent nullable: true, min: 0.0
        displayOrder nullable: false
        active nullable: false
    }
}
