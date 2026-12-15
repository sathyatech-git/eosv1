package com.esevai

class JobNameConfig implements Serializable {

    static mapping = {
        table 'job_name_config'
    }

    static belongsTo = [businessType: BusinessTypeConfig]
    static hasMany = [fields: JobFieldConfig]

    String code
    String label
    String description
    BigDecimal defaultFee = 20.00
    String routingType = 'INSOURCE' // 'INSOURCE' or 'OUTSOURCE'
    String partnerName
    BigDecimal serviceCharge = 0.00
    BigDecimal partyRate = 0.00
    Boolean gstApplied = false
    Boolean routingConfigured = false
    BigDecimal sgstPercent = 0.00
    BigDecimal igstPercent = 0.00
    BigDecimal cgstPercent = 0.00
    Integer displayOrder = 1
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        businessType nullable: true
        code blank: false, maxSize: 80
        label blank: false, maxSize: 120
        description nullable: true, blank: true, maxSize: 160
        defaultFee nullable: false, min: 0.0
        routingType blank: false, inList: ['INSOURCE', 'OUTSOURCE']
        partnerName nullable: true, blank: true, maxSize: 160
        serviceCharge nullable: true, min: 0.0
        partyRate nullable: true, min: 0.0
        gstApplied nullable: true
        routingConfigured nullable: true
        sgstPercent nullable: true, min: 0.0
        igstPercent nullable: true, min: 0.0
        cgstPercent nullable: true, min: 0.0
        displayOrder nullable: false
        active nullable: false
    }
}
