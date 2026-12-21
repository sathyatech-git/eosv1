package com.esevai

class UserActivityInterceptor {

    AuthService authService
    DatabaseRecoveryService databaseRecoveryService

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
        def account = null
        try {
            account = authService?.resolveSessionAccount(session)

            if (!account && !uri.startsWith('/logout') && !uri.startsWith('/auth/logout')) {
                String rememberToken = request.cookies?.find { it.name == 'eos_remember_auth' }?.value
                if (rememberToken && authService) {
                    def rememberedAccount = authService.validateRememberToken(rememberToken)
                    if (rememberedAccount) {
                        session.loggedInUser = rememberedAccount
                        session.loggedInAdminId = (rememberedAccount instanceof Admin) ? rememberedAccount.id : null
                        session.loggedInUserId = (rememberedAccount instanceof User) ? rememberedAccount.id : null
                        session.isAdmin = rememberedAccount.isAdmin()
                        session.isShopOwner = rememberedAccount.isShopOwner()
                        session.isEmployee = rememberedAccount.isEmployee()
                        session.userType = rememberedAccount.userType
                        session.shop = (rememberedAccount instanceof User && rememberedAccount.shopName) ? rememberedAccount : null
                        session.rememberMe = true
                        session.lastActiveTime = System.currentTimeMillis()
                        session.setMaxInactiveInterval(30 * 24 * 60 * 60)
                        account = rememberedAccount
                    }
                }
            }
        } catch (Exception ex) {
            if (databaseRecoveryService?.isMissingSchemaError(ex)) {
                databaseRecoveryService.recoverSchema()
                if (databaseRecoveryService.restoreAdminSessionIfApplicable(session)) {
                    return true
                }
                if (!uri.startsWith('/login') && !uri.startsWith('/auth') && uri != '/' && !uri.startsWith('/home/index')) {
                    flash.message = 'Database schema was recreated. Please log in to continue.'
                    redirect(controller: 'auth', action: 'login')
                    return false
                }
                return true
            }
            throw ex
        }

        if (account) {
            if (!uri.startsWith('/logout') && !uri.startsWith('/auth') && !uri.startsWith('/verify-otp')) {
                session.lastActiveTime = System.currentTimeMillis()
            }
        }

        return checkRoutePermission(uri, account)
    }

    private boolean checkRoutePermission(String uri, def account) {
        if (!uri || uri == '/' || uri.startsWith('/home/index') || uri.startsWith('/login') ||
            uri.startsWith('/logout') || uri.startsWith('/register') || uri.startsWith('/user/register') ||
            uri.startsWith('/user/saveRegistration') || uri.startsWith('/user/sendOtp') ||
            uri.startsWith('/user/verifyOtpAndRegister') || uri.startsWith('/auth') ||
            uri.startsWith('/error') || uri.startsWith('/notFound') ||
            uri.startsWith('/assets') || uri.contains('/static')) {
            return true
        }

        if (!account) {
            flash.error = 'Please log in to continue.'
            redirect(controller: 'auth', action: 'login')
            return false
        }

        return true
    }

    boolean after() {
        true
    }
}
