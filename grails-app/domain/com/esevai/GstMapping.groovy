package com.esevai

class GstMapping implements Serializable {

    static mapping = {
        table 'gst_mapping'
    }

    String code
    String name
    String sacHsnCode
    BigDecimal gstPercent = 0.00
    BigDecimal cgstPercent = 0.00
    BigDecimal sgstPercent = 0.00
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        code blank: false, unique: true, maxSize: 40
        name blank: false, maxSize: 120
        sacHsnCode nullable: true, maxSize: 30
        gstPercent nullable: false, min: 0.0
        cgstPercent nullable: false, min: 0.0
        sgstPercent nullable: false, min: 0.0
        active nullable: false
    }
}
