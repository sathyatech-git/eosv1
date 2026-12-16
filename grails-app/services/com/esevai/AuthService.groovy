package com.esevai

import grails.gorm.transactions.Transactional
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
     * Authenticates Admin or User credentials against their respective tables.
     */
    Map authenticate(String identifier, String password, String ipAddress = null, String userAgent = null, String loginType = null) {
        String trimmed = identifier?.trim()
        if (!trimmed || !password) {
            return [success: false, message: 'Please enter both username/email and password.']
        }

        Admin admin = Admin.findByUsername(trimmed) ?: Admin.findByEmail(trimmed)
        if (admin) {
            return authenticateAdmin(admin, password)
        }

        User user = User.findByUsername(trimmed) ?: User.findByEmail(trimmed)
        if (!user) {
            return [success: false, message: 'Invalid username or password.']
        }

        return authenticateUser(user, password, loginType)
    }

    private Map authenticateAdmin(Admin admin, String password) {
        if (admin.status == 'LOCKED') {
            if (admin.lockedUntil && admin.lockedUntil > new Date()) {
                return [success: false, message: 'Account is temporarily locked due to multiple failed login attempts. Please try again later.']
            }
            admin.status = 'ACTIVE'
            admin.failedLoginAttempts = 0
            admin.lockedUntil = null
        }

        if (!userService.verifyPassword(password, admin.passwordHash)) {
            admin.failedLoginAttempts = (admin.failedLoginAttempts ?: 0) + 1
            if (admin.failedLoginAttempts >= 5) {
                admin.status = 'LOCKED'
                admin.lockedUntil = new Date(System.currentTimeMillis() + (15 * 60 * 1000))
            }
            admin.save(flush: true)
            return [success: false, message: 'Invalid username or password.']
        }

        if (admin.status == 'DISABLED') {
            return [success: false, message: 'This administrator account has been disabled.']
        }

        admin.failedLoginAttempts = 0
        admin.lastLogin = new Date()
        admin.save(flush: true)
        return [success: true, user: admin, isAdmin: true]
    }

    private Map authenticateUser(User user, String password, String loginType) {
        if (user.status == 'LOCKED') {
            if (user.lockedUntil && user.lockedUntil > new Date()) {
                return [success: false, message: 'Account is temporarily locked due to multiple failed login attempts. Please try again later.']
            }
            user.status = user.permitted ? 'ACTIVE' : (user.approvalStatus == 'REJECTED' ? 'REJECTED' : 'PENDING_APPROVAL')
            user.failedLoginAttempts = 0
            user.lockedUntil = null
        }

        if (!userService.verifyPassword(password, user.passwordHash)) {
            user.failedLoginAttempts = (user.failedLoginAttempts ?: 0) + 1
            if (user.failedLoginAttempts >= 5) {
                user.status = 'LOCKED'
                user.lockedUntil = new Date(System.currentTimeMillis() + (15 * 60 * 1000))
            }
            user.save(flush: true)
            return [success: false, message: 'Invalid username or password.']
        }

        String requestedPortal = loginType?.trim()?.toUpperCase()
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

        if (user.status == 'PENDING_APPROVAL' || user.approvalStatus == 'PENDING') {
            return [
                success: false,
                message: 'Your Agent shop registration is currently PENDING Admin Approval. You will receive an alert once activated.'
            ]
        }
        if (user.status == 'REJECTED' || user.approvalStatus == 'REJECTED') {
            return [
                success: false,
                message: 'Your registration was rejected by the administrator. Please contact support.'
            ]
        }
        if (user.status == 'DISABLED' || !user.permitted) {
            return [success: false, message: 'This account is not permitted or has been disabled. Please contact support.']
        }

        user.failedLoginAttempts = 0
        user.lastLogin = new Date()
        user.save(flush: true)
        return [success: true, user: user, isAdmin: false]
    }

    @Transactional(readOnly = true)
    def resolveSessionAccount(def session) {
        if (!session) return null
        if (session.loggedInAdminId) {
            return Admin.get(session.loggedInAdminId as Long)
        }
        if (session.loggedInUserId) {
            return User.get(session.loggedInUserId as Long)
        }
        def legacy = session.loggedInUser
        if (legacy instanceof Admin && legacy.id) {
            return Admin.get(legacy.id)
        }
        if (legacy instanceof User && legacy.id) {
            return User.get(legacy.id)
        }
        return null
    }

    String generateRememberToken(def account, int maxAgeDays = 30) {
        if (!account?.id) return null
        String kind = (account instanceof Admin) ? 'A' : 'U'
        long expiry = System.currentTimeMillis() + (maxAgeDays * 24L * 60L * 60L * 1000L)
        String signature = signRememberPayload("${kind}:${account.id}", expiry, account.passwordHash ?: '')
        return "${kind}:${account.id}:${expiry}:${signature}"
    }

    @Transactional(readOnly = true)
    def validateRememberToken(String token) {
        if (!token) return null
        String[] parts = token.split(':')
        if (parts.length != 4) return null
        try {
            String kind = parts[0]
            Long accountId = Long.parseLong(parts[1])
            long expiry = Long.parseLong(parts[2])
            if (expiry < System.currentTimeMillis()) return null

            def account = (kind == 'A') ? Admin.get(accountId) : User.get(accountId)
            if (!account || account.status != 'ACTIVE') return null
            if (account instanceof User && !account.permitted) return null

            String expected = signRememberPayload("${kind}:${account.id}", expiry, account.passwordHash ?: '')
            if (MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8), parts[3].getBytes(StandardCharsets.UTF_8))) {
                return account
            }
        } catch (Exception ignored) {}
        return null
    }

    private String signRememberPayload(String subjectKey, long expiry, String passwordHash) {
        String payload = "${subjectKey}:${expiry}:${passwordHash}"
        Mac mac = Mac.getInstance('HmacSHA256')
        mac.init(new SecretKeySpec(REMEMBER_SECRET.getBytes(StandardCharsets.UTF_8), 'HmacSHA256'))
        byte[] digest = mac.doFinal(payload.getBytes(StandardCharsets.UTF_8))
        return Base64.urlEncoder.withoutPadding().encodeToString(digest)
    }
}
