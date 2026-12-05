package com.esevai

class AuditLog implements Serializable {

    static mapping = {
        table 'audit_log'
    }

    User user
    String action
    String entityName
    Long entityId
    String uri
    String httpMethod
    String details
    String ipAddress
    Date dateCreated

    static constraints = {
        user nullable: true
        action blank: false
        entityName nullable: true
        entityId nullable: true
        uri nullable: true
        httpMethod nullable: true
        details nullable: true, maxSize: 5000
        ipAddress nullable: true
    }
}
