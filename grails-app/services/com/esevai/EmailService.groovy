package com.esevai

import grails.gorm.transactions.Transactional
import org.springframework.beans.factory.annotation.Value

@Transactional
class EmailService {

    @Value('${mail.host:smtp.gmail.com}')
    String mailHost

    @Value('${mail.port:587}')
    int mailPort

    @Value('${mail.username:}')
    String mailUsername

    @Value('${mail.password:}')
    String mailPassword

    @Value('${mail.from:noreply@esevai.gov.in}')
    String mailFrom

    /**
     * Sends a 6-digit verification OTP to the recipient's email address.
     * Always logs prominently to the server console for immediate development visibility.
     */
    boolean sendOtpEmail(String recipientEmail, String otpCode) {
        String subject = "Your Verification Code - E-Sevai Portal"

        println "\n" + "=" * 70
        println "[EMAIL OTP SERVICE] Verification Code Dispatch"
        println "Recipient : ${recipientEmail}"
        println "OTP Code  : >>> ${otpCode} <<<"
        println "Expires   : In 10 minutes"
        println "Timestamp : ${new Date()}"
        println "=" * 70 + "\n"

        if (mailUsername && mailPassword && mailHost) {
            try {
                sendSmtpEmail(recipientEmail, subject, buildOtpHtml(recipientEmail, otpCode))
                return true
            } catch (Exception e) {
                log.warn("SMTP delivery attempt failed (${e.message}). Console OTP logged successfully.")
                return true
            }
        }
        return true
    }

    /**
     * Sends account confirmation link with a secure token to activate account and set password.
     */
    boolean sendActivationEmail(String recipientEmail, String setupUrl) {
        String subject = "Activate Your E-Sevai Account & Set Password"

        println "\n" + "=" * 70
        println "[EMAIL ACTIVATION SERVICE] Set Password Confirmation Link"
        println "Recipient  : ${recipientEmail}"
        println "Setup URL  : >>> ${setupUrl} <<<"
        println "Expires    : In 24 hours"
        println "Timestamp  : ${new Date()}"
        println "=" * 70 + "\n"

        if (mailUsername && mailPassword && mailHost) {
            try {
                sendSmtpEmail(recipientEmail, subject, buildSetupPasswordHtml(recipientEmail, setupUrl))
                return true
            } catch (Exception e) {
                log.warn("SMTP delivery attempt failed (${e.message}). Console link logged successfully.")
                return true
            }
        }
        return true
    }

    private void sendSmtpEmail(String to, String subject, String htmlBody) {
        String cleanPassword = (mailPassword ?: '').replaceAll('\\s', '')
        Properties props = new Properties()
        props.put("mail.smtp.auth", "true")
        props.put("mail.smtp.starttls.enable", "true")
        props.put("mail.smtp.starttls.required", "true")
        props.put("mail.smtp.ssl.protocols", "TLSv1.2 TLSv1.3")
        props.put("mail.smtp.host", mailHost ?: 'smtp.gmail.com')
        props.put("mail.smtp.port", String.valueOf(mailPort ?: 587))

        jakarta.mail.Session session = jakarta.mail.Session.getInstance(props, new jakarta.mail.Authenticator() {
            @Override
            protected jakarta.mail.PasswordAuthentication getPasswordAuthentication() {
                return new jakarta.mail.PasswordAuthentication(mailUsername, cleanPassword)
            }
        })

        jakarta.mail.Message message = new jakarta.mail.internet.MimeMessage(session)
        message.setFrom(new jakarta.mail.internet.InternetAddress(mailUsername, "E-Sevai Portal"))
        message.setRecipients(jakarta.mail.Message.RecipientType.TO, jakarta.mail.internet.InternetAddress.parse(to))
        message.setSubject(subject)
        message.setContent(htmlBody, "text/html; charset=utf-8")

        jakarta.mail.Transport.send(message)
    }

    private String buildOtpHtml(String email, String otp) {
        return """
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: auto; padding: 24px; border: 1px solid #e2e8f0; border-radius: 12px; background: #ffffff;">
                <h2 style="color: #0f172a; margin: 0 0 10px; font-size: 20px;">E-Sevai Portal - Identity Verification</h2>
                <p style="color: #475569; font-size: 14px; line-height: 1.6;">Please enter the following 6-digit one-time password (OTP) to verify your identity:</p>
                <div style="text-align: center; margin: 28px 0;">
                    <div style="display: inline-block; font-size: 32px; font-weight: 800; letter-spacing: 8px; color: #0284c7; background: #f0f7ff; border: 2px dashed #93c5fd; padding: 12px 28px; border-radius: 10px; font-family: monospace;">${otp}</div>
                </div>
                <p style="color: #64748b; font-size: 12.5px;">This OTP is valid for <strong>10 minutes</strong>. If you did not initiate this request, you can safely ignore this email.</p>
                <hr style="border: none; border-top: 1px solid #e2e8f0; margin: 24px 0 16px;"/>
                <div style="font-size: 11px; color: #94a3b8; text-align: center;">E-Sevai Integrated Citizen Services &copy; ${new java.text.SimpleDateFormat('yyyy').format(new Date())}</div>
            </div>
        """
    }

    private String buildSetupPasswordHtml(String email, String setupUrl) {
        return """
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: auto; padding: 24px; border: 1px solid #e2e8f0; border-radius: 12px; background: #ffffff;">
                <h2 style="color: #0f172a; margin: 0 0 10px; font-size: 20px;">E-Sevai Account Activation</h2>
                <p style="color: #475569; font-size: 14px; line-height: 1.6;">Your registration for the E-Sevai portal has been submitted. Click below to activate your account and configure your password:</p>
                <div style="text-align: center; margin: 28px 0;">
                    <a href="${setupUrl}" style="display: inline-block; background: #0284c7; color: #ffffff; text-decoration: none; padding: 12px 30px; border-radius: 8px; font-weight: bold; font-size: 14px;">Set Password & Activate</a>
                </div>
                <p style="color: #64748b; font-size: 12.5px;">This activation link is valid for <strong>24 hours</strong>.</p>
            </div>
        """
    }
}
