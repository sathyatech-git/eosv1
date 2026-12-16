package com.esevai

class HomeController {

    AuthService authService
    UserService userService

    def index() {
        render(view: '/home/index', model: [
            loggedInUser: authService.resolveSessionAccount(session) ?: session.loggedInUser
        ])
    }

    def dashboard() {
        def account = authService.resolveSessionAccount(session)
        if (!account) {
            redirect(controller: 'auth', action: 'login')
            return
        }

        boolean isAdmin = account.isAdmin()
        List<User> pendingShops = isAdmin
            ? User.findAllByUserTypeAndApprovalStatus('USER', 'PENDING', [sort: 'dateCreated', order: 'desc'])
            : []
        List<User> allShops = isAdmin
            ? User.findAllByUserType('USER', [sort: 'dateCreated', order: 'desc', max: 50])
            : []
        User shopUser = (account instanceof User && account.shopName) ? (account as User) : null

        [
            user: account,
            shop: shopUser,
            isAdmin: isAdmin,
            pendingShops: pendingShops,
            allShops: allShops,
            roleTitle: isAdmin ? 'Administrator' : (account.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : 'Customer')
        ]
    }

    def profile() {
        def account = authService.resolveSessionAccount(session)
        if (!account) {
            redirect(controller: 'auth', action: 'login')
            return
        }

        boolean isAdmin = account.isAdmin()
        User shopUser = (account instanceof User && account.shopName) ? (account as User) : null
        [
            user: account,
            shop: shopUser,
            isAdmin: isAdmin,
            roleTitle: isAdmin ? 'Administrator' : (account.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : 'Customer')
        ]
    }

    def approveShop(Long id) {
        Admin adminAccount = resolveAdminAccount()
        if (!adminAccount) return

        Map res = userService.approveShopRegistration(id, adminAccount)
        if (res.success) {
            flash.message = res.message
        } else {
            flash.error = res.message
        }
        redirect(action: 'dashboard')
    }

    def rejectShop(Long id) {
        Admin adminAccount = resolveAdminAccount()
        if (!adminAccount) return

        Map res = userService.rejectShopRegistration(id, adminAccount, params.reason, false)
        if (res.success) {
            flash.message = res.message
        } else {
            flash.error = res.message
        }
        redirect(action: 'dashboard')
    }

    def disapproveShop(Long id) {
        Admin adminAccount = resolveAdminAccount()
        if (!adminAccount) return

        Map res = userService.rejectShopRegistration(id, adminAccount, params.reason, true)
        if (res.success) {
            flash.message = res.message
        } else {
            flash.error = res.message
        }
        redirect(action: 'dashboard')
    }

    def deleteShop(Long id) {
        Admin adminAccount = resolveAdminAccount()
        if (!adminAccount) return

        Map res = userService.deleteShopRegistration(id, adminAccount)
        if (res.success) {
            flash.message = res.message
        } else {
            flash.error = res.message
        }
        redirect(action: 'dashboard')
    }

    private Admin resolveAdminAccount() {
        def account = authService.resolveSessionAccount(session)
        if (!account) {
            redirect(controller: 'auth', action: 'login')
            return null
        }
        if (!(account instanceof Admin)) {
            flash.error = 'Administrator access is required to approve or reject registrations.'
            redirect(action: 'dashboard')
            return null
        }
        return account as Admin
    }
}
