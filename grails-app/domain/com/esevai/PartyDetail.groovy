package com.esevai

class PartyDetail {

    String partyName
    String contactPerson
    String mobileNumber
    String email
    String address
    String gstin
    String notes
    Boolean active = true
    Date dateCreated
    Date lastUpdated

    static constraints = {
        partyName blank: false, maxSize: 150
        contactPerson nullable: true, maxSize: 120
        mobileNumber blank: false, maxSize: 20
        email nullable: true, email: true, maxSize: 150
        address nullable: true, maxSize: 300
        gstin nullable: true, maxSize: 20
        notes nullable: true, maxSize: 500
        active nullable: false
    }

    static mapping = {
        table 'party_details'
        sort partyName: 'asc'
    }
}
