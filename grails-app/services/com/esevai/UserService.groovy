package com.esevai

import grails.gorm.transactions.Transactional
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec
import java.security.MessageDigest
import java.security.SecureRandom
import java.util.Base64

@Transactional
class UserService {

    EmailService emailService

    /**
     * Registers a new E-Sevai Shop Owner (User) along with their ESevaiShop entity.
     * Aligned with Section 1 (User Registration & Approval) of Flowchart.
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

        if (User.findByUsername(email) || User.findByEmail(email)) {
            return [success: false, message: 'An account with this Email ID already exists.']
        }

        if (mobile && User.findByMobile(mobile)) {
            return [success: false, message: 'An account with this Mobile Number already exists.']
        }

        // 1. Create E-Sevai Shop Profile
        String shopCode = "SHOP-" + String.format('%05d', new Random().nextInt(90000) + 10000)
        ESevaiShop shop = new ESevaiShop(
            shopName: shopName,
            shopCode: shopCode,
            ownerName: fullName,
            licenseNumber: licenseNumber ?: null,
            address: address ?: null,
            district: district ?: null,
            pincode: pincode ?: null,
            contactEmail: email,
            contactMobile: mobile,
            subscriptionPlan: data.subscriptionPlan ?: 'STANDARD',
            subscriptionStatus: 'PENDING',
            approvalStatus: 'PENDING'
        )
        shop.save(flush: true, failOnError: true)

        // 2. Create User Account (Shop Owner)
        String activationToken = UUID.randomUUID().toString()
        User user = new User(
            username: email,
            passwordHash: hashPassword(password),
            fullName: fullName,
            email: email,
            mobile: mobile,
            status: 'PENDING_APPROVAL',
            userType: 'USER', // E-Sevai Shop Owner
            shop: shop,
            activationToken: activationToken,
            activationTokenExpiry: new Date(System.currentTimeMillis() + 24 * 60 * 60 * 1000),
            failedLoginAttempts: 0,
            isProfileCompleted: true
        )
        user.save(flush: true, failOnError: true)

        // 3. Assign Role (USER = Shop Owner)
        Role ownerRole = Role.findByName('USER') ?: new Role(name: 'USER', authority: 'ROLE_USER', description: 'E-Sevai Shop Owner').save(flush: true)
        user.addToRoles(ownerRole)
        user.save(flush: true, failOnError: true)
        UserRole.create(user, ownerRole, true)

        return [
            success: true,
            message: 'Agent registration submitted successfully! Your account is pending Admin approval.',
            user: user,
            shop: shop
        ]
    }

    /**
     * Registers a new Customer (Citizen) account with immediate active access.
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

        if (User.findByUsername(email) || User.findByEmail(email)) {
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
            status: 'ACTIVE',
            userType: 'CUSTOMER',
            shop: null,
            failedLoginAttempts: 0,
            isProfileCompleted: true
        )
        user.save(flush: true, failOnError: true)

        Role customerRole = Role.findByName('CUSTOMER') ?: new Role(name: 'CUSTOMER', authority: 'ROLE_CUSTOMER', description: 'Customer / Citizen').save(flush: true)
        user.addToRoles(customerRole)
        user.save(flush: true, failOnError: true)
        UserRole.create(user, customerRole, true)

        new AuditLog(
            user: user,
            action: 'CUSTOMER_REGISTERED',
            entityName: 'User',
            entityId: user.id,
            details: "Customer [${user.username}] registered successfully."
        ).save(flush: true)

        return [
            success: true,
            message: 'Customer registration successful! You can now sign in under Customer Login.',
            user: user
        ]
    }

    /**
     * Approves a pending E-Sevai shop registration and activates its owner account(s).
     */
    Map approveShopRegistration(Long shopId, User adminUser) {
        ESevaiShop shop = shopId ? ESevaiShop.get(shopId) : null
        if (!shop) {
            return [success: false, message: 'Shop registration record not found.']
        }

        shop.approvalStatus = 'APPROVED'
        shop.subscriptionStatus = 'ACTIVE'
        shop.rejectionReason = null
        shop.save(flush: true, failOnError: true)

        List<User> owners = User.findAllByShop(shop)
        owners.each { User owner ->
            owner.status = 'ACTIVE'
            owner.save(flush: true, failOnError: true)
        }

        new AuditLog(
            user: adminUser,
            action: 'SHOP_APPROVED',
            entityName: 'ESevaiShop',
            entityId: shop.id,
            details: "Admin [${adminUser?.username}] approved shop [${shop.shopName}] (${shop.shopCode})."
        ).save(flush: true)

        return [success: true, message: "Approved ${shop.shopName} (${shop.shopCode}). The shop owner can now log in."]
    }

