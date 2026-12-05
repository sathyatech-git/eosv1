package com.esevai

import grails.gorm.transactions.Transactional

@Transactional
class AuthService {

    UserService userService

    /**
     * Authenticates credentials and validates role status.
     * Respects Section 1 & 2 of the Integrated Application Flowchart.
     */
    Map authenticate(String identifier, String password, String ipAddress = null, String userAgent = null) {
        String trimmed = identifier?.trim()
        if (!trimmed || !password) {
            return [success: false, message: 'Please enter both username/email and password.']
        }

        User user = User.findByUsername(trimmed) ?: User.findByEmail(trimmed)
        if (!user) {
            return [success: false, message: 'Invalid username or password.']
        }

        // Approval gatekeeper (Section 1 of Flowchart)
        if (user.status == 'PENDING_APPROVAL') {
            return [
                success: false,
                message: 'Your E-Sevai shop registration is currently PENDING Admin Approval. You will receive an alert once activated.'
            ]
        }

        if (user.status == 'REJECTED') {
            return [
                success: false,
                message: 'Your registration was rejected by the administrator. Please contact support.'
            ]
        }

        if (user.status == 'DISABLED') {
            return [success: false, message: 'This account has been disabled. Please contact support.']
        }

        if (user.status == 'LOCKED') {
            if (user.lockedUntil && user.lockedUntil > new Date()) {
                return [success: false, message: 'Account is temporarily locked due to multiple failed login attempts. Please try again later.']
            } else {
                user.status = 'ACTIVE'
                user.failedLoginAttempts = 0
                user.lockedUntil = null
            }
        }

        boolean valid = userService.verifyPassword(password, user.passwordHash)

        if (valid) {
            user.failedLoginAttempts = 0
            user.lastLogin = new Date()
            user.save(flush: true)

            new LoginHistory(
                user: user,
                eventType: 'LOGIN',
                ipAddress: ipAddress,
                userAgent: userAgent,
                success: true
            ).save(flush: true)

            new AuditLog(
                user: user,
                action: 'USER_LOGIN',
                entityName: 'User',
                entityId: user.id,
                details: "User [${user.username}] (${user.userType}) logged in successfully.",
                ipAddress: ipAddress
            ).save(flush: true)

            return [success: true, user: user]
        } else {
            user.failedLoginAttempts = (user.failedLoginAttempts ?: 0) + 1
            if (user.failedLoginAttempts >= 5) {
                user.status = 'LOCKED'
                user.lockedUntil = new Date(System.currentTimeMillis() + (15 * 60 * 1000))
            }
            user.save(flush: true)

            new LoginHistory(
                user: user,
                eventType: 'LOGIN_FAILURE',
                ipAddress: ipAddress,
                userAgent: userAgent,
                success: false
            ).save(flush: true)

            return [success: false, message: 'Invalid username or password.']
        }
    }
}
