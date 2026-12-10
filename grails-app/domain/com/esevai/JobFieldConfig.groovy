package com.esevai

class JobFieldConfig implements Serializable {

    static mapping = {
        table 'job_field_config'
    }

    static belongsTo = [jobName: JobNameConfig]

    String fieldKey
    String fieldLabel
    String fieldType = 'TEXT'
    String placeholder
    String optionsCsv
    String defaultValue
    Boolean required = false
    Integer displayOrder = 1
    Boolean active = true

    Date dateCreated
    Date lastUpdated

    static constraints = {
        jobName nullable: false
        fieldKey blank: false, maxSize: 60
        fieldLabel blank: false, maxSize: 100
        fieldType blank: false, inList: ['TEXT', 'NUMBER', 'TEL', 'DATE', 'SELECT', 'TEXTAREA']
        placeholder nullable: true, blank: true, maxSize: 160
        optionsCsv nullable: true, blank: true, maxSize: 500
        defaultValue nullable: true, blank: true, maxSize: 160
        required nullable: false
        displayOrder nullable: false
        active nullable: false
    }
}
