package com.esevai

import grails.gorm.transactions.Transactional
import org.hibernate.FetchMode

class JobOrderController {

    private static final List<String> SERVICE_TYPES = [
        'Community Certificate',
        'Income Certificate',
        'Nativity Certificate',
        'First Graduate Certificate',
        'Residence Certificate',
        'OBC / Caste Certificate',
        'Patta / Chitta Extract',
        'Aadhaar Address Update',
        'PAN Card Application',
        'Smart Ration Card Service',
        'Voter ID Registration',
        'Birth / Death Certificate',
        'Other E-Sevai Service'
    ]

    def index() {
        User user = resolveCurrentUser()
        if (!user) return

        boolean isAdmin = user.isAdmin()
        List<JobOrder> jobOrders = fetchJobOrdersForUser(user, isAdmin)

        render(view: 'index', model: [
            user: user,
            shop: user.shop,
            isAdmin: isAdmin,
            roleTitle: isAdmin ? 'Administrator' : (user.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : (user.shop ? 'Shop Staff / Employee' : 'Customer')),
            jobOrders: jobOrders,
            serviceTypes: SERVICE_TYPES,
            showForm: params.showForm == 'true',
            formData: params
        ])
    }

    @Transactional
    def save() {
        User user = resolveCurrentUser()
        if (!user) return

        String customerName = params.customerName?.trim()
        String customerMobile = params.customerMobile?.trim()
        String serviceName = params.serviceName?.trim()
        String priority = (params.priority ?: 'NORMAL').trim().toUpperCase()
        String remarks = params.remarks?.trim()

        BigDecimal feeAmount = 0.00
        if (params.feeAmount?.toString()?.trim()) {
            try {
                feeAmount = new BigDecimal(params.feeAmount.toString().trim())
                if (feeAmount < 0) feeAmount = 0.00
            } catch (NumberFormatException ignored) {
                flash.error = 'Please enter a valid numeric fee amount.'
                redirect(action: 'index', params: [showForm: 'true'])
                return
            }
        }

        if (!customerName || !customerMobile || !serviceName) {
            flash.error = 'Customer name, mobile number, and service type are required.'
            redirect(action: 'index', params: [showForm: 'true'])
            return
        }

        if (!['NORMAL', 'URGENT'].contains(priority)) {
            priority = 'NORMAL'
        }

        String jobNumber = generateUniqueJobNumber()
        JobOrder jobOrder = new JobOrder(
            jobNumber: jobNumber,
            customerName: customerName,
            customerMobile: customerMobile,
            serviceName: serviceName,
            feeAmount: feeAmount,
            priority: priority,
            status: 'PENDING',
            remarks: remarks ?: null,
            shop: user.shop,
            createdBy: user
        )
        jobOrder.save(flush: true, failOnError: true)

        new AuditLog(
            user: user,
            action: 'JOB_ORDER_CREATED',
            entityName: 'JobOrder',
            entityId: jobOrder.id,
            details: "User [${user.username}] created job order [${jobNumber}] for [${customerName}] (${serviceName})."
        ).save(flush: true)

        flash.message = "Job Order ${jobNumber} created successfully."
        redirect(action: 'index')
    }

    @Transactional
    def updateStatus(Long id) {
        User user = resolveCurrentUser()
        if (!user) return

        JobOrder jobOrder = id ? JobOrder.get(id) : null
        if (!jobOrder || !canAccessJobOrder(user, jobOrder)) {
            flash.error = 'Job order not found.'
            redirect(action: 'index')
            return
        }

        String nextStatus = params.status?.trim()?.toUpperCase()
        if (!['PENDING', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED'].contains(nextStatus)) {
            flash.error = 'Invalid job order status.'
            redirect(action: 'index')
            return
        }

        jobOrder.status = nextStatus
        jobOrder.save(flush: true, failOnError: true)
        flash.message = "Job Order ${jobOrder.jobNumber} updated to ${nextStatus}."
        redirect(action: 'index')
    }

    @Transactional
    def delete(Long id) {
        User user = resolveCurrentUser()
        if (!user) return

        JobOrder jobOrder = id ? JobOrder.get(id) : null
        if (!jobOrder || !canAccessJobOrder(user, jobOrder)) {
            flash.error = 'Job order not found.'
            redirect(action: 'index')
            return
        }

        String jobNo = jobOrder.jobNumber
        jobOrder.delete(flush: true)
        flash.message = "Job Order ${jobNo} deleted."
        redirect(action: 'index')
    }

    private User resolveCurrentUser() {
        User sessionUser = session.loggedInUser as User
        User user = sessionUser?.id ? User.createCriteria().get {
            idEq(sessionUser.id)
            fetchMode('shop', FetchMode.JOIN)
        } as User : null
        if (!user) {
            redirect(controller: 'auth', action: 'login')
            return null
        }
        return user
    }

    private List<JobOrder> fetchJobOrdersForUser(User user, boolean isAdmin) {
        if (isAdmin) {
            return JobOrder.list(sort: 'dateCreated', order: 'desc', max: 100)
        }
        if (user.shop) {
            return JobOrder.findAllByShop(user.shop, [sort: 'dateCreated', order: 'desc', max: 100])
        }
        return JobOrder.findAllByCreatedBy(user, [sort: 'dateCreated', order: 'desc', max: 100])
    }

    private boolean canAccessJobOrder(User user, JobOrder jobOrder) {
        if (user.isAdmin()) return true
        if (user.shop && jobOrder.shop?.id == user.shop.id) return true
        return jobOrder.createdBy?.id == user.id
    }

    private String generateUniqueJobNumber() {
        Random rnd = new Random()
        for (int i = 0; i < 10; i++) {
            String candidate = 'JOB-' + String.format('%05d', rnd.nextInt(90000) + 10000)
            if (!JobOrder.findByJobNumber(candidate)) {
                return candidate
            }
        }
        return 'JOB-' + System.currentTimeMillis().toString().takeRight(6)
    }
}
