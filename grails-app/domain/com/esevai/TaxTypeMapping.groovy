package com.esevai

class TaxTypeMapping implements Serializable {

    static mapping = {
        table 'tax_type_mapping'
    }

    TaxTypeConfig taxType
    TaxNameConfig taxName
    Integer displayOrder = 1
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        taxType nullable: false
        taxName nullable: false, unique: 'taxType'
        displayOrder nullable: false
        active nullable: false
    }
}