    /**
     * Rejects or disapproves an E-Sevai shop registration and blocks linked user account(s).
     */
    Map rejectShopRegistration(Long shopId, User adminUser, String reason = null, boolean isDisapprove = false) {
        ESevaiShop shop = shopId ? ESevaiShop.get(shopId) : null
        if (!shop) {
            return [success: false, message: 'Shop registration record not found.']
        }

        shop.approvalStatus = 'REJECTED'
        shop.subscriptionStatus = 'PENDING'
        shop.rejectionReason = reason?.trim() ?: (isDisapprove ? 'Disapproved by Portal Administrator' : 'Rejected by Portal Administrator')
        shop.save(flush: true, failOnError: true)

        List<User> owners = User.findAllByShop(shop)
        owners.each { User owner ->
            owner.status = 'REJECTED'
            owner.save(flush: true, failOnError: true)
        }

        String actionCode = isDisapprove ? 'SHOP_DISAPPROVED' : 'SHOP_REJECTED'
        String verb = isDisapprove ? 'Disapproved' : 'Rejected'
        new AuditLog(
            user: adminUser,
            action: actionCode,
            entityName: 'ESevaiShop',
            entityId: shop.id,
            details: "Admin [${adminUser?.username}] ${verb.toLowerCase()} shop [${shop.shopName}] (${shop.shopCode})."
        ).save(flush: true)

        return [success: true, message: "${verb} ${shop.shopName} (${shop.shopCode}). Owner login is blocked."]
    }

    /**
     * Permanently deletes an E-Sevai shop and its linked customer/owner accounts.
     */
    Map deleteShopRegistration(Long shopId, User adminUser) {
        ESevaiShop shop = shopId ? ESevaiShop.get(shopId) : null
        if (!shop) {
            return [success: false, message: 'Shop registration record not found.']
        }

        List<User> owners = User.findAllByShop(shop)
        if (owners.any { it.isAdmin() }) {
            return [success: false, message: 'Cannot delete a shop linked to an Administrator account.']
        }

        String deletedName = shop.shopName
        String deletedCode = shop.shopCode

        JobOrder.executeUpdate('delete from JobOrder j where j.shop = :s', [s: shop])

        owners.each { User owner ->
            JobOrder.executeUpdate('delete from JobOrder j where j.createdBy = :u', [u: owner])
            UserRole.removeAll(owner)
            ActiveSession.where { user == owner }.deleteAll()
            LoginHistory.where { user == owner }.deleteAll()
            AuditLog.executeUpdate('update AuditLog a set a.user = null where a.user = :u', [u: owner])
            owner.roles?.clear()
            owner.shop = null
            owner.delete(flush: true)
        }

        shop.users?.clear()
        shop.delete(flush: true)

        new AuditLog(
            user: adminUser,
            action: 'SHOP_DELETED',
            entityName: 'ESevaiShop',
            entityId: shopId,
            details: "Admin [${adminUser?.username}] deleted shop [${deletedName}] (${deletedCode})."
        ).save(flush: true)

        return [success: true, message: "Deleted ${deletedName} (${deletedCode}) and its linked user account(s)."]
    }

    /**
     * Registers an Employee under a specific E-Sevai Shop (Customer role).
     */
    Map registerEmployee(User shopOwner, Map data) {
        if (!shopOwner || !shopOwner.shop) {
            return [success: false, message: 'Only an approved E-Sevai shop owner can add employees.']
        }

        String username = data.username?.trim()?.toLowerCase()
        String password = data.password?.toString()
        String fullName = data.fullName?.trim()
        String email = data.email?.trim()?.toLowerCase()
        String mobile = data.mobile?.trim()

        if (!username || !password || !fullName) {
            return [success: false, message: 'Username, password, and employee name are required.']
        }

        if (User.findByUsername(username)) {
            return [success: false, message: 'This username is already taken.']
        }

        User employee = new User(
            username: username,
            passwordHash: hashPassword(password),
            fullName: fullName,
            email: email ?: null,
            mobile: mobile ?: null,
            status: 'ACTIVE',
            userType: 'CUSTOMER', // Shop Employee / Operator
            shop: shopOwner.shop,
            failedLoginAttempts: 0,
            isProfileCompleted: true
        )
        employee.save(flush: true, failOnError: true)

        Role empRole = Role.findByName('CUSTOMER') ?: new Role(name: 'CUSTOMER', authority: 'ROLE_CUSTOMER', description: 'Shop Employee / Operator').save(flush: true)
        employee.addToRoles(empRole)
        employee.save(flush: true, failOnError: true)
        UserRole.create(employee, empRole, true)

        return [success: true, message: 'Employee account created successfully.', employee: employee]
    }

    /**
     * Secure PBKDF2WithHmacSHA256 password hashing.
     */
    String hashPassword(String password) {
        if (!password) return null
        byte[] salt = new byte[16]
        new SecureRandom().nextBytes(salt)
        SecretKeyFactory factory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
        PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt, 65536, 128)
        byte[] hash = factory.generateSecret(spec).getEncoded()
        return "pbkdf2:" + Base64.getEncoder().encodeToString(salt) + ":" + Base64.getEncoder().encodeToString(hash)
    }

    /**
     * Password verification supporting PBKDF2 and legacy hashes.
     */
    boolean verifyPassword(String password, String storedHash) {
        if (!password || !storedHash) return false
        if (storedHash.startsWith("pbkdf2:")) {
            try {
                String[] parts = storedHash.split(":")
                byte[] salt = Base64.getDecoder().decode(parts[1])
                byte[] expectedHash = Base64.getDecoder().decode(parts[2])
                SecretKeyFactory factory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
                PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt, 65536, 128)
                byte[] actualHash = factory.generateSecret(spec).getEncoded()
                return MessageDigest.isEqual(expectedHash, actualHash)
            } catch (Exception e) {
                return false
            }
        }
        return false
    }
}
