package com.esevai

class PartyJobMapping {

    PartyDetail party
    JobNameConfig jobNameConfig
    Date dateCreated

    static constraints = {
        party nullable: false
        jobNameConfig nullable: false, unique: 'party'
    }

    static mapping = {
        table 'party_job_mapping'
    }
}
