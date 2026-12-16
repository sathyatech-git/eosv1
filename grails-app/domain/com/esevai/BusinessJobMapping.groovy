package com.esevai

class BusinessJobMapping implements Serializable {

    static mapping = {
        table 'business_job_mapping'
    }

    BusinessTypeConfig businessType
    JobNameConfig jobName
    Integer displayOrder = 1
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        businessType nullable: false
        jobName nullable: false, unique: 'businessType'
        displayOrder nullable: false
        active nullable: false
    }
}
