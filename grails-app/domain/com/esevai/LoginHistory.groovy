package com.esevai

class LoginHistory implements Serializable {

    static mapping = {
        table 'login_history'
    }

    User user
    String eventType
    String ipAddress
    String userAgent
    Boolean success = false
    Date dateCreated

    static constraints = {
        eventType blank: false
        ipAddress nullable: true
        userAgent nullable: true
        success nullable: false
    }
}
