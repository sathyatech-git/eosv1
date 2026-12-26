package com.esevai

class EsevaiMayyam implements Serializable {

    static mapping = {
        table 'esevai_mayyam'
    }

    String mayyamType = 'OUTSOURCE' // 'INSOURCE' or 'OUTSOURCE'
    String partyName
    String contactPerson
    String mobileNumber
    String email
    String address
    String gstin
    String latitude
    String longitude
    String notes
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        mayyamType blank: false, inList: ['INSOURCE', 'OUTSOURCE'], maxSize: 20
        partyName blank: false, unique: true, maxSize: 150
        contactPerson nullable: true, blank: true, maxSize: 120
        mobileNumber nullable: true, blank: true, maxSize: 20
        email nullable: true, blank: true, maxSize: 150
        address nullable: true, blank: true, maxSize: 400
        gstin nullable: true, blank: true, maxSize: 30
        latitude nullable: true, blank: true, maxSize: 40
        longitude nullable: true, blank: true, maxSize: 40
        notes nullable: true, blank: true, maxSize: 300
        active nullable: false
    }
}
