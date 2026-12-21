package com.esevai

import grails.core.GrailsApplication
import grails.util.Holders
import org.grails.orm.hibernate.HibernateDatastore
import org.hibernate.boot.Metadata
import org.hibernate.boot.registry.StandardServiceRegistry
import org.hibernate.boot.registry.StandardServiceRegistryBuilder
import org.hibernate.tool.hbm2ddl.SchemaUpdate
import org.hibernate.tool.schema.TargetType

import javax.sql.DataSource
import java.sql.Connection
import java.sql.DriverManager
import java.sql.SQLException
import java.sql.Statement
import java.util.EnumSet
import java.util.regex.Matcher
import java.util.regex.Pattern

class DatabaseRecoveryService {

    static transactional = false

    private static final Pattern MYSQL_URL_PATTERN = Pattern.compile('^(jdbc:mysql://[^/?]+)/(?:([^/?]+))(\\?.*)?$')
    private static final Pattern SAFE_DB_NAME_PATTERN = Pattern.compile('^[A-Za-z0-9_$-]+$')

    GrailsApplication grailsApplication
    DataSource dataSource
    HibernateDatastore hibernateDatastore
    UserService userService
    BusinessTypeService businessTypeService

    boolean isMissingSchemaError(Throwable ex) {
        Throwable cur = ex
        int depth = 0
        while (cur != null && depth < 12) {
            if (cur instanceof SQLException) {
                SQLException sqlEx = (SQLException) cur
                if (sqlEx.errorCode == 1049 || sqlEx.errorCode == 1146 || sqlEx.SQLState == '42S02') {
                    return true
                }
            }
            String msg = (cur.message ?: '').toLowerCase()
            if (msg.contains('unknown database') || (msg.contains('table') && msg.contains("doesn't exist"))) {
                return true
            }
            cur = cur.cause
            depth++
        }
        return false
    }

