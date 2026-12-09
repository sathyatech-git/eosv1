package com.esevai

class ServiceRateMapping implements Serializable {

    static mapping = {
        table 'service_rate_mapping'
    }

    String businessType // 'E_SEVAI', 'XEROX_PRINT', 'SCAN_DTP', 'ONLINE_APPLICATION'
    String serviceName
    ThirdParty thirdParty
    BigDecimal basePrice = 0.00
    BigDecimal serviceCharge = 0.00
    GstMapping gstMapping
    Boolean usesQuantity = false
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        businessType inList: ['E_SEVAI', 'XEROX_PRINT', 'SCAN_DTP', 'ONLINE_APPLICATION']
        serviceName blank: false, maxSize: 180
        thirdParty nullable: true
        basePrice nullable: false, min: 0.0
        serviceCharge nullable: false, min: 0.0
        gstMapping nullable: false
        usesQuantity nullable: false
        active nullable: false
    }
}
