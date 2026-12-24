package com.esevai

class PriceDetail implements Serializable {

    static mapping = {
        table 'price_details'
    }

    BusinessTypeConfig businessType
    JobNameConfig jobName
    String routingType = 'INSOURCE'
    EsevaiMayyam mayyam
    String partyName
    BigDecimal serviceRate = 0.00
    BigDecimal partyRate = 0.00
    BigDecimal taxPercent = 0.00
    BigDecimal taxAmount = 0.00
    BigDecimal grandTotal = 0.00
    Boolean gstApplied = false
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        businessType nullable: true
        jobName nullable: false, unique: 'businessType'
        routingType blank: false, inList: ['INSOURCE', 'OUTSOURCE'], maxSize: 20
        mayyam nullable: true
        partyName nullable: true, blank: true, maxSize: 160
        serviceRate nullable: false, min: 0.0
        partyRate nullable: false, min: 0.0
        taxPercent nullable: false, min: 0.0
        taxAmount nullable: false, min: 0.0
        grandTotal nullable: false, min: 0.0
        gstApplied nullable: false
        active nullable: false
    }
}
