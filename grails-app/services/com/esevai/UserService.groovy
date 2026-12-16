package com.esevai

import grails.gorm.transactions.Transactional
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec
import java.security.MessageDigest
import java.security.SecureRandom
import java.util.Base64

@Transactional
class UserService {

    /**
     * Registers a new E-Sevai Shop Owner (User) with pending admin permission.
     */
    Map registerShopOwner(Map data) {
        String fullName = data.fullName?.trim()
        String email = data.email?.trim()?.toLowerCase()
        String mobile = data.mobile?.trim()
        String password = data.password?.toString()
        String shopName = data.shopName?.trim()
        String address = data.address?.trim()
        String district = data.district?.trim()
        String pincode = data.pincode?.trim()
        String licenseNumber = data.licenseNumber?.trim()

        if (!fullName || !email || !mobile || !password || !shopName) {
            return [success: false, message: 'Please provide full name, email, mobile, password, and shop name.']
        }

        if (password.length() < 8) {
            return [success: false, message: 'Password must contain at least 8 characters.']
        }

        if (User.findByUsername(email) || User.findByEmail(email) || Admin.findByUsername(email) || Admin.findByEmail(email)) {
            return [success: false, message: 'An account with this Email ID already exists.']
        }

        if (mobile && User.findByMobile(mobile)) {
            return [success: false, message: 'An account with this Mobile Number already exists.']
        }

        String shopCode = generateUniqueShopCode()
        User user = new User(
            username: email,
            passwordHash: hashPassword(password),
            fullName: fullName,
            email: email,
            mobile: mobile,
            userType: 'USER',
            permitted: false,
            approvalStatus: 'PENDING',
            status: 'PENDING_APPROVAL',
            shopName: shopName,
            shopCode: shopCode,
            licenseNumber: licenseNumber ?: null,
            address: address ?: null,
            district: district ?: null,
            pincode: pincode ?: null,
            subscriptionPlan: data.subscriptionPlan ?: 'STANDARD',
            failedLoginAttempts: 0
        )
        user.save(flush: true, failOnError: true)

        return [
            success: true,
            message: 'Agent registration submitted successfully! Your account is pending Admin approval.',
            user: user
        ]
    }

    /**
     * Registers a new Customer (Citizen) account with immediate permitted access.
     */
    Map registerCustomer(Map data) {
        String fullName = data.fullName?.trim()
        String email = data.email?.trim()?.toLowerCase()
        String mobile = data.mobile?.trim()
        String password = data.password?.toString()

        if (!fullName || !email || !mobile || !password) {
            return [success: false, message: 'Please provide full name, email, mobile number, and password.']
        }

        if (password.length() < 8) {
            return [success: false, message: 'Password must contain at least 8 characters.']
        }

        if (User.findByUsername(email) || User.findByEmail(email) || Admin.findByUsername(email) || Admin.findByEmail(email)) {
            return [success: false, message: 'An account with this Email ID already exists.']
        }

        if (mobile && User.findByMobile(mobile)) {
            return [success: false, message: 'An account with this Mobile Number already exists.']
        }

        User user = new User(
            username: email,
            passwordHash: hashPassword(password),
            fullName: fullName,
            email: email,
            mobile: mobile,
            userType: 'CUSTOMER',
            permitted: true,
            approvalStatus: 'APPROVED',
            status: 'ACTIVE',
            failedLoginAttempts: 0
        )
        user.save(flush: true, failOnError: true)

        return [
            success: true,
            message: 'Customer registration successful! You can now sign in under Customer Login.',
            user: user
        ]
    }

    /**
     * Permits a registered User / E-Sevai Shop account.
     */
    Map approveShopRegistration(Long userId, Admin adminAccount) {
        User user = userId ? User.get(userId) : null
        if (!user) {
            return [success: false, message: 'User registration record not found.']
        }

        user.permitted = true
        user.approvalStatus = 'APPROVED'
        user.status = 'ACTIVE'
        user.rejectionReason = null
        user.save(flush: true, failOnError: true)

        String displayLabel = user.shopName ? "${user.shopName} (${user.shopCode})" : (user.fullName ?: user.username)
        return [success: true, message: "Approved ${displayLabel}. The account is now permitted to log in."]
    }

    /**
     * Revokes or rejects a registered User / E-Sevai Shop account.
     */
    Map rejectShopRegistration(Long userId, Admin adminAccount, String reason = null, boolean isDisapprove = false) {
        User user = userId ? User.get(userId) : null
        if (!user) {
            return [success: false, message: 'User registration record not found.']
        }

        user.permitted = false
        user.approvalStatus = 'REJECTED'
        user.status = 'REJECTED'
        user.rejectionReason = reason?.trim() ?: (isDisapprove ? 'Disapproved by Portal Administrator' : 'Rejected by Portal Administrator')
        user.save(flush: true, failOnError: true)

        String verb = isDisapprove ? 'Disapproved' : 'Rejected'
        String displayLabel = user.shopName ? "${user.shopName} (${user.shopCode})" : (user.fullName ?: user.username)
        return [success: true, message: "${verb} ${displayLabel}. Account login is blocked."]
    }

    /**
     * Permanently deletes a User registration and its linked job orders.
     */
    Map deleteShopRegistration(Long userId, Admin adminAccount) {
        User owner = userId ? User.get(userId) : null
        if (!owner) {
            return [success: false, message: 'User registration record not found.']
        }

        String deletedName = owner.shopName ?: owner.fullName ?: owner.username
        String deletedCode = owner.shopCode ?: owner.username

        JobOrder.executeUpdate('delete from JobOrder j where j.createdBy = :u', [u: owner])
        owner.delete(flush: true)

        return [success: true, message: "Deleted ${deletedName} (${deletedCode})."]
    }

    private String generateUniqueShopCode() {
        Random rnd = new Random()
        for (int i = 0; i < 10; i++) {
            String candidate = 'SHOP-' + String.format('%05d', rnd.nextInt(90000) + 10000)
            if (!User.findByShopCode(candidate)) {
                return candidate
            }
        }
        return 'SHOP-' + System.currentTimeMillis().toString().takeRight(6)
    }

    String hashPassword(String password) {
        if (!password) return null
        byte[] salt = new byte[16]
        new SecureRandom().nextBytes(salt)
        SecretKeyFactory factory = SecretKeyFactory.getInstance('PBKDF2WithHmacSHA256')
        PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt, 65536, 128)
        byte[] hash = factory.generateSecret(spec).getEncoded()
        return 'pbkdf2:' + Base64.getEncoder().encodeToString(salt) + ':' + Base64.getEncoder().encodeToString(hash)
    }

    boolean verifyPassword(String password, String storedHash) {
        if (!password || !storedHash) return false
        if (storedHash.startsWith('pbkdf2:')) {
            try {
                String[] parts = storedHash.split(':')
                byte[] salt = Base64.getDecoder().decode(parts[1])
                byte[] expectedHash = Base64.getDecoder().decode(parts[2])
                SecretKeyFactory factory = SecretKeyFactory.getInstance('PBKDF2WithHmacSHA256')
                PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt, 65536, 128)
                byte[] actualHash = factory.generateSecret(spec).getEncoded()
                return MessageDigest.isEqual(expectedHash, actualHash)
            } catch (Exception ignored) {
                return false
            }
        }
        return false
    }
}
