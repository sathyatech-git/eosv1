package com.esevai

class TaxMaster implements Serializable {

    static mapping = {
        table 'tax_master'
    }

    String taxCategory = 'GST' // 'GST' or 'NORMAL_TAX'
    String taxName
    String description

    Date dateCreated
    Date lastUpdated

    static constraints = {
        taxCategory blank: false, inList: ['GST', 'NORMAL_TAX'], maxSize: 30
        taxName blank: false, unique: true, maxSize: 80
        description nullable: true, blank: true, maxSize: 160
    }
}
