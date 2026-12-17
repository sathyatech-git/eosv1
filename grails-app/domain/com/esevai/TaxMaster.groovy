package com.esevai

class TaxMaster implements Serializable {

    static mapping = {
        table 'tax_master'
    }

    String taxCategory = 'GST' // 'GST' or 'NORMAL_TAX'
    String masterType = 'TAX_NAME' // 'TAX_TYPE' or 'TAX_NAME'
    TaxMaster mappedTaxType
    String taxName
    String description

    Date dateCreated
    Date lastUpdated

    static constraints = {
        taxCategory blank: false, inList: ['GST', 'NORMAL_TAX'], maxSize: 30
        masterType nullable: true, blank: false, inList: ['TAX_TYPE', 'TAX_NAME'], maxSize: 20
        mappedTaxType nullable: true
        taxName blank: false, unique: true, maxSize: 80
        description nullable: true, blank: true, maxSize: 160
    }
}
