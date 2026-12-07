package com.esevai

import grails.gorm.transactions.Transactional
import org.hibernate.FetchMode
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec
import java.nio.charset.StandardCharsets
import java.security.MessageDigest
import java.util.Base64

@Transactional
class AuthService {

    private static final String REMEMBER_SECRET = 'EOS-Portal-RememberMe-HMAC-Key-2026!'

    UserService userService

    /**
     * Authenticates credentials and validates role status.
     * Respects Section 1 & 2 of the Integrated Application Flowchart.
     */
    Map authenticate(String identifier, String password, String ipAddress = null, String userAgent = null, String loginType = null) {
        String trimmed = identifier?.trim()
        if (!trimmed || !password) {
            return [success: false, message: 'Please enter both username/email and password.']
        }

        User user = User.findByUsername(trimmed) ?: User.findByEmail(trimmed)
        if (!user) {
            return [success: false, message: 'Invalid username or password.']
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

        if (!valid) {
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

        // Enforce Customer vs Agent login section (Admins can sign in from either section)
        String requestedPortal = loginType?.trim()?.toUpperCase()
        if (!user.isAdmin()) {
            if (requestedPortal == 'CUSTOMER' && user.userType == 'USER') {
                return [
                    success: false,
                    message: 'This account is registered as an Agent. Please sign in using the Agent Login section.'
                ]
            }
            if (requestedPortal == 'AGENT' && user.userType == 'CUSTOMER') {
                return [
                    success: false,
                    message: 'This account is registered as a Customer. Please sign in using the Customer Login section.'
                ]
            }
        }

        // Approval gatekeeper (Section 1 of Flowchart)
        if (user.status == 'PENDING_APPROVAL') {
            return [
                success: false,
                message: 'Your Agent shop registration is currently PENDING Admin Approval. You will receive an alert once activated.'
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
    }

    String generateRememberToken(User user, int maxAgeDays = 30) {
        if (!user?.id) return null
        long expiry = System.currentTimeMillis() + (maxAgeDays * 24L * 60L * 60L * 1000L)
        String signature = signRememberPayload(user.id, expiry, user.passwordHash ?: '')
        return "${user.id}:${expiry}:${signature}"
    }

    User validateRememberToken(String token) {
        if (!token) return null
        String[] parts = token.split(':')
        if (parts.length != 3) return null
        try {
            Long userId = Long.parseLong(parts[0])
            long expiry = Long.parseLong(parts[1])
            if (expiry < System.currentTimeMillis()) return null

            User user = User.createCriteria().get {
                idEq(userId)
                fetchMode('shop', FetchMode.JOIN)
            } as User
            if (!user || user.status != 'ACTIVE') return null

            String expected = signRememberPayload(user.id, expiry, user.passwordHash ?: '')
            if (MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8), parts[2].getBytes(StandardCharsets.UTF_8))) {
                return user
            }
        } catch (Exception ignored) {}
        return null
    }

    private String signRememberPayload(Long userId, long expiry, String passwordHash) {
        String payload = "${userId}:${expiry}:${passwordHash}"
        Mac mac = Mac.getInstance('HmacSHA256')
        mac.init(new SecretKeySpec(REMEMBER_SECRET.getBytes(StandardCharsets.UTF_8), 'HmacSHA256'))
        byte[] digest = mac.doFinal(payload.getBytes(StandardCharsets.UTF_8))
        return Base64.urlEncoder.withoutPadding().encodeToString(digest)
    }
}
