package com.esevai

class BusinessTypeConfig implements Serializable {

    static mapping = {
        table 'business_type'
    }

    String code
    String label
    String subLabel
    String icon = 'bi-briefcase-fill'
    Boolean requiresCustomer = false
    Boolean showCustomerOptional = false
    Boolean usesQuantity = false
    BigDecimal defaultFee = 0.00
    Integer displayOrder = 100
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        code blank: false, unique: true, maxSize: 60
        label blank: false, maxSize: 80
        subLabel nullable: true, blank: true, maxSize: 120
        icon blank: false, maxSize: 60
        requiresCustomer nullable: false
        showCustomerOptional nullable: false
        usesQuantity nullable: false
        defaultFee nullable: false, min: 0.0
        displayOrder nullable: false
        active nullable: false
    }
}
