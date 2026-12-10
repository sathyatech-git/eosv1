package com.esevai

class BusinessTypeConfig implements Serializable {

    static mapping = {
        table 'business_type_config'
        servicesJson sqlType: 'text'
    }

    static hasMany = [jobNames: JobNameConfig]

    String code
    String label
    String subLabel
    String searchAlias
    String icon = 'bi-briefcase-fill'
    Boolean requiresCustomer = false
    Boolean showCustomerOptional = false
    Boolean usesQuantity = false
    BigDecimal defaultFee = 20.00
    String paperSizesCsv
    String defaultPaperSize
    String printSidesCsv
    String defaultPrintSide
    String colorModesCsv
    String defaultColorMode
    String servicesJson
    Integer displayOrder = 100
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        code blank: false, unique: true, maxSize: 60
        label blank: false, maxSize: 80
        subLabel nullable: true, blank: true, maxSize: 80
        searchAlias nullable: true, blank: true, maxSize: 80
        icon blank: false, maxSize: 60
        requiresCustomer nullable: false
        showCustomerOptional nullable: false
        usesQuantity nullable: false
        defaultFee nullable: false, min: 0.0
        paperSizesCsv nullable: true, blank: true, maxSize: 300
        defaultPaperSize nullable: true, blank: true, maxSize: 40
        printSidesCsv nullable: true, blank: true, maxSize: 120
        defaultPrintSide nullable: true, blank: true, maxSize: 40
        colorModesCsv nullable: true, blank: true, maxSize: 120
        defaultColorMode nullable: true, blank: true, maxSize: 40
        servicesJson nullable: true, blank: true
        displayOrder nullable: false
        active nullable: false
    }
}
