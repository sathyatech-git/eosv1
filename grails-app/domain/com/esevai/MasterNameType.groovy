package com.esevai

class MasterNameType implements Serializable {

    static mapping = {
        table 'master_name_type'
    }

    String typeKey
    String label
    String icon = 'bi-tag-fill'
    String placeholder
    String scope = 'BUSINESS'
    String handler = 'BUSINESS_TYPE'
    Integer displayOrder = 1
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        typeKey blank: false, unique: true, maxSize: 60
        label blank: false, maxSize: 120
        icon nullable: true, maxSize: 60
        placeholder nullable: true, maxSize: 160
        scope inList: ['BUSINESS', 'TAX']
        handler inList: ['BUSINESS_TYPE', 'JOB_NAME', 'TAX_MASTER']
        displayOrder nullable: false
        active nullable: false
    }
}
