package com.esevai

import java.util.regex.Pattern

class UserActivityInterceptor {

    private static final Pattern STATIC_EXT_PATTERN = ~/(?i).*\.(ico|css|js|png|jpg|jpeg|svg|webp|woff2?|map)$/

    AuthService authService

    int order = HIGHEST_PRECEDENCE + 100

    UserActivityInterceptor() {
        matchAll()
            .excludes(uri: '/assets/**')
            .excludes(uri: '/error')
            .excludes(uri: '/notFound')
            .excludes(uri: '/**/favicon.ico')
            .excludes(uri: '/**/js/**')
            .excludes(uri: '/**/css/**')
            .excludes(uri: '/**/images/**')
            .excludes(uri: '/**/webjars/**')
    }

    boolean before() {
        String uri = request.forwardURI ?: request.requestURI ?: ''
        User loggedUser = session.loggedInUser as User

        if (!loggedUser && !uri.startsWith('/logout') && !uri.startsWith('/auth/logout')) {
            String rememberToken = request.cookies?.find { it.name == 'eos_remember_auth' }?.value
            if (rememberToken && authService) {
                User rememberedUser = authService.validateRememberToken(rememberToken)
                if (rememberedUser) {
                    session.loggedInUser = rememberedUser
                    session.isAdmin = rememberedUser.isAdmin()
                    session.isShopOwner = rememberedUser.isShopOwner()
                    session.isEmployee = rememberedUser.isEmployee()
                    session.userType = rememberedUser.userType
                    session.shop = rememberedUser.shop
                    session.rememberMe = true
                    session.lastActiveTime = System.currentTimeMillis()
                    session.setMaxInactiveInterval(30 * 24 * 60 * 60)
                    loggedUser = rememberedUser
                }
            }
        }

        if (loggedUser) {
            if (!uri.startsWith('/logout') && !uri.startsWith('/auth') && !uri.startsWith('/verify-otp')) {
                session.lastActiveTime = System.currentTimeMillis()
            }
        }

        return checkRoutePermission()
    }

    private boolean checkRoutePermission() {
        String uri = request.forwardURI ?: request.requestURI ?: ''
        if (!uri || uri == '/' || uri.startsWith('/home/index') || uri.startsWith('/login') ||
            uri.startsWith('/logout') || uri.startsWith('/register') || uri.startsWith('/user/register') ||
            uri.startsWith('/user/saveRegistration') || uri.startsWith('/user/sendOtp') ||
            uri.startsWith('/user/verifyOtpAndRegister') || uri.startsWith('/auth') ||
            uri.startsWith('/error') || uri.startsWith('/notFound') ||
            uri.startsWith('/assets') || uri.contains('/static')) {
            return true
        }

        User user = session.loggedInUser as User
        if (!user) {
            flash.error = 'Please log in to continue.'
            redirect(controller: 'auth', action: 'login')
            return false
        }

        return true
    }

    boolean after() {
        trackUserActivity()
        true
    }

    private void trackUserActivity() {
        try {
            String uri = request.forwardURI ?: request.requestURI
            if (!uri || request.getHeader('X-Requested-With') == 'XMLHttpRequest' ||
                uri.startsWith('/assets') || uri == '/error' || uri == '/notFound' ||
                STATIC_EXT_PATTERN.matcher(uri).matches()) {
                return
            }

            if (uri.startsWith('/auth/authenticate') || uri.startsWith('/auth/login') || uri == '/login' || uri == '/logout') {
                return
            }

            User currentUser = session.loggedInUser as User
            AuditLog.withNewTransaction {
                new AuditLog(
                    user: currentUser?.id ? User.load(currentUser.id) : null,
                    action: 'PAGE_VIEW',
                    entityName: controllerName ?: 'Portal',
                    uri: uri,
                    httpMethod: request.method ?: 'GET',
                    details: "${currentUser ? (currentUser.fullName ?: currentUser.username) : 'Guest'} accessed ${uri}",
                    ipAddress: request.remoteAddr ?: '127.0.0.1'
                ).save(flush: true)
            }
        } catch (Exception ignored) {}
    }
}
