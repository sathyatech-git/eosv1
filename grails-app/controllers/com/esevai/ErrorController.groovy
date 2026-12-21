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
            databaseRecoveryService.clearSessionAccount(session)
            if (request.getHeader('X-Requested-With') == 'XMLHttpRequest') {
                render([
                    success: false,
                    recovered: recovered,
                    redirectUrl: '/',
                    message: recovered
                        ? 'Database was reset and recreated. Redirecting to homepage.'
                        : 'Database is currently unavailable. Please try again.'
                ] as JSON)
                return
            }
            if (recovered) {
                redirect(uri: '/')
                return
            }
        }

        render(view: '/error', model: [exception: ex])
    }
}
