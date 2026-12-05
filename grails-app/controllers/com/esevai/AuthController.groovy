package com.esevai

import org.hibernate.FetchMode

class AuthController {

    AuthService authService

    def login() {
        if (session.loggedInUser) {
            redirect(controller: 'home', action: 'dashboard')
            return
        }
        render(view: '/auth/login')
    }

    def authenticate() {
        String identifier = params.identifier ?: params.username
        String password = params.password
        String ipAddress = request.remoteAddr
        String userAgent = request.getHeader('User-Agent')

        Map result = authService.authenticate(identifier, password, ipAddress, userAgent)

        if (result.success) {
            completeLogin(result.user)
        } else {
            flash.error = result.message
            redirect(action: 'login')
        }
    }

    private void completeLogin(User user) {
        User freshUser = user?.id ? User.createCriteria().get {
            idEq(user.id)
            fetchMode('shop', FetchMode.JOIN)
        } as User : user
        session.loggedInUser = freshUser
        session.isAdmin = freshUser.isAdmin()
        session.isShopOwner = freshUser.isShopOwner()
        session.isEmployee = freshUser.isEmployee()
        session.userType = freshUser.userType
        session.shop = freshUser?.shop
        session.lastActiveTime = System.currentTimeMillis()

        flash.message = "Welcome back, ${freshUser.fullName ?: freshUser.username}!"
        redirect(controller: 'home', action: 'dashboard')
    }

    def logout() {
        User loggedUser = session.loggedInUser as User
        if (loggedUser) {
            try {
                new AuditLog(
                    user: loggedUser,
                    action: 'USER_LOGOUT',
                    entityName: 'User',
                    entityId: loggedUser.id,
                    details: "User [${loggedUser.username}] logged out.",
                    ipAddress: request.remoteAddr
                ).save(flush: true)
            } catch (Exception ignored) {}
        }
        session.invalidate()
        flash.message = 'You have been safely logged out.'
        redirect(action: 'login')
    }
}
