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
        displayOrder nullable: false
        active nullable: false
    }
}
