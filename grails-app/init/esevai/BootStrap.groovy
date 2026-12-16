package esevai

import com.esevai.Admin
import com.esevai.BusinessTypeService
import com.esevai.UserService

class BootStrap {

    UserService userService
    BusinessTypeService businessTypeService

    def init = { servletContext ->
        Admin.withTransaction {
            if (!Admin.findByUsername('admin')) {
                new Admin(
                    username: 'admin',
                    fullName: 'Portal Administrator',
                    email: 'admin@esevai.gov.in',
                    mobile: '9876543210',
                    passwordHash: userService.hashPassword('Admin@123'),
                    status: 'ACTIVE',
                    failedLoginAttempts: 0
                ).save(flush: true, failOnError: true)
            }

            businessTypeService.ensureSeeded()

            println "\n" + "=" * 70
            println "[E-SEVAI PORTAL] BootStrap Completed Successfully"
            println "1. Admin Account : admin / Admin@123"
            println "=" * 70 + "\n"
        }
    }

    def destroy = {
    }
}
