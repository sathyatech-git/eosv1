package com.esevai

import jakarta.servlet.http.Cookie
import java.net.URLEncoder
import java.nio.charset.StandardCharsets

class UserController {

    private static final int REMEMBER_MAX_AGE = 30 * 24 * 60 * 60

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
        boolean rememberMe = ['true', 'on', '1', 'yes'].contains(params.rememberMe?.toString()?.trim()?.toLowerCase())

        if (params.confirmPassword != null && params.password != params.confirmPassword) {
            flash.error = 'Password and Confirm Password do not match.'
            redirect(action: 'register', params: [type: sectionParam])
            return
        }

        Map result = (accountType == 'CUSTOMER')
            ? userService.registerCustomer(params)
            : userService.registerShopOwner(params)

        if (result.success) {
            String email = params.email?.trim()?.toLowerCase()
            if (rememberMe && email) {
                Cookie idCookie = new Cookie("eos_remember_id_${sectionParam}", URLEncoder.encode(email, StandardCharsets.UTF_8))
                idCookie.path = '/'
                idCookie.maxAge = REMEMBER_MAX_AGE
                response.addCookie(idCookie)

                Cookie typeCookie = new Cookie('eos_remember_type', sectionParam)
                typeCookie.path = '/'
                typeCookie.maxAge = REMEMBER_MAX_AGE
                response.addCookie(typeCookie)
            } else {
                Cookie clearId = new Cookie("eos_remember_id_${sectionParam}", '')
                clearId.path = '/'
                clearId.maxAge = 0
                response.addCookie(clearId)
            }
            flash.message = result.message
            redirect(controller: 'auth', action: 'login', params: [type: sectionParam])
        } else {
            flash.error = result.message
            redirect(action: 'register', params: [type: sectionParam])
        }
    }
}