    synchronized boolean recoverSchema() {
        Map connInfo = resolveJdbcSettings()
        String fullUrl = connInfo.url as String
        String username = connInfo.username as String
        String password = connInfo.password as String

        if (!fullUrl || !fullUrl.startsWith('jdbc:mysql://')) {
            log.warn('Schema recovery skipped: datasource URL is not MySQL.')
            return false
        }

        Matcher m = MYSQL_URL_PATTERN.matcher(fullUrl)
        if (!m.matches()) {
            log.warn('Schema recovery skipped: unable to parse MySQL JDBC URL.')
            return false
        }

        String hostPart = m.group(1)
        String dbName = m.group(2)
        String queryPart = m.group(3) ?: ''
        if (!dbName || !SAFE_DB_NAME_PATTERN.matcher(dbName).matches()) {
            log.warn("Schema recovery skipped: invalid database name '${dbName}'.")
            return false
        }

        String serverUrl = "${hostPart}/${queryPart}"
        try {
            Class.forName('com.mysql.cj.jdbc.Driver')
            Connection serverConn = DriverManager.getConnection(serverUrl, username, password)
            try {
                Statement stmt = serverConn.createStatement()
                try {
                    stmt.executeUpdate("CREATE DATABASE IF NOT EXISTS `${dbName}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
                } finally {
                    stmt.close()
                }
            } finally {
                serverConn.close()
            }

            evictStalePoolConnections()

            Metadata metadata = resolveHibernateMetadata()
            if (metadata != null) {
                StandardServiceRegistry serviceRegistry = new StandardServiceRegistryBuilder()
                    .applySetting('hibernate.dialect', 'org.hibernate.dialect.MySQL8Dialect')
                    .applySetting('hibernate.connection.driver_class', 'com.mysql.cj.jdbc.Driver')
                    .applySetting('hibernate.connection.url', fullUrl)
                    .applySetting('hibernate.connection.username', username)
                    .applySetting('hibernate.connection.password', password)
                    .build()
                try {
                    new SchemaUpdate()
                        .setHaltOnError(false)
                        .execute(EnumSet.of(TargetType.DATABASE), metadata, serviceRegistry)
                } finally {
                    StandardServiceRegistryBuilder.destroy(serviceRegistry)
                }
            }

            evictStalePoolConnections()

            Admin.withNewSession {
                Admin.withTransaction {
                    ensureDefaultData()
                }
            }
            log.info("Database schema '${dbName}' was recreated automatically.")
            return true
        } catch (Exception e) {
            log.error("Automatic database schema recovery failed for '${dbName}': ${e.message}", e)
            return false
        }
    }

    void ensureDefaultData() {
        if (!Admin.findByUsername('admin')) {
            new Admin(
                username: 'admin',
                fullName: 'Portal Administrator',
                email: 'admin@esevai.gov.in',
                mobile: '9876543210',
                passwordHash: userService.hashPassword('Admin@123'),
                status: 'ACTIVE',
                failedLoginAttempts: 0
            ).save(flush: true, failOnError: true)
        }

        if (MasterNameType.count() == 0) {
            [
                [typeKey: 'BUSINESS_TYPE', label: 'Business Type', icon: 'bi-briefcase-fill', placeholder: 'Enter Business Type name (e.g. Xerox, Printout)', scope: 'BUSINESS', handler: 'BUSINESS_TYPE', displayOrder: 1],
                [typeKey: 'JOB_NAME', label: 'Job Name', icon: 'bi-card-checklist', placeholder: 'Enter Job Name (e.g. Print Out, Xerox, Color, B/W, A0-A10)', scope: 'BUSINESS', handler: 'JOB_NAME', displayOrder: 2],
                [typeKey: 'TAX_TYPE', label: 'Tax Type', icon: 'bi-percent', placeholder: 'Enter Tax Type (e.g. GST, Normal Tax)', scope: 'TAX', handler: 'TAX_MASTER', displayOrder: 1],
                [typeKey: 'TAX_NAME', label: 'Tax Name', icon: 'bi-receipt', placeholder: 'Enter Tax Name (e.g. SGST + CGST, IGST, Service Tax, Cess)', scope: 'TAX', handler: 'TAX_MASTER', displayOrder: 2]
            ].each { Map row ->
                new MasterNameType(row + [active: true]).save(flush: true, failOnError: true)
            }
        }

        try {
            MasterNameType.withSession { session ->
                session.createNativeQuery("ALTER TABLE master_name_type MODIFY COLUMN version BIGINT NOT NULL DEFAULT 0").executeUpdate()
            }
        } catch (Exception ignored) {}

        businessTypeService.ensureSeeded()
    }

    boolean restoreAdminSessionIfApplicable(def session) {
        if (!session) return false
        boolean wasAdmin = (session.loggedInAdminId != null || session.isAdmin == true)
        if (!wasAdmin) {
            clearSessionAccount(session)
            return false
        }
        try {
            Admin admin = Admin.withNewSession { Admin.findByUsername('admin') }
            if (admin) {
                session.loggedInUser = admin
                session.loggedInAdminId = admin.id
                session.loggedInUserId = null
                session.isAdmin = true
                session.isShopOwner = false
                session.isEmployee = false
                session.userType = 'ADMIN'
                session.shop = null
                session.lastActiveTime = System.currentTimeMillis()
                return true
            }
        } catch (Exception ignored) {}
        clearSessionAccount(session)
        return false
    }

    void clearSessionAccount(def session) {
        if (!session) return
        try {
            ['loggedInUser', 'loggedInAdminId', 'loggedInUserId', 'isAdmin', 'isShopOwner', 'isEmployee', 'userType', 'shop', 'rememberMe'].each { String key ->
                session.removeAttribute(key)
            }
        } catch (Exception ignored) {}
    }

    private Metadata resolveHibernateMetadata() {
        try {
            def ds = hibernateDatastore ?: Holders.applicationContext?.getBean('hibernateDatastore')
            if (ds?.respondsTo('getMetadata')) {
                return ds.metadata as Metadata
            }
        } catch (Exception e) {
            log.warn("Unable to resolve Hibernate Metadata: ${e.message}")
        }
        return null
    }

    private void evictStalePoolConnections() {
        try {
            if (dataSource != null && dataSource.respondsTo('getHikariPoolMXBean')) {
                dataSource.hikariPoolMXBean?.softEvictConnections()
            }
        } catch (Exception ignored) {}
    }

    private Map resolveJdbcSettings() {
        String url = null
        String username = null
        String password = null
        try {
            if (dataSource != null) {
                if (dataSource.hasProperty('jdbcUrl') && dataSource.jdbcUrl) url = dataSource.jdbcUrl.toString()
                if (dataSource.hasProperty('username') && dataSource.username) username = dataSource.username.toString()
                if (dataSource.hasProperty('password') && dataSource.password != null) password = dataSource.password.toString()
            }
        } catch (Exception ignored) {}

        def cfg = grailsApplication?.config ?: Holders.config
        if (!url) url = cfg?.getProperty('dataSource.url', String)
        if (!username) username = cfg?.getProperty('dataSource.username', String) ?: 'root'
        if (password == null) password = cfg?.getProperty('dataSource.password', String) ?: ''
        return [url: url, username: username, password: password]
    }
}
