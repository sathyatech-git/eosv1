package com.esevai

class TaxNameConfig implements Serializable {

    static mapping = {
        table 'tax_name'
    }

    String code
    String label
    String taxCategory = 'GST' // 'GST' or 'NORMAL_TAX'
    String description
    Integer displayOrder = 1
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        code blank: false, unique: true, maxSize: 80
        label blank: false, maxSize: 120
        taxCategory blank: false, inList: ['GST', 'NORMAL_TAX'], maxSize: 30
        description nullable: true, blank: true, maxSize: 160
        displayOrder nullable: false
        active nullable: false
    }
}
