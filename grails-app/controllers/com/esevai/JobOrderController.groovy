package com.esevai

import grails.gorm.transactions.Transactional
import org.hibernate.FetchMode

class JobOrderController {

    private static final Map<String, Map> BUSINESS_TYPES = [
        E_SEVAI: [
            label: 'E-Sevai Service',
            icon: 'bi-building-check',
            requiresCustomer: true,
            usesQuantity: false,
            defaultFee: 60.00,
            services: [
                [name: 'Community Certificate', price: 60.00],
                [name: 'Income Certificate', price: 60.00],
                [name: 'Nativity Certificate', price: 60.00],
                [name: 'First Graduate Certificate', price: 60.00],
                [name: 'Residence Certificate', price: 60.00],
                [name: 'OBC / Caste Certificate', price: 60.00],
                [name: 'Patta / Chitta Extract', price: 60.00],
                [name: 'Aadhaar Address Update', price: 50.00],
                [name: 'PAN Card Application', price: 107.00],
                [name: 'Smart Ration Card Service', price: 60.00],
                [name: 'Voter ID Registration', price: 50.00],
                [name: 'Birth / Death Certificate', price: 60.00],
                [name: 'Other E-Sevai Service', price: 60.00]
            ]
        ],
        XEROX_PRINT: [
            label: 'Xerox & Print',
            icon: 'bi-printer-fill',
            requiresCustomer: false,
            usesQuantity: true,
            defaultFee: 2.00,
            services: [
                [name: 'Black & White Xerox', price: 2.00],
                [name: 'Color Xerox', price: 10.00],
                [name: 'Laser Printout (B&W)', price: 5.00],
                [name: 'Color Printout', price: 15.00],
                [name: 'Passport Photo Print', price: 40.00],
                [name: 'Other Print / Copy', price: 5.00]
            ]
        ],
        SCAN_DTP: [
            label: 'Scan, DTP & Lamination',
            icon: 'bi-upc-scan',
            requiresCustomer: false,
            usesQuantity: true,
            defaultFee: 20.00,
            services: [
                [name: 'Document Scanning (PDF)', price: 15.00],
                [name: 'Resume / DTP Typing', price: 40.00],
                [name: 'Lamination (A4 / ID Card)', price: 30.00],
                [name: 'Spiral Binding', price: 40.00],
                [name: 'Other DTP / Scan Work', price: 20.00]
            ]
        ],
        ONLINE_APPLICATION: [
            label: 'Online Form & Billing',
            icon: 'bi-globe2',
            requiresCustomer: false,
            usesQuantity: false,
            defaultFee: 50.00,
            services: [
                [name: 'EB / Utility Bill Payment', price: 20.00],
                [name: 'Exam / College Application', price: 100.00],
                [name: 'Ticket Booking (Train / Bus)', price: 50.00],
                [name: 'Scholarship Online Apply', price: 80.00],
                [name: 'FASTag / Recharge Service', price: 20.00],
                [name: 'Other Online Portal Work', price: 50.00]
            ]
        ]
    ]

    def index() {
        User user = resolveCurrentUser()
        if (!user) return

        boolean isAdmin = user.isAdmin()
        List<JobOrder> jobOrders = fetchJobOrdersForUser(user, isAdmin)
        List<String> allServiceNames = BUSINESS_TYPES.values().collectMany { it.services.collect { s -> s.name as String } }.unique()

        render(view: 'index', model: [
            user: user,
            shop: user.shop,
            isAdmin: isAdmin,
            roleTitle: isAdmin ? 'Administrator' : (user.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : (user.shop ? 'Shop Staff / Employee' : 'Customer')),
            jobOrders: jobOrders,
            businessTypes: BUSINESS_TYPES,
            serviceTypes: allServiceNames,
            showForm: params.showForm == 'true',
            formData: params
        ])
    }

    @Transactional
    def save() {
        User user = resolveCurrentUser()
        if (!user) return

        String businessType = (params.businessType ?: 'E_SEVAI').trim().toUpperCase()
        if (!BUSINESS_TYPES.containsKey(businessType)) {
            businessType = 'E_SEVAI'
        }
        Map bizConfig = BUSINESS_TYPES[businessType]
        boolean requiresCustomer = bizConfig.requiresCustomer as boolean
        boolean usesQuantity = bizConfig.usesQuantity as boolean

        String customerName = params.customerName?.trim()
        String customerMobile = params.customerMobile?.trim()
        String serviceName = params.serviceName?.trim()
        String priority = (params.priority ?: 'NORMAL').trim().toUpperCase()
        String remarks = params.remarks?.trim()

        if (!serviceName) {
            flash.error = 'Please select a service or work item.'
            redirect(action: 'index', params: [showForm: 'true'])
            return
        }

        if (requiresCustomer && (!customerName || !customerMobile)) {
            flash.error = 'Customer name and mobile number are required for E-Sevai service orders.'
            redirect(action: 'index', params: [showForm: 'true'])
            return
        }

        Integer quantity = null
        BigDecimal unitPrice = null
        BigDecimal feeAmount = 0.00

        if (usesQuantity) {
            try {
                quantity = params.quantity?.toString()?.trim() ? Integer.parseInt(params.quantity.toString().trim()) : 1
                if (quantity < 1) quantity = 1
            } catch (NumberFormatException ignored) {
                flash.error = 'Please enter a valid number of copies / quantity.'
                redirect(action: 'index', params: [showForm: 'true'])
                return
            }

            if (params.unitPrice?.toString()?.trim()) {
                try {
                    unitPrice = new BigDecimal(params.unitPrice.toString().trim())
                    if (unitPrice < 0) unitPrice = 0.00
                } catch (NumberFormatException ignored) {
                    flash.error = 'Please enter a valid price per copy.'
                    redirect(action: 'index', params: [showForm: 'true'])
                    return
                }
            } else {
                unitPrice = 0.00
            }

            if (params.feeAmount?.toString()?.trim()) {
                try {
                    feeAmount = new BigDecimal(params.feeAmount.toString().trim())
                    if (feeAmount < 0) feeAmount = 0.00
                } catch (NumberFormatException ignored) {
                    feeAmount = unitPrice * quantity
                }
            } else {
                feeAmount = unitPrice * quantity
            }
        } else if (params.feeAmount?.toString()?.trim()) {
            try {
                feeAmount = new BigDecimal(params.feeAmount.toString().trim())
                if (feeAmount < 0) feeAmount = 0.00
            } catch (NumberFormatException ignored) {
                flash.error = 'Please enter a valid numeric fee amount.'
                redirect(action: 'index', params: [showForm: 'true'])
                return
            }
        }

        if (!['NORMAL', 'URGENT'].contains(priority)) {
            priority = 'NORMAL'
        }

        String resolvedCustomerName = customerName ?: 'Walk-in Customer'
        String resolvedCustomerMobile = customerMobile ?: null

        String jobNumber = generateUniqueJobNumber()
        JobOrder jobOrder = new JobOrder(
            jobNumber: jobNumber,
            businessType: businessType,
            customerName: resolvedCustomerName,
            customerMobile: resolvedCustomerMobile,
            serviceName: serviceName,
            quantity: quantity,
            unitPrice: unitPrice,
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
            details: "User [${user.username}] created [${businessType}] job order [${jobNumber}] for [${resolvedCustomerName}] (${serviceName})."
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
