package com.esevai

import jakarta.servlet.http.Cookie
import java.net.URLDecoder
import java.net.URLEncoder
import java.nio.charset.StandardCharsets

class AuthController {

    private static final int REMEMBER_MAX_AGE = 30 * 24 * 60 * 60

    AuthService authService

    def login() {
        if (authService.resolveSessionAccount(session)) {
            redirect(controller: 'home', action: 'dashboard')
            return
        }

        String rememberToken = getCookieValue('eos_remember_auth')
        if (rememberToken) {
            def rememberedAccount = authService.validateRememberToken(rememberToken)
            if (rememberedAccount) {
                populateSession(rememberedAccount, true)
                flash.justLoggedIn = true
                redirect(controller: 'home', action: 'dashboard')
                return
            } else {
                clearCookie('eos_remember_auth')
            }
        }

        String rememberedType = getCookieValue('eos_remember_type')
        String requestedType = params.type?.toString()?.toLowerCase()
        String activeSection = (requestedType == 'customer' || (!requestedType && rememberedType == 'customer')) ? 'customer' : 'agent'

        String rememberedAgentId = decodeCookie(getCookieValue('eos_remember_id_agent'))
        String rememberedCustomerId = decodeCookie(getCookieValue('eos_remember_id_customer'))

        render(view: '/auth/login', model: [
            activeSection: activeSection,
            rememberedAgentId: rememberedAgentId,
            rememberedCustomerId: rememberedCustomerId,
            rememberAgentChecked: !rememberedAgentId.isEmpty(),
            rememberCustomerChecked: !rememberedCustomerId.isEmpty()
        ])
    }

    def authenticate() {
        String identifier = params.identifier ?: params.username
        String password = params.password
        String loginType = params.loginType?.toString()?.trim()?.toUpperCase()
        String sectionParam = (loginType == 'CUSTOMER') ? 'customer' : 'agent'
        boolean rememberMe = isTruthy(params.rememberMe)
        String ipAddress = request.remoteAddr
        String userAgent = request.getHeader('User-Agent')

        Map result = authService.authenticate(identifier, password, ipAddress, userAgent, loginType)

        if (result.success) {
            completeLogin(result.user, rememberMe, sectionParam, identifier?.trim())
        } else {
            flash.error = result.message
            redirect(action: 'login', params: [type: sectionParam])
        }
    }

    private void completeLogin(def account, boolean rememberMe, String sectionParam, String identifier) {
        def freshAccount = (account instanceof Admin && account.id)
            ? Admin.get(account.id)
            : ((account instanceof User && account.id) ? User.get(account.id) : account)

        populateSession(freshAccount, rememberMe)

        if (rememberMe) {
            String token = authService.generateRememberToken(freshAccount, 30)
            if (token) {
                addCookie('eos_remember_auth', token, REMEMBER_MAX_AGE, true)
            }
            if (identifier) {
                addCookie("eos_remember_id_${sectionParam}", URLEncoder.encode(identifier, StandardCharsets.UTF_8), REMEMBER_MAX_AGE, false)
            }
            addCookie('eos_remember_type', sectionParam, REMEMBER_MAX_AGE, false)
        } else {
            clearCookie('eos_remember_auth')
            clearCookie("eos_remember_id_${sectionParam}")
        }

        flash.message = "Welcome back, ${freshAccount.fullName ?: freshAccount.username}!"
        flash.justLoggedIn = true
        redirect(controller: 'home', action: 'dashboard')
    }

    private void populateSession(def account, boolean rememberMe) {
        session.loggedInUser = account
        session.loggedInAdminId = (account instanceof Admin) ? account.id : null
        session.loggedInUserId = (account instanceof User) ? account.id : null
        session.isAdmin = account.isAdmin()
        session.isShopOwner = account.isShopOwner()
        session.isEmployee = account.isEmployee()
        session.userType = account.userType
        session.shop = (account instanceof User && account.shopName) ? account : null
        session.rememberMe = rememberMe
        session.lastActiveTime = System.currentTimeMillis()
        session.setMaxInactiveInterval(rememberMe ? REMEMBER_MAX_AGE : (12 * 60 * 60))
    }

    def logout() {
        clearCookie('eos_remember_auth')
        session.invalidate()
        flash.message = 'You have been safely logged out.'
        redirect(action: 'login')
    }

    private boolean isTruthy(Object val) {
        String s = val?.toString()?.trim()?.toLowerCase()
        return s == 'true' || s == 'on' || s == '1' || s == 'yes'
    }

    private String getCookieValue(String name) {
        request.cookies?.find { it.name == name }?.value
    }

    private String decodeCookie(String val) {
        if (!val) return ''
        try {
            return URLDecoder.decode(val, StandardCharsets.UTF_8)
        } catch (Exception ignored) {
            return ''
        }
    }

    private void addCookie(String name, String value, int maxAge, boolean httpOnly) {
        Cookie cookie = new Cookie(name, value)
        cookie.path = '/'
        cookie.maxAge = maxAge
        cookie.httpOnly = httpOnly
        response.addCookie(cookie)
    }

    private void clearCookie(String name) {
        Cookie cookie = new Cookie(name, '')
        cookie.path = '/'
        cookie.maxAge = 0
        cookie.httpOnly = true
        response.addCookie(cookie)
    }
}
