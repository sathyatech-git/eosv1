package com.esevai

import grails.converters.JSON

class ErrorController {

    DatabaseRecoveryService databaseRecoveryService

    def handle() {
        Throwable ex = (request.getAttribute('jakarta.servlet.error.exception')
            ?: request.getAttribute('javax.servlet.error.exception')
            ?: request.exception) as Throwable

        if (databaseRecoveryService?.isMissingSchemaError(ex)) {
            boolean recovered = databaseRecoveryService.recoverSchema()
            boolean restoredAdmin = recovered && databaseRecoveryService.restoreAdminSessionIfApplicable(session)
            if (request.getHeader('X-Requested-With') == 'XMLHttpRequest') {
                render([
                    success: false,
                    recovered: recovered,
                    message: restoredAdmin
                        ? 'Database was reset and recreated. Please refresh.'
                        : (recovered ? 'Database was reset and recreated. Please log in again.' : 'Database is currently unavailable. Please try again.')
                ] as JSON)
                return
            }
            if (restoredAdmin) {
                String targetUri = (request.getAttribute('jakarta.servlet.error.request_uri')
                    ?: request.getAttribute('javax.servlet.error.request_uri')
                    ?: '/dashboard') as String
                redirect(uri: targetUri)
                return
            }
            if (recovered) {
                flash.message = 'Database schema was recreated. Please log in to continue.'
                redirect(controller: 'auth', action: 'login')
                return
            }
        }

        render(view: '/error', model: [exception: ex])
    }
}
