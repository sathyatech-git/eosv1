package esevai

import com.esevai.BusinessTypeService
import com.esevai.Role
import com.esevai.User
import com.esevai.UserRole
import com.esevai.UserService

class BootStrap {

    UserService userService
    BusinessTypeService businessTypeService

    def init = { servletContext ->
        User.withTransaction {
            // 1. Seed Core E-Sevai Portal Roles (Admin, Shop Owner, Employee)
            Role adminRole = Role.findByName('ADMIN') ?: new Role(name: 'ADMIN', authority: 'ROLE_ADMIN', description: 'System Administrator').save(flush: true, failOnError: true)
            Role.findByName('USER') ?: new Role(name: 'USER', authority: 'ROLE_USER', description: 'E-Sevai Shop Owner').save(flush: true, failOnError: true)
            Role.findByName('CUSTOMER') ?: new Role(name: 'CUSTOMER', authority: 'ROLE_CUSTOMER', description: 'Shop Staff / Employee').save(flush: true, failOnError: true)

            // 2. Seed System Administrator Account Only
            User admin = User.findByUsername('admin')
            if (!admin) {
                admin = new User(
                    username: 'admin',
                    fullName: 'Portal Administrator',
                    email: 'admin@esevai.gov.in',
                    mobile: '9876543210',
                    passwordHash: userService.hashPassword('Admin@123'),
                    status: 'ACTIVE',
                    userType: 'ADMIN',
                    isProfileCompleted: true,
                    failedLoginAttempts: 0
                ).save(flush: true, failOnError: true)
                admin.addToRoles(adminRole)
                admin.save(flush: true)
                UserRole.create(admin, adminRole, true)
            }

            // 3. Ensure BusinessTypeConfig schema compatibility (data comes from DB only)
            businessTypeService.ensureSeeded()

            println "\n" + "=" * 70
            println "[E-SEVAI PORTAL] BootStrap Seed Completed Successfully"
            println "1. Admin Account : admin / Admin@123 [Role: ADMIN]"
            println "=" * 70 + "\n"
        }
    }

    def destroy = {
    }
}
