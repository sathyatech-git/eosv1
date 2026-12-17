package esevai

import com.esevai.Admin
import com.esevai.BusinessTypeService
import com.esevai.MasterNameType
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

            if (MasterNameType.count() == 0) {
                [
                    [typeKey: 'BUSINESS_TYPE', label: 'Business Type', icon: 'bi-briefcase-fill', placeholder: 'Enter Business Type name (e.g. Xerox, Printout)', scope: 'BUSINESS', handler: 'BUSINESS_TYPE', displayOrder: 1],
                    [typeKey: 'JOB_NAME', label: 'Job Name', icon: 'bi-card-checklist', placeholder: 'Enter Job Name (e.g. Print Out, Xerox, Color, B/W, A0-A10)', scope: 'BUSINESS', handler: 'JOB_NAME', displayOrder: 2],
                    [typeKey: 'TAX_TYPE', label: 'Tax Type', icon: 'bi-percent', placeholder: 'Enter Tax Type (e.g. GST, Normal Tax)', scope: 'TAX', handler: 'TAX_MASTER', displayOrder: 1],
                    [typeKey: 'TAX_NAME', label: 'Tax Name', icon: 'bi-receipt', placeholder: 'Enter Tax Name (e.g. SGST + CGST, IGST, Service Tax, Cess)', scope: 'TAX', handler: 'TAX_MASTER', displayOrder: 2]
                ].each { Map row ->
                    new MasterNameType(row + [active: true]).save(flush: true, failOnError: true)
                }
            }

            try {
                MasterNameType.withSession { session ->
                    session.createNativeQuery("ALTER TABLE master_name_type MODIFY COLUMN version BIGINT NOT NULL DEFAULT 0").executeUpdate()
                }
            } catch (Exception ignored) {}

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
