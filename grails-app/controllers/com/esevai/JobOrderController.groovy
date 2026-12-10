package com.esevai

import grails.converters.JSON
import grails.gorm.transactions.Transactional
import org.hibernate.FetchMode

class JobOrderController {

    BusinessTypeService businessTypeService

    private static final Map<String, String> LEGACY_BUSINESS_LABELS = [
        E_SEVAI: 'E-Sevai Service',
        XEROX_PRINT: 'Xerox & Print',
        SCAN_DTP: 'Scan, DTP & Lamination',
        ONLINE_APPLICATION: 'Online Form & Billing'
    ]

    def index() {
        User user = resolveCurrentUser()
        if (!user) return

        businessTypeService.ensureSeeded()
        boolean isAdmin = user.isAdmin()
        List<JobOrder> jobOrders = fetchJobOrdersForUser(user, isAdmin)
        Map<String, Map> businessTypes = businessTypeService.getActiveBusinessTypesMap()
        Map<String, String> allBusinessLabels = [:]
        allBusinessLabels.putAll(LEGACY_BUSINESS_LABELS)
        allBusinessLabels.putAll(businessTypeService.getAllLabelsMap())
        List<String> allServiceNames = businessTypes.values().collectMany { it.services.collect { s -> s.name as String } }.unique()
        String defaultBusinessType = businessTypes.keySet().find { true } ?: ''

        render(view: 'index', model: [
            user: user,
            shop: user.shop,
            isAdmin: isAdmin,
            roleTitle: isAdmin ? 'Administrator' : (user.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : (user.shop ? 'Shop Staff / Employee' : 'Customer')),
            jobOrders: jobOrders,
            businessTypes: businessTypes,
            defaultBusinessType: defaultBusinessType,
            legacyBusinessLabels: allBusinessLabels,
            serviceTypes: allServiceNames,
            showForm: params.showForm == 'true',
            formData: params
        ])
    }

