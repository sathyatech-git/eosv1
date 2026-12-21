package esevai

import com.esevai.Admin
import com.esevai.DatabaseRecoveryService

class BootStrap {

    DatabaseRecoveryService databaseRecoveryService

    def init = { servletContext ->
        Admin.withTransaction {
            databaseRecoveryService.ensureDefaultData()

            println "\n" + "=" * 70
            println "[E-SEVAI PORTAL] BootStrap Completed Successfully"
            println "=" * 70 + "\n"
        }
    }

    def destroy = {
    }
}
