package com.esevai

class ThirdParty implements Serializable {

    static mapping = {
        table 'third_party'
    }

    String code
    String name
    String partyType = 'ESEVAI_OWNER' // 'ESEVAI_OWNER', 'GOVT_PORTAL', 'AGENCY', 'PRINT_VENDOR'
    ESevaiShop linkedShop
    Integer priorityOrder = 10
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        code blank: false, unique: true, maxSize: 60
        name blank: false, maxSize: 160
        partyType inList: ['ESEVAI_OWNER', 'GOVT_PORTAL', 'AGENCY', 'PRINT_VENDOR']
        linkedShop nullable: true
        priorityOrder nullable: false, min: 1
        active nullable: false
    }
}