    @Transactional
    def save() {
        User user = resolveCurrentUser()
        if (!user) return

        businessTypeService.ensureSeeded()
        Map<String, Map> businessTypes = businessTypeService.getActiveBusinessTypesMap()
        if (businessTypes.isEmpty()) {
            flash.error = 'No business type added. Please add a business type in Configuration.'
            redirect(action: 'index', params: [showForm: 'true'])
            return
        }

        String defaultKey = businessTypes.keySet().iterator().next()
        String businessType = (params.businessType ?: defaultKey).trim().toUpperCase()
        if (!businessTypes.containsKey(businessType)) {
            businessType = defaultKey
        }
        Map bizConfig = businessTypes[businessType]
        boolean requiresCustomer = bizConfig.requiresCustomer as boolean
        boolean usesQuantity = bizConfig.usesQuantity as boolean

        String customerName = params.customerName?.trim()
        String customerMobile = params.customerMobile?.trim()
        String serviceName = params.serviceName?.trim()
        String priority = (params.priority ?: 'NORMAL').trim().toUpperCase()
        String remarks = params.remarks?.trim()

        List<Map> jobNameEntries = (bizConfig.jobNames ?: []) as List<Map>
        if (jobNameEntries.isEmpty()) {
            flash.error = "No job name added for ${bizConfig.label}. Please add a job name in Configuration."
            redirect(action: 'index', params: [showForm: 'true'])
            return
        }

        Long jobNameId = null
        try {
            if (params.jobNameId?.toString()?.trim()) {
                jobNameId = Long.parseLong(params.jobNameId.toString().trim())
            }
        } catch (NumberFormatException ignored) {}

        Map selectedJobCfg = (jobNameId ? jobNameEntries.find { (it.id as Long) == jobNameId } : null) ?:
            (serviceName ? jobNameEntries.find { it.name == serviceName } : null)

        if (!selectedJobCfg) {
            flash.error = 'Please select a Job Name.'
            redirect(action: 'index', params: [showForm: 'true'])
            return
        }

        serviceName = selectedJobCfg.name as String
        List<Map> configuredFields = (selectedJobCfg.fields ?: []) as List<Map>

        String paperSize = params.paperSize?.toString()?.trim()
        String printSide = params.printSide?.toString()?.trim()
        String colorMode = params.colorMode?.toString()?.trim()
        Integer quantity = null
        BigDecimal unitPrice = null
        List<Map> extraCustomValues = []

        for (Map fld : configuredFields) {
            String fKey = fld.fieldKey as String
            String fLabel = fld.fieldLabel as String
            String fType = fld.fieldType as String
            boolean fReq = fld.required as boolean
            String rawVal = params["dynField_${fKey}"]?.toString()?.trim()

            if (fReq && !rawVal) {
                flash.error = "${fLabel} is required for ${serviceName}."
                redirect(action: 'index', params: [showForm: 'true'])
                return
            }

            if (fKey == 'customer_name' && rawVal) {
                customerName = rawVal
            } else if (fKey == 'customer_mobile' && rawVal) {
                customerMobile = rawVal
            } else if (fKey == 'paper_size' && rawVal) {
                paperSize = rawVal
            } else if (fKey == 'print_side' && rawVal) {
                printSide = rawVal
            } else if (fKey == 'color_mode' && rawVal) {
                colorMode = rawVal
            } else if (fKey == 'quantity') {
                if (rawVal) {
                    try {
                        quantity = Integer.parseInt(rawVal)
                        if (quantity < 1) quantity = 1
                    } catch (NumberFormatException ignored) {
                        flash.error = "Please enter a valid numeric value for ${fLabel}."
                        redirect(action: 'index', params: [showForm: 'true'])
                        return
                    }
                }
            } else if (fKey == 'unit_price') {
                if (rawVal) {
                    try {
                        unitPrice = new BigDecimal(rawVal)
                        if (unitPrice < 0) unitPrice = 0.00
                    } catch (NumberFormatException ignored) {
                        flash.error = "Please enter a valid numeric value for ${fLabel}."
                        redirect(action: 'index', params: [showForm: 'true'])
                        return
                    }
                }
            } else if (rawVal) {
                if (fType == 'NUMBER') {
                    try {
                        new BigDecimal(rawVal)
                    } catch (NumberFormatException ignored) {
                        flash.error = "Please enter a valid number for ${fLabel}."
                        redirect(action: 'index', params: [showForm: 'true'])
                        return
                    }
                }
                extraCustomValues << [key: fKey, label: fLabel, value: rawVal]
            }
        }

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
        } else if (quantity != null && unitPrice != null) {
            feeAmount = unitPrice * quantity
        } else {
            feeAmount = (selectedJobCfg.price != null ? (selectedJobCfg.price as BigDecimal) : (bizConfig.defaultFee as BigDecimal ?: 0.00))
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
            paperSize: paperSize ?: null,
            printSide: printSide ?: null,
            colorMode: colorMode ?: null,
            quantity: quantity,
            unitPrice: unitPrice,
            feeAmount: feeAmount,
            priority: priority,
            status: 'PENDING',
            remarks: remarks ?: null,
            customFieldsJson: extraCustomValues ? (extraCustomValues as JSON).toString() : null,
            shop: user.shop,
            createdBy: user
        )
        jobOrder.save(flush: true, failOnError: true)

        String specSummary = [paperSize, printSide, colorMode].findAll { it }.join(', ')
        String specSuffix = specSummary ? " [${specSummary}]" : ''
        new AuditLog(
            user: user,
            action: 'JOB_ORDER_CREATED',
            entityName: 'JobOrder',
            entityId: jobOrder.id,
            details: "User [${user.username}] created [${businessType}] job order [${jobNumber}] for [${resolvedCustomerName}] (${serviceName})${specSuffix}."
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
