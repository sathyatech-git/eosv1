package com.esevai

import grails.gorm.transactions.Transactional
import org.hibernate.FetchMode

class ConfigurationController {

    BusinessTypeService businessTypeService

    private static final List<Map> ICON_OPTIONS = [
        [value: 'bi-briefcase-fill', label: 'General Service'],
        [value: 'bi-files', label: 'Photocopy / Files'],
        [value: 'bi-printer-fill', label: 'Printer / Printout'],
        [value: 'bi-cash-coin', label: 'Money / Cash'],
        [value: 'bi-award-fill', label: 'Certificates'],
        [value: 'bi-layers-fill', label: 'Lamination / Layers'],
        [value: 'bi-camera-fill', label: 'Photos / Camera'],
        [value: 'bi-book-fill', label: 'Book Binding'],
        [value: 'bi-shield-check', label: 'Claims / Welfare'],
        [value: 'bi-person-badge-fill', label: 'Identity Card'],
        [value: 'bi-file-earmark-richtext-fill', label: 'Printing Jobs'],
        [value: 'bi-file-earmark-word-fill', label: 'Document Preparing'],
        [value: 'bi-receipt', label: 'Bill Payments'],
        [value: 'bi-globe2', label: 'Online Services'],
        [value: 'bi-ticket-perforated-fill', label: 'Ticket Booking'],
        [value: 'bi-truck', label: 'Courier / Delivery'],
        [value: 'bi-bank', label: 'Banking / CSC']
    ]

    def index() {
        User user = resolveCurrentUser()
        if (!user) return

        businessTypeService.ensureSeeded()
        boolean isAdmin = user.isAdmin()
        List<BusinessTypeConfig> businessTypes = businessTypeService.listActiveConfigs()

        render(view: 'index', model: [
            user: user,
            shop: user.shop,
            isAdmin: isAdmin,
            roleTitle: isAdmin ? 'Administrator' : (user.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : (user.shop ? 'Shop Staff / Employee' : 'Customer')),
            businessTypes: businessTypes,
            iconOptions: ICON_OPTIONS
        ])
    }

    @Transactional
    def save() {
        User user = resolveCurrentUser()
        if (!user) return

        Map result = businessTypeService.addBusinessType(params)
        if (result.success) {
            BusinessTypeConfig cfg = result.config as BusinessTypeConfig
            new AuditLog(
                user: user,
                action: 'BUSINESS_TYPE_CONFIGURED',
                entityName: 'BusinessTypeConfig',
                entityId: cfg?.id,
                details: "User [${user.username}] added business type [${cfg?.code}] (${cfg?.label})."
            ).save(flush: true)
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        redirect(action: 'index')
    }

    @Transactional
    def delete(Long id) {
        User user = resolveCurrentUser()
        if (!user) return

        Map result = businessTypeService.removeBusinessType(id)
        if (result.success) {
            new AuditLog(
                user: user,
                action: 'BUSINESS_TYPE_REMOVED',
                entityName: 'BusinessTypeConfig',
                entityId: id,
                details: "User [${user.username}] removed business type id [${id}]. ${result.message}"
            ).save(flush: true)
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        redirect(action: 'index')
    }

    private User resolveCurrentUser() {
        User sessionUser = session.loggedInUser as User
        User user = sessionUser?.id ? User.createCriteria().get {
            idEq(sessionUser.id)
            fetchMode('shop', FetchMode.JOIN)
        } as User : null
        if (!user) {
            redirect(controller: 'auth', action: 'login')
            return null
        }
        return user
    }
}
