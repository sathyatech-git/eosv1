package com.esevai

class UserController {

    UserService userService
    EmailService emailService

    def register() {
        if (session.loggedInUser) {
            redirect(controller: 'home', action: 'dashboard')
            return
        }
        String activeSection = params.type?.toString()?.toLowerCase() == 'customer' ? 'customer' : 'agent'
        render(view: '/user/register', model: [activeSection: activeSection])
    }

    def sendOtp() {
        String email = params.email?.trim()?.toLowerCase()
        if (!email) {
            render([success: false, message: 'Please provide a valid email address.'] as grails.converters.JSON)
            return
        }

        String otp = String.format('%06d', new Random().nextInt(900000) + 100000)
        session.registrationOtp = otp
        session.registrationEmail = email
        session.registrationOtpExpiry = System.currentTimeMillis() + 10 * 60 * 1000

        emailService.sendOtpEmail(email, otp)
        render([success: true, message: "Verification code sent to ${email}. (Demo OTP: ${otp})"] as grails.converters.JSON)
    }

    def verifyOtpAndRegister() {
        String enteredOtp = params.otp?.trim()
        String email = params.email?.trim()?.toLowerCase()

        if (!enteredOtp || enteredOtp != session.registrationOtp) {
            flash.error = 'Invalid verification code.'
            redirect(action: 'register')
            return
        }

        if (session.registrationOtpExpiry && System.currentTimeMillis() > (session.registrationOtpExpiry as Long)) {
            flash.error = 'Verification code has expired. Please request a new code.'
            redirect(action: 'register')
            return
        }

        Map result = userService.registerShopOwner(params)
        if (result.success) {
            session.removeAttribute('registrationOtp')
            session.removeAttribute('registrationEmail')
            session.removeAttribute('registrationOtpExpiry')
            flash.message = result.message
            redirect(controller: 'auth', action: 'login')
        } else {
            flash.error = result.message
            redirect(action: 'register')
        }
    }

    def saveRegistration() {
        String accountType = params.accountType?.toString()?.trim()?.toUpperCase() ?: 'AGENT'
        String sectionParam = (accountType == 'CUSTOMER') ? 'customer' : 'agent'

        if (params.confirmPassword != null && params.password != params.confirmPassword) {
            flash.error = 'Password and Confirm Password do not match.'
            redirect(action: 'register', params: [type: sectionParam])
            return
        }

        Map result = (accountType == 'CUSTOMER')
            ? userService.registerCustomer(params)
            : userService.registerShopOwner(params)

        if (result.success) {
            flash.message = result.message
            redirect(controller: 'auth', action: 'login', params: [type: sectionParam])
        } else {
            flash.error = result.message
            redirect(action: 'register', params: [type: sectionParam])
        }
    }
}
