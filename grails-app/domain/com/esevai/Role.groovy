package com.esevai

class Role implements Serializable {

    static mapping = {
        table 'app_role'
    }

    String name
    String authority
    String description
    Date dateCreated
    Date lastUpdated

    String getAuthority() {
        authority ?: (name ? "ROLE_${name}" : null)
    }

    static hasMany = [users: User]

    static constraints = {
        name blank: false, unique: true
        authority nullable: true
        description nullable: true
    }
}
