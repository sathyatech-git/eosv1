package com.esevai

import org.hibernate.FetchMode

class HomeController {

    UserService userService

    def index() {
        render(view: '/home/index', model: [
            loggedInUser: session.loggedInUser
        ])
    }

    def dashboard() {
        User sessionUser = session.loggedInUser as User
        User user = sessionUser?.id ? User.createCriteria().get {
            idEq(sessionUser.id)
            fetchMode('shop', FetchMode.JOIN)
        } as User : null
        if (!user) {
            redirect(controller: 'auth', action: 'login')
            return
        }

        boolean isAdmin = user.isAdmin()
        List<ESevaiShop> pendingShops = isAdmin ? ESevaiShop.findAllByApprovalStatus('PENDING', [sort: 'dateCreated', order: 'desc']) : []
        List<ESevaiShop> allShops = isAdmin ? ESevaiShop.list(sort: 'dateCreated', order: 'desc', max: 25) : []

        [
            user: user,
            shop: user.shop,
            isAdmin: isAdmin,
            pendingShops: pendingShops,
            allShops: allShops,
            roleTitle: isAdmin ? 'Administrator' : (user.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : (user.shop ? 'Shop Staff / Employee' : 'Customer'))
        ]
    }

    def profile() {
        User sessionUser = session.loggedInUser as User
        User user = sessionUser?.id ? User.createCriteria().get {
            idEq(sessionUser.id)
            fetchMode('shop', FetchMode.JOIN)
        } as User : null
        if (!user) {
            redirect(controller: 'auth', action: 'login')
            return
        }

        boolean isAdmin = user.isAdmin()
        [
            user: user,
            shop: user.shop,
            isAdmin: isAdmin,
            roleTitle: isAdmin ? 'Administrator' : (user.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : (user.shop ? 'Shop Staff / Employee' : 'Customer'))
        ]
    }

    def approveShop(Long id) {
        User adminUser = resolveAdminUser()
        if (!adminUser) return

        Map res = userService.approveShopRegistration(id, adminUser)
        if (res.success) {
            flash.message = res.message
        } else {
            flash.error = res.message
        }
        redirect(action: 'dashboard')
    }

    def rejectShop(Long id) {
        User adminUser = resolveAdminUser()
        if (!adminUser) return

        Map res = userService.rejectShopRegistration(id, adminUser, params.reason, false)
        if (res.success) {
            flash.message = res.message
        } else {
            flash.error = res.message
        }
        redirect(action: 'dashboard')
    }

    def disapproveShop(Long id) {
        User adminUser = resolveAdminUser()
        if (!adminUser) return

        Map res = userService.rejectShopRegistration(id, adminUser, params.reason, true)
        if (res.success) {
            flash.message = res.message
        } else {
            flash.error = res.message
        }
        redirect(action: 'dashboard')
    }

    def deleteShop(Long id) {
        User adminUser = resolveAdminUser()
        if (!adminUser) return

        Map res = userService.deleteShopRegistration(id, adminUser)
        if (res.success) {
            flash.message = res.message
        } else {
            flash.error = res.message
        }
        redirect(action: 'dashboard')
    }

    private User resolveAdminUser() {
        User sessionUser = session.loggedInUser as User
        User user = sessionUser?.id ? User.get(sessionUser.id) : null
        if (!user) {
            redirect(controller: 'auth', action: 'login')
            return null
        }
        if (!user.isAdmin()) {
            flash.error = 'Administrator access is required to approve or reject registrations.'
            redirect(action: 'dashboard')
            return null
        }
        return user
    }
}
