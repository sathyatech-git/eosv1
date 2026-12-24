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
    BigDecimal partyRate
    Boolean gstApplied
    Boolean routingConfigured = false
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
        partyRate nullable: true, min: 0.0
        gstApplied nullable: true
        routingConfigured nullable: true
        displayOrder nullable: false
        active nullable: false
    }
}
