package com.esevai

import grails.converters.JSON
import grails.gorm.transactions.Transactional
import java.math.RoundingMode
import java.text.SimpleDateFormat

class JobOrderController {

    AuthService authService
    BusinessTypeService businessTypeService

    def index() {
        def account = resolveCurrentAccount()
        if (!account) return

        response.setHeader('Cache-Control', 'no-store, no-cache, must-revalidate, max-age=0')
        response.setHeader('Pragma', 'no-cache')
        businessTypeService.ensureSeeded()
        boolean isAdmin = account.isAdmin()
        Map dateRange = resolveDateFilterRange(params.fromDate?.toString(), params.toDate?.toString())
        if (dateRange.dateError && !flash.error) {
            flash.error = dateRange.dateError
        }
        List<JobOrder> jobOrders = fetchJobOrdersForAccount(account, isAdmin, dateRange.fromStart as Date, dateRange.toEnd as Date)
        Map<String, Map> businessTypes = businessTypeService.getActiveBusinessTypesMap()
        Map<String, String> allBusinessLabels = businessTypeService.getAllLabelsMap()
        User shopUser = (account instanceof User && account.shopName) ? (account as User) : null
        User approvedShopOwner = User.findByApprovalStatus('APPROVED', [sort: 'id', order: 'asc'])
        List<EsevaiMayyam> partyDetails = EsevaiMayyam.findAllByActive(true, [sort: 'partyName', order: 'asc'])
        String storeName = shopUser?.shopName
            ?: partyDetails.find { it.mayyamType == 'INSOURCE' }?.partyName
            ?: approvedShopOwner?.shopName
            ?: 'E-Sevai Store'
        String shopUpiId = shopUser?.upiId ?: approvedShopOwner?.upiId ?: ''
        List<Map> transactionGroups = buildTransactionGroups(jobOrders, businessTypes, allBusinessLabels, storeName)
        Map jobSummaryStats = [
            completedCount: (transactionGroups.sum { (it.completedCount ?: 0) as int } ?: 0),
            pendingCount: (transactionGroups.sum { (it.pendingCount ?: 0) as int } ?: 0),
            paidAmount: ((transactionGroups.sum { (it.paidAmount ?: 0.00G) as BigDecimal } ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP),
            unpaidAmount: ((transactionGroups.sum { (it.unpaidAmount ?: 0.00G) as BigDecimal } ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP),
            lossAmount: ((transactionGroups.sum { (it.lossAmount ?: 0.00G) as BigDecimal } ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
        ]
        Map<String, Map> transactionEditMap = buildTransactionEditMap(transactionGroups, businessTypes, allBusinessLabels, storeName)
        List<String> allServiceNames = businessTypes.values().collectMany { it.services.collect { s -> s.name as String } }.unique()
        String defaultBusinessType = businessTypes.keySet().find { true } ?: ''

        render(view: 'index', model: [
            user: account,
            shop: shopUser,
            storeName: storeName,
            shopUpiId: shopUpiId,
            partyDetails: partyDetails,
            isAdmin: isAdmin,
            roleTitle: isAdmin ? 'Administrator' : (account.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : 'Customer'),
            jobOrders: jobOrders,
            transactionGroups: transactionGroups,
            jobSummaryStats: jobSummaryStats,
            transactionEditMapJson: (transactionEditMap as JSON).toString(),
            todayDateStr: dateRange.todayDateStr,
            currentDateDisplay: dateRange.currentDateDisplay,
            dateRangeLabel: dateRange.dateRangeLabel,
            hasDateFilterSelected: dateRange.hasDateFilterSelected,
            fromDateStr: dateRange.fromDateStr,
            toDateStr: dateRange.toDateStr,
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
        def account = resolveCurrentAccount()
        if (!account) return

        businessTypeService.ensureSeeded()
        Map<String, Map> businessTypes = businessTypeService.getActiveBusinessTypesMap()
        if (businessTypes.isEmpty()) {
            flash.error = 'No business type added. Please add a business type in Configuration.'
            redirect(action: 'index', params: [showForm: 'true'])
            return
        }

        String defaultKey = businessTypes.keySet().iterator().next()
        String customerName = params.customerName?.trim()
        String customerMobile = params.customerMobile?.trim()
        String priority = (params.priority ?: 'NORMAL').trim().toUpperCase()
        if (!['NORMAL', 'URGENT'].contains(priority)) {
            priority = 'NORMAL'
        }
        String remarks = params.remarks?.trim()

        if (params.orderMode?.toString()?.trim() == 'batch') {
            String rawItems = params.itemsJson?.toString()?.trim()
            List<Map> requestedItems = []
            if (rawItems) {
                try {
                    def parsed = new groovy.json.JsonSlurper().parseText(rawItems)
                    if (parsed instanceof List) {
                        requestedItems = parsed.findAll { it instanceof Map } as List<Map>
                    }
                } catch (Exception ignored) {}
            }
            if (!requestedItems) {
                flash.error = 'Please add at least one Job Detail before saving.'
                redirect(action: 'index', params: [showForm: 'true'])
                return
            }

            String editTxnNo = params.transactionNumber?.toString()?.trim()
            List<JobOrder> existingTxnOrders = []
            Map<Long, JobOrder> existingById = [:]
            if (editTxnNo) {
                existingTxnOrders = JobOrder.findAllByTransactionNumber(editTxnNo)
                if (!existingTxnOrders) {
                    existingTxnOrders = JobOrder.findAllByJobNumber(editTxnNo)
                }
                if (!existingTxnOrders) {
                    existingTxnOrders = JobOrder.findAllByJobNumber(editTxnNo)
                }
                if (!existingTxnOrders || existingTxnOrders.any { !canAccessJobOrder(account, it) }) {
                    flash.error = 'Job order not found.'
                    redirect(action: 'index')
                    return
                }
                existingTxnOrders.each { existingById[it.id] = it }
            }

            String txnNumber = editTxnNo ?: generateUniqueJobNumber()
            String resolvedCustomerName = customerName ?: 'Walk-in Customer'
            String resolvedCustomerMobile = customerMobile ?: null
            String reqOrderStatus = params.orderStatus?.toString()?.trim()?.toUpperCase()
            if (!(reqOrderStatus in ['PENDING', 'IN_PROGRESS', 'PAYMENT_PENDING', 'PAYMENT_IN_PROGRESS', 'COMPLETED'])) {
                reqOrderStatus = null
            }
            Set<Long> retainedIds = [] as Set<Long>
            BigDecimal totalPayableAmount = 0.00
            int nextNewSeq = existingTxnOrders.size()
            Set<String> usedJobNumbers = existingTxnOrders.collect { it.jobNumber } as Set<String>
            Set<String> seenBatchKeys = [] as Set<String>
            List<Map> preparedItems = []

            for (Map itemMap : requestedItems) {
                String itemBizCode = (itemMap.businessType ?: defaultKey).toString().trim().toUpperCase()
                if (!businessTypes.containsKey(itemBizCode)) {
                    itemBizCode = defaultKey
                }
                Map itemBizCfg = businessTypes[itemBizCode]
                List<Map> itemJobEntries = (itemBizCfg.jobNames ?: []) as List<Map>
                Long itemJobId = null
                try {
                    if (itemMap.jobNameId != null && itemMap.jobNameId.toString().trim()) {
                        itemJobId = Long.parseLong(itemMap.jobNameId.toString().trim())
                    }
                } catch (NumberFormatException ignored) {}
                String itemSvcName = itemMap.serviceName?.toString()?.trim()
                Map matchedJob = (itemJobId ? itemJobEntries.find { (it.id as Long) == itemJobId } : null) ?:
                    (itemSvcName ? itemJobEntries.find { it.name == itemSvcName } : null)
                if (!matchedJob) {
                    flash.error = "Invalid Job Name selected for ${itemBizCfg.label}."
                    redirect(action: 'index', params: [showForm: 'true'])
                    return
                }

                String dupKey = "${itemBizCode}::${matchedJob.id ?: matchedJob.name?.toString()?.trim()?.toLowerCase()}"
                if (!seenBatchKeys.add(dupKey)) {
                    flash.error = "'${matchedJob.name}' (${itemBizCfg.label}) already exists. Please edit that."
                    redirect(action: 'index', params: [showForm: 'true'])
                    return
                }

                Map calc
                try {
                    calc = buildSummaryOrderValues(itemBizCfg, matchedJob, itemMap.quantity, itemMap.discount)
                } catch (NumberFormatException ignored) {
                    flash.error = 'Please enter a valid numeric Discount (%).'
                    redirect(action: 'index', params: [showForm: 'true'])
                    return
                }
                totalPayableAmount += ((calc.feeAmount as BigDecimal) ?: 0.00)

                Long existingItemId = null
                try {
                    if (itemMap.id != null && itemMap.id.toString().trim()) {
                        existingItemId = Long.parseLong(itemMap.id.toString().trim())
                    }
                } catch (NumberFormatException ignored) {}

                preparedItems << [
                    itemBizCode: itemBizCode,
                    matchedJob: matchedJob,
                    calc: calc,
                    existingItemId: existingItemId
                ]
            }

            for (Map prep : preparedItems) {
                String itemBizCode = prep.itemBizCode as String
                Map matchedJob = prep.matchedJob as Map
                Map calc = prep.calc as Map
                Long existingItemId = prep.existingItemId as Long

                JobOrder targetOrder = (existingItemId && existingById.containsKey(existingItemId)) ? existingById[existingItemId] : null
                if (targetOrder) {
                    retainedIds << targetOrder.id
                    targetOrder.transactionNumber = txnNumber
                    targetOrder.businessType = itemBizCode
                    targetOrder.customerName = resolvedCustomerName
                    targetOrder.customerMobile = resolvedCustomerMobile
                    targetOrder.serviceName = matchedJob.name as String
                    targetOrder.quantity = calc.quantity as Integer
                    targetOrder.unitPrice = calc.unitPrice as BigDecimal
                    targetOrder.feeAmount = calc.feeAmount as BigDecimal
                    if (reqOrderStatus) targetOrder.status = reqOrderStatus
                    if (remarks) targetOrder.remarks = remarks
                    targetOrder.customFieldsJson = calc.extraCustomValues ? (calc.extraCustomValues as JSON).toString() : null
                    targetOrder.save(flush: true, failOnError: true)
                } else {
                    nextNewSeq++
                    String candidateNo = (!editTxnNo && requestedItems.size() == 1) ? txnNumber : "${txnNumber}-${nextNewSeq}"
                    String itemJobNo = ensureUniqueLineJobNumber(candidateNo, usedJobNumbers)
                    usedJobNumbers << itemJobNo
                    JobOrder jobOrder = new JobOrder(
                        jobNumber: itemJobNo,
                        transactionNumber: txnNumber,
                        businessType: itemBizCode,
                        customerName: resolvedCustomerName,
                        customerMobile: resolvedCustomerMobile,
                        serviceName: matchedJob.name as String,
                        quantity: calc.quantity as Integer,
                        unitPrice: calc.unitPrice as BigDecimal,
                        feeAmount: calc.feeAmount as BigDecimal,
                        priority: priority,
                        status: (reqOrderStatus ?: 'PENDING'),
                        remarks: remarks ?: null,
                        customFieldsJson: calc.extraCustomValues ? (calc.extraCustomValues as JSON).toString() : null,
                        createdBy: (account instanceof User) ? (account as User) : null,
                        createdByName: account.fullName ?: account.username
                    )
                    jobOrder.save(flush: true, failOnError: true)
                }
            }

            if (editTxnNo) {
                existingTxnOrders.each { JobOrder oldOrder ->
                    if (!retainedIds.contains(oldOrder.id)) {
                        oldOrder.active = false
                        oldOrder.save(flush: true, failOnError: true)
                    }
                }
                flash.message = "Job Order ${txnNumber} updated (${requestedItems.size()} job${requestedItems.size() == 1 ? '' : 's'})."
            } else {
                flash.message = (requestedItems.size() == 1)
                    ? "Job Order ${txnNumber} created successfully."
                    : "Job Order ${txnNumber} (${requestedItems.size()} jobs) created successfully."
            }

            String reqPayMode = (params.paymentMode ?: 'CASH').toString().trim().toUpperCase()
            if (!(reqPayMode in ['CASH', 'UPI', 'UPI_CASH', 'CARD', 'BANK_TRANSFER', 'PENDING'])) {
                reqPayMode = 'CASH'
            }
            String reqPayStatus = (params.paymentStatus ?: 'PENDING').toString().trim().toUpperCase()
            if (!(reqPayStatus in ['PENDING', 'PARTIAL', 'PAID'])) {
                reqPayStatus = 'PENDING'
            }
            BigDecimal reqPaidAmount = 0.00
            try {
                if (params.paidAmount != null && params.paidAmount.toString().trim()) {
                    reqPaidAmount = new BigDecimal(params.paidAmount.toString().trim()).max(0.00)
                }
            } catch (Exception ignored) {}
            BigDecimal reqCrAmount = 0.00G
            BigDecimal reqDrAmount = 0.00G
            try {
                if (params.crAmount != null && params.crAmount.toString().trim()) {
                    reqCrAmount = new BigDecimal(params.crAmount.toString().trim()).max(0.00G)
                }
            } catch (Exception ignored) {}
            try {
                if (params.drAmount != null && params.drAmount.toString().trim()) {
                    reqDrAmount = new BigDecimal(params.drAmount.toString().trim()).max(0.00G)
                }
            } catch (Exception ignored) {}
            if (reqOrderStatus == 'PAYMENT_PENDING' && reqPaidAmount <= 0.00G) {
                reqPayStatus = 'PENDING'
                reqPayMode = 'PENDING'
            }
            String reqPayRef = params.paymentReference?.toString()?.trim() ?: null
            String reqPayNotes = params.paymentNotes?.toString()?.trim() ?: null
            String reqCashBreakdown = params.cashBreakdownJson?.toString()?.trim() ?: null

            JobOrderPayment paymentRecord = JobOrderPayment.findByTransactionNumberAndActiveNotEqual(txnNumber, false)
            if (!paymentRecord) {
                paymentRecord = new JobOrderPayment(transactionNumber: txnNumber)
            }
            paymentRecord.customerName = resolvedCustomerName
            paymentRecord.customerMobile = resolvedCustomerMobile
            boolean isCashPayment = (reqPayMode == 'CASH')
            paymentRecord.payableAmount = totalPayableAmount.setScale(2, RoundingMode.HALF_UP)
            paymentRecord.paidAmount = isCashPayment ? reqPaidAmount.setScale(0, RoundingMode.HALF_UP) : reqPaidAmount.setScale(2, RoundingMode.HALF_UP)
            paymentRecord.crAmount = reqCrAmount.setScale(2, RoundingMode.HALF_UP)
            paymentRecord.drAmount = reqDrAmount.setScale(2, RoundingMode.HALF_UP)
            paymentRecord.paymentMode = reqPayMode
            paymentRecord.paymentStatus = reqPayStatus
            paymentRecord.referenceNumber = reqPayRef
            paymentRecord.notes = reqPayNotes
            paymentRecord.cashBreakdownJson = reqCashBreakdown
            paymentRecord.active = true
            paymentRecord.save(flush: true, failOnError: true)

            String reqUpiId = params.upiId?.toString()?.trim()
            if ((reqPayMode == 'UPI' || reqPayMode == 'UPI_CASH') && reqUpiId && (reqUpiId ==~ /^[a-zA-Z0-9.\-_]{2,}@[a-zA-Z0-9]{2,}$/)) {
                User upiTarget = (account instanceof User) ? (account as User) : User.findByApprovalStatus('APPROVED', [sort: 'id', order: 'asc'])
                if (upiTarget && upiTarget.upiId != reqUpiId) {
                    upiTarget.upiId = reqUpiId
                    upiTarget.save(flush: true, failOnError: false)
                }
            }

            redirect(action: 'index')
            return
        }

        String businessType = (params.businessType ?: defaultKey).trim().toUpperCase()
        if (!businessTypes.containsKey(businessType)) {
            businessType = defaultKey
        }
        Map bizConfig = businessTypes[businessType]
        String serviceName = params.serviceName?.trim()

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
        BigDecimal feeAmount = 0.00G

        if (params.orderMode?.toString()?.trim() == 'summary') {
            Map calc
            try {
                calc = buildSummaryOrderValues(bizConfig, selectedJobCfg, params.quantity, params.discount)
            } catch (NumberFormatException ignored) {
                flash.error = 'Please enter a valid numeric Discount (%).'
                redirect(action: 'index', params: [showForm: 'true'])
                return
            }
            quantity = calc.quantity as Integer
            unitPrice = calc.unitPrice as BigDecimal
            feeAmount = calc.feeAmount as BigDecimal
            extraCustomValues = calc.extraCustomValues as List<Map>
        } else {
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
        }

        if (!['NORMAL', 'URGENT'].contains(priority)) {
            priority = 'NORMAL'
        }

        Long editId = params.long('id')
        if (editId) {
            JobOrder existingOrder = JobOrder.get(editId)
            if (!existingOrder || !canAccessJobOrder(account, existingOrder)) {
                flash.error = 'Job order not found.'
                redirect(action: 'index')
                return
            }
            existingOrder.businessType = businessType
            existingOrder.serviceName = serviceName
            existingOrder.paperSize = paperSize ?: existingOrder.paperSize
            existingOrder.printSide = printSide ?: existingOrder.printSide
            existingOrder.colorMode = colorMode ?: existingOrder.colorMode
            existingOrder.quantity = quantity
            existingOrder.unitPrice = unitPrice
            existingOrder.feeAmount = feeAmount
            existingOrder.remarks = remarks ?: existingOrder.remarks
            existingOrder.customFieldsJson = extraCustomValues ? (extraCustomValues as JSON).toString() : null
            existingOrder.save(flush: true, failOnError: true)

            flash.message = "Job Order ${existingOrder.jobNumber} updated successfully."
            redirect(action: 'index')
            return
        }

        String resolvedCustomerName = customerName ?: 'Walk-in Customer'
        String resolvedCustomerMobile = customerMobile ?: null

        String jobNumber = generateUniqueJobNumber()
        JobOrder jobOrder = new JobOrder(
            jobNumber: jobNumber,
            transactionNumber: jobNumber,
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
            createdBy: (account instanceof User) ? (account as User) : null,
            createdByName: account.fullName ?: account.username
        )
        jobOrder.save(flush: true, failOnError: true)

        flash.message = "Job Order ${jobNumber} created successfully."
        redirect(action: 'index')
    }

    @Transactional
    def updateStatus(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        JobOrder jobOrder = id ? JobOrder.get(id) : null
        if (!jobOrder || !canAccessJobOrder(account, jobOrder)) {
            flash.error = 'Job order not found.'
            redirect(action: 'index')
            return
        }

        String nextStatus = params.status?.trim()?.toUpperCase()
        if (!['PENDING', 'IN_PROGRESS', 'PAYMENT_PENDING', 'PAYMENT_IN_PROGRESS', 'COMPLETED', 'CANCELLED'].contains(nextStatus)) {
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
    def updateTransactionStatus() {
        def account = authService.resolveSessionAccount(session)
        if (!account) {
            render(status: 401, contentType: 'application/json') {
                [success: false, message: 'Unauthorized']
            }
            return
        }

        String txnNo = params.transactionNumber?.toString()?.trim()
        String nextStatus = params.status?.toString()?.trim()?.toUpperCase()
        if (!txnNo || !['PENDING', 'IN_PROGRESS', 'PAYMENT_PENDING', 'PAYMENT_IN_PROGRESS', 'COMPLETED'].contains(nextStatus)) {
            render(status: 400, contentType: 'application/json') {
                [success: false, message: 'Invalid transaction number or status.']
            }
            return
        }

        boolean isAdmin = account.isAdmin()
        List<JobOrder> matchingOrders = JobOrder.createCriteria().list {
            or {
                eq('transactionNumber', txnNo)
                eq('jobNumber', txnNo)
            }
            if (!isAdmin && (account instanceof User)) {
                eq('createdBy', account as User)
            }
            or {
                eq('active', true)
                isNull('active')
            }
        } as List<JobOrder>

        matchingOrders.each { JobOrder jo ->
            jo.status = nextStatus
            jo.save(flush: true, failOnError: true)
        }

        render(contentType: 'application/json') {
            [success: true, transactionNumber: txnNo, status: nextStatus, updatedCount: matchingOrders.size()]
        }
    }

    def lookupCustomerCrDr(String mobile) {
        def account = authService.resolveSessionAccount(session)
        if (!account) {
            response.status = 401
            render([success: false, message: 'Unauthorized'] as JSON)
            return
        }

        String normMobile = (mobile ?: '').replaceAll(/[^0-9]/, '')
        if (!normMobile || normMobile.length() < 10) {
            render([
                success: true,
                found: false,
                hasCrDr: false,
                totalCr: 0.00,
                totalDr: 0.00,
                recordCount: 0,
                orderCount: 0,
                customerName: '',
                recentRecords: []
            ] as JSON)
            return
        }

        String targetLast10 = normMobile.takeRight(10)
        String excludeTxn = params.excludeTxn?.toString()?.trim()
        boolean isAdmin = account.isAdmin()

        List<JobOrder> accessibleOrders = JobOrder.createCriteria().list {
            if (!isAdmin && (account instanceof User)) {
                eq('createdBy', account as User)
            }
            or {
                eq('active', true)
                isNull('active')
            }
            order('dateCreated', 'desc')
        } as List<JobOrder>

        Map<String, List<JobOrder>> ordersByTxn = new LinkedHashMap<>()
        accessibleOrders.each { JobOrder jo ->
            String key = jo.transactionNumber?.trim() ?: jo.jobNumber?.trim()
            if (!key || key == excludeTxn) return
            List<JobOrder> bucket = ordersByTxn.get(key)
            if (bucket == null) {
                bucket = []
                ordersByTxn.put(key, bucket)
            }
            bucket << jo
        }

        Map<String, JobOrderPayment> paymentByTxn = [:]
        if (isAdmin || !ordersByTxn.isEmpty()) {
            List<JobOrderPayment> payCandidates = JobOrderPayment.createCriteria().list {
                if (!isAdmin) {
                    'in'('transactionNumber', ordersByTxn.keySet() as List<String>)
                }
                or {
                    eq('active', true)
                    isNull('active')
                }
                order('id', 'desc')
            } as List<JobOrderPayment>
            payCandidates.each { JobOrderPayment pr ->
                String tKey = pr.transactionNumber?.trim()
                if (tKey && tKey != excludeTxn && !paymentByTxn.containsKey(tKey)) {
                    paymentByTxn[tKey] = pr
                }
            }
        }

        Set<String> allCandidateTxns = new LinkedHashSet<>(ordersByTxn.keySet())
        if (isAdmin) {
            allCandidateTxns.addAll(paymentByTxn.keySet())
        }

        def matchesTargetMobile = { String rawMob ->
            String digits = (rawMob ?: '').replaceAll(/[^0-9]/, '')
            digits == normMobile || (digits.length() >= 10 && digits.takeRight(10) == targetLast10)
        }

        Set<String> matchedTxns = new LinkedHashSet<>()
        String latestCustName = ''
        allCandidateTxns.each { String tKey ->
            List<JobOrder> grpOrders = ordersByTxn[tKey] ?: []
            JobOrderPayment payRec = paymentByTxn[tKey]
            boolean orderMobMatch = grpOrders.any { matchesTargetMobile(it.customerMobile) }
            boolean payMobMatch = payRec != null && matchesTargetMobile(payRec.customerMobile)
            if (orderMobMatch || payMobMatch) {
                matchedTxns << tKey
                if (!latestCustName) {
                    String ordName = grpOrders.find { it.customerName && it.customerName != 'Walk-in Customer' }?.customerName?.trim()
                    String payName = (payRec?.customerName && payRec.customerName != 'Walk-in Customer') ? payRec.customerName.trim() : null
                    latestCustName = ordName ?: payName ?: ''
                }
            }
        }

        BigDecimal totalCr = 0.00G
        BigDecimal totalDr = 0.00G
        int recordCount = 0
        List<Map> recentRecords = []

        SimpleDateFormat recDateFmt = new SimpleDateFormat('dd MMM')
        matchedTxns.each { String tKey ->
            JobOrderPayment pr = paymentByTxn[tKey]
            if (pr) {
                BigDecimal cr = (pr.crAmount ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
                BigDecimal dr = (pr.drAmount ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
                if (cr > 0.00G || dr > 0.00G) {
                    totalCr += cr
                    totalDr += dr
                    recordCount++
                    Date dt = pr.dateCreated ?: (ordersByTxn[tKey] ? ordersByTxn[tKey][0]?.dateCreated : null)
                    recentRecords << [
                        txnNumber: tKey,
                        dateLabel: dt ? recDateFmt.format(dt) : '',
                        crAmount: cr,
                        drAmount: dr
                    ]
                }
            }
        }

        boolean hasCrDr = (totalCr > 0.00G || totalDr > 0.00G)
        render([
            success: true,
            found: !matchedTxns.isEmpty(),
            hasCrDr: hasCrDr,
            totalCr: totalCr.setScale(2, RoundingMode.HALF_UP),
            totalDr: totalDr.setScale(2, RoundingMode.HALF_UP),
            recordCount: recordCount,
            orderCount: matchedTxns.size(),
            customerName: latestCustName,
            recentRecords: recentRecords
        ] as JSON)
    }

    @Transactional
    def delete(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        String txnNo = params.transactionNumber?.toString()?.trim()
        if (txnNo) {
            boolean isAdmin = account.isAdmin()
            List<JobOrder> txnOrders = JobOrder.createCriteria().list {
                or {
                    eq('transactionNumber', txnNo)
                    eq('jobNumber', txnNo)
                }
                if (!isAdmin && (account instanceof User)) {
                    eq('createdBy', account as User)
                }
                or {
                    eq('active', true)
                    isNull('active')
                }
            } as List<JobOrder>
            if (!txnOrders) {
                flash.error = 'Job order not found.'
                redirect(action: 'index')
                return
            }
            txnOrders.each { JobOrder jo ->
                jo.active = false
                jo.save(flush: true, failOnError: true)
            }
            JobOrderPayment payRec = JobOrderPayment.findByTransactionNumberAndActiveNotEqual(txnNo, false)
            if (payRec) {
                payRec.active = false
                payRec.save(flush: true, failOnError: true)
            }
            flash.message = "Job Order ${txnNo} deleted."
            redirect(action: 'index')
            return
        }

        JobOrder jobOrder = id ? JobOrder.get(id) : null
        if (!jobOrder || !canAccessJobOrder(account, jobOrder)) {
            flash.error = 'Job order not found.'
            redirect(action: 'index')
            return
        }

        String jobNo = jobOrder.jobNumber
        jobOrder.active = false
        jobOrder.save(flush: true, failOnError: true)
        flash.message = "Job Order ${jobNo} deleted."
        redirect(action: 'index')
    }

    private def resolveCurrentAccount() {
        def account = authService.resolveSessionAccount(session)
        if (!account) {
            redirect(controller: 'auth', action: 'login')
            return null
        }
        return account
    }

    private Map resolveDateFilterRange(String rawFrom, String rawTo) {
        SimpleDateFormat isoFmt = new SimpleDateFormat('yyyy-MM-dd')
        isoFmt.lenient = false
        Date now = new Date()
        String todayStr = isoFmt.format(now)
        Date todayDay = parseIsoDay(todayStr, isoFmt)
        String currentDateDisplay = new SimpleDateFormat('dd MMM yyyy').format(now)

        String trimFrom = rawFrom?.trim()
        String trimTo = rawTo?.trim()
        Date parsedFrom = parseIsoDay(trimFrom, isoFmt)
        Date parsedTo = parseIsoDay(trimTo, isoFmt)
        String dateError = null
        Date fromDay = todayDay
        Date toDay = todayDay
        boolean hasDateFilterSelected = false

        if (trimFrom || trimTo) {
            if ((trimFrom && !parsedFrom) || (trimTo && !parsedTo)) {
                dateError = 'Please select valid From Date and To Date.'
            } else {
                Date candidateFrom = parsedFrom ?: todayDay
                Date candidateTo = parsedTo ?: todayDay
                if (candidateFrom.after(todayDay)) {
                    dateError = 'From Date cannot be greater than current date.'
                } else if (candidateTo.after(todayDay)) {
                    dateError = 'To Date cannot be greater than current date.'
                } else if (candidateFrom.after(candidateTo)) {
                    dateError = 'From Date cannot be greater than To Date.'
                } else {
                    fromDay = candidateFrom
                    toDay = candidateTo
                    hasDateFilterSelected = true
                }
            }
        }

        Calendar startCal = Calendar.getInstance()
        startCal.setTime(fromDay)
        startCal.set(Calendar.HOUR_OF_DAY, 0)
        startCal.set(Calendar.MINUTE, 0)
        startCal.set(Calendar.SECOND, 0)
        startCal.set(Calendar.MILLISECOND, 0)

        Calendar endCal = Calendar.getInstance()
        endCal.setTime(toDay)
        endCal.set(Calendar.HOUR_OF_DAY, 23)
        endCal.set(Calendar.MINUTE, 59)
        endCal.set(Calendar.SECOND, 59)
        endCal.set(Calendar.MILLISECOND, 999)

        SimpleDateFormat fullDisp = new SimpleDateFormat('dd MMM yyyy')
        String normFrom = isoFmt.format(fromDay)
        String normTo = isoFmt.format(toDay)
        String dateRangeLabel = hasDateFilterSelected
            ? ((normFrom == normTo) ? fullDisp.format(fromDay) : "${fullDisp.format(fromDay)} - ${fullDisp.format(toDay)}")
            : 'Date Range'

        return [
            todayDateStr: todayStr,
            currentDateDisplay: currentDateDisplay,
            dateRangeLabel: dateRangeLabel,
            hasDateFilterSelected: hasDateFilterSelected,
            dateError: dateError,
            fromDateStr: normFrom,
            toDateStr: normTo,
            fromStart: startCal.time,
            toEnd: endCal.time
        ]
    }

    private Date parseIsoDay(String raw, SimpleDateFormat isoFmt) {
        String trimmed = raw?.trim()
        if (!trimmed) return null
        try {
            return isoFmt.parse(trimmed)
        } catch (Exception ignored) {
            return null
        }
    }

    private List<JobOrder> fetchJobOrdersForAccount(def account, boolean isAdmin, Date fromStart, Date toEnd) {
        if (!isAdmin && !(account instanceof User)) {
            return []
        }
        return JobOrder.createCriteria().list {
            if (!isAdmin) {
                eq('createdBy', account as User)
            }
            or {
                eq('active', true)
                isNull('active')
            }
            ge('dateCreated', fromStart)
            le('dateCreated', toEnd)
            order('dateCreated', 'desc')
            order('id', 'desc')
        } as List<JobOrder>
    }

    private boolean canAccessJobOrder(def account, JobOrder jobOrder) {
        if (account.isAdmin()) return true
        return (account instanceof User) && jobOrder.createdBy?.id == (account as User).id
    }

    private Map buildSummaryOrderValues(Map bizConfig, Map selectedJobCfg, def qtyRaw, def discountRaw) {
        int parsedQty = 1
        try {
            if (qtyRaw?.toString()?.trim()) {
                parsedQty = Integer.parseInt(qtyRaw.toString().trim())
            }
        } catch (NumberFormatException ignored) {}
        int quantity = Math.max(1, parsedQty)

        BigDecimal partyCharges = ((selectedJobCfg.partyCharge ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
        BigDecimal serviceCharge = ((selectedJobCfg.serviceCharge ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
        BigDecimal unitPrice = (partyCharges + serviceCharge).setScale(2, RoundingMode.HALF_UP)
        BigDecimal serviceChargesTotal = (unitPrice * quantity).setScale(2, RoundingMode.HALF_UP)

        BigDecimal discountPercent = 0.00G
        if (discountRaw?.toString()?.trim()) {
            discountPercent = new BigDecimal(discountRaw.toString().trim())
        }
        if (discountPercent < 0.00G) discountPercent = 0.00G
        if (discountPercent > 100.00G) discountPercent = 100.00G
        discountPercent = discountPercent.setScale(2, RoundingMode.HALF_UP)

        BigDecimal discountAmount = (serviceChargesTotal * discountPercent / 100.00G).setScale(2, RoundingMode.HALF_UP)
        if (discountAmount > serviceChargesTotal) discountAmount = serviceChargesTotal

        BigDecimal taxableAmt = (serviceChargesTotal - discountAmount).setScale(2, RoundingMode.HALF_UP)
        boolean gstApplied = (selectedJobCfg.gstApplied == true)
        BigDecimal totalTax = 0.00G
        if (gstApplied) {
            List<Map> normalTaxes = (selectedJobCfg.normalTaxes ?: []) as List<Map>
            boolean showGst = normalTaxes.isEmpty() || ((selectedJobCfg.sgstPercent ?: 0.00G) > 0.00G) || ((selectedJobCfg.cgstPercent ?: 0.00G) > 0.00G) || ((selectedJobCfg.igstPercent ?: 0.00G) > 0.00G)
            if (showGst) {
                totalTax += (taxableAmt * ((selectedJobCfg.cgstPercent ?: 0.00G) as BigDecimal) / 100.00G).setScale(2, RoundingMode.HALF_UP)
                totalTax += (taxableAmt * ((selectedJobCfg.sgstPercent ?: 0.00G) as BigDecimal) / 100.00G).setScale(2, RoundingMode.HALF_UP)
                totalTax += (taxableAmt * ((selectedJobCfg.igstPercent ?: 0.00G) as BigDecimal) / 100.00G).setScale(2, RoundingMode.HALF_UP)
            }
            normalTaxes.each { Map nt ->
                totalTax += (taxableAmt * ((nt.taxPercent ?: 0.00G) as BigDecimal) / 100.00G).setScale(2, RoundingMode.HALF_UP)
            }
        }
        totalTax = totalTax.setScale(2, RoundingMode.HALF_UP)
        BigDecimal feeAmount = (taxableAmt + totalTax).setScale(2, RoundingMode.HALF_UP)

        String sourceDisplay = ((selectedJobCfg.routingType ?: 'INSOURCE') == 'OUTSOURCE') ? 'Outsource' : 'Insource'
        String rawParty = selectedJobCfg.partyName?.toString()?.trim()
        String partyDisplay = (rawParty && !(sourceDisplay == 'Insource' && rawParty in ['In-House Store', 'In-House Shop']))
            ? rawParty
            : (sourceDisplay == 'Insource' ? businessTypeService.resolveInsourceShopName() : 'Unassigned')
        List<Map> extraCustomValues = [
            [key: 'source_type', label: 'Source', value: sourceDisplay],
            [key: 'party_name', label: 'Party', value: partyDisplay],
            [key: 'party_charge', label: 'Party Charge', value: "₹${String.format('%.2f', partyCharges)}"],
            [key: 'service_charge', label: 'Service Charge', value: "₹${String.format('%.2f', serviceCharge)}"]
        ]
        if (discountPercent > 0.00G) {
            extraCustomValues << [
                key: 'discount',
                label: 'Discount',
                value: "${String.format('%.2f', discountPercent)}% (₹${String.format('%.2f', discountAmount)})",
                percent: String.format('%.2f', discountPercent)
            ]
        }
        if (totalTax > 0.00G) {
            extraCustomValues << [key: 'total_tax', label: 'Tax', value: "₹${String.format('%.2f', totalTax)}"]
        }

        return [
            quantity: quantity,
            unitPrice: unitPrice,
            feeAmount: feeAmount,
            discountPercent: discountPercent,
            discountAmount: discountAmount,
            totalTax: totalTax,
            extraCustomValues: extraCustomValues
        ]
    }

    private List<Map> buildTransactionGroups(List<JobOrder> jobOrders, Map<String, Map> businessTypes, Map<String, String> allBusinessLabels, String insourceShopName = 'E-Sevai Store') {
        Map<String, List<JobOrder>> grouped = new LinkedHashMap<>()
        jobOrders.each { JobOrder j ->
            String key = j.transactionNumber?.trim() ?: j.jobNumber
            List<JobOrder> bucket = grouped.get(key)
            if (bucket == null) {
                bucket = []
                grouped.put(key, bucket)
            }
            bucket << j
        }
        List<Map> result = []
        groovy.json.JsonSlurper slurper = new groovy.json.JsonSlurper()
        Map<String, JobOrderPayment> paymentByTxn = [:]
        if (!grouped.isEmpty()) {
            List<JobOrderPayment> payRows = JobOrderPayment.createCriteria().list {
                'in'('transactionNumber', grouped.keySet() as List<String>)
                or {
                    eq('active', true)
                    isNull('active')
                }
                order('id', 'desc')
            } as List<JobOrderPayment>
            payRows.each { JobOrderPayment pr ->
                if (pr.transactionNumber && !paymentByTxn.containsKey(pr.transactionNumber)) {
                    paymentByTxn[pr.transactionNumber] = pr
                }
            }
        }
        grouped.each { String txnNo, List<JobOrder> items ->
            BigDecimal totalPaid = 0.00G
            BigDecimal grpPaidAmt = 0.00G
            BigDecimal grpUnpaidAmt = 0.00G
            int grpCompleted = 0
            int grpPending = 0
            String custName = null
            String custMobile = null
            List<String> bizCodes = []
            List<String> bizLabels = []
            items.each { JobOrder it ->
                BigDecimal amt = (it.feeAmount ?: 0.00G)
                totalPaid += amt
                String st = (it.status ?: 'PENDING').toUpperCase()
                if (st == 'COMPLETED') {
                    grpCompleted++
                    grpPaidAmt += amt
                } else if (st == 'PENDING' || st == 'IN_PROGRESS' || st == 'PAYMENT_PENDING' || st == 'PAYMENT_IN_PROGRESS') {
                    grpPending++
                    grpUnpaidAmt += amt
                }
                if (!custName && it.customerName?.trim()) custName = it.customerName.trim()
                if (!custMobile && it.customerMobile?.trim()) custMobile = it.customerMobile.trim()
                String code = it.businessType ?: 'E_SEVAI'
                if (!bizCodes.contains(code)) {
                    bizCodes << code
                    bizLabels << (businessTypes[code]?.label ?: allBusinessLabels[code] ?: code)
                }
            }
            List<String> statuses = items.collect { (it.status ?: 'PENDING').toUpperCase() }.unique()
            String overallStatus
            if (statuses.size() == 1) {
                overallStatus = statuses[0]
            } else if (statuses.contains('PAYMENT_IN_PROGRESS')) {
                overallStatus = 'PAYMENT_IN_PROGRESS'
            } else if (statuses.contains('PAYMENT_PENDING')) {
                overallStatus = 'PAYMENT_PENDING'
            } else if (statuses.contains('PENDING')) {
                overallStatus = 'PENDING'
            } else if (statuses.contains('IN_PROGRESS')) {
                overallStatus = 'IN_PROGRESS'
            } else {
                overallStatus = statuses[0]
            }
            List<JobOrder> orderedItems = items.sort(false) { a, b -> (a.id ?: 0L) <=> (b.id ?: 0L) }
            List<Map> itemDetails = orderedItems.collect { JobOrder j ->
                String code = j.businessType ?: 'E_SEVAI'
                Map bizCfg = businessTypes[code]
                String bizLabel = bizCfg?.label ?: allBusinessLabels[code] ?: 'Job Service'
                List<Map> jobEntries = (bizCfg?.jobNames ?: []) as List<Map>
                Map matchedJob = jobEntries.find { (it.name?.toString()?.trim()) == (j.serviceName?.trim()) }
                def parsedExtras = j.customFieldsJson ? slurper.parseText(j.customFieldsJson) : []
                List<Map> extrasList = (parsedExtras instanceof List) ? (parsedExtras as List<Map>) : []

                String srcType = extrasList.find { it.key == 'source_type' }?.value?.toString()
                    ?: (((matchedJob?.routingType ?: 'INSOURCE') == 'OUTSOURCE') ? 'Outsource' : 'Insource')
                String rawPartyNm = extrasList.find { it.key == 'party_name' }?.value?.toString()?.trim()
                    ?: matchedJob?.partyName?.toString()?.trim()
                String partyNm = (rawPartyNm && !(srcType == 'Insource' && rawPartyNm in ['In-House Store', 'In-House Shop']))
                    ? rawPartyNm
                    : (srcType == 'Insource' ? insourceShopName : '-')

                BigDecimal pCharge = null
                String pChargeRaw = extrasList.find { it.key == 'party_charge' }?.value?.toString()
                if (pChargeRaw) {
                    try { pCharge = new BigDecimal(pChargeRaw.replaceAll('[^0-9.]', '') ?: '0') } catch (NumberFormatException ignored) {}
                }
                if (pCharge == null) {
                    pCharge = ((matchedJob?.partyCharge ?: 0.00G) as BigDecimal)
                }
                pCharge = pCharge.setScale(2, RoundingMode.HALF_UP)

                BigDecimal sCharge = null
                String sChargeRaw = extrasList.find { it.key == 'service_charge' }?.value?.toString()
                if (sChargeRaw) {
                    try { sCharge = new BigDecimal(sChargeRaw.replaceAll('[^0-9.]', '') ?: '0') } catch (NumberFormatException ignored) {}
                }
                if (sCharge == null) {
                    sCharge = (matchedJob?.serviceCharge != null)
                        ? ((matchedJob.serviceCharge as BigDecimal))
                        : (((j.unitPrice ?: 0.00G) as BigDecimal) - pCharge).max(0.00G)
                }
                sCharge = sCharge.setScale(2, RoundingMode.HALF_UP)

                Map discExt = extrasList.find { it.key == 'discount' }
                String discDisp = discExt?.value?.toString() ?: '0.00%'
                String discFirstToken = (discExt?.percent != null)
                    ? discExt.percent.toString()
                    : (discDisp.contains('%') ? discDisp.substring(0, discDisp.indexOf('%')) : '0.00')
                String cleanDisc = discFirstToken.replaceAll('[^0-9.]', '') ?: '0.00'
                String taxDisp = extrasList.find { it.key == 'total_tax' }?.value?.toString() ?: '₹0.00'

                [
                    job: j,
                    bizCode: code,
                    bizLabel: bizLabel,
                    sourceType: srcType,
                    partyName: partyNm,
                    partyCharge: pCharge,
                    serviceCharge: sCharge,
                    discountDisplay: discDisp,
                    cleanDiscountVal: cleanDisc,
                    taxDisplay: taxDisp
                ]
            }
            BigDecimal exactOrderTotal = totalPaid.setScale(2, RoundingMode.HALF_UP)
            JobOrderPayment payRec = paymentByTxn[txnNo]
            BigDecimal txnCrAmount = (payRec?.crAmount ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
            BigDecimal txnDrAmount = (payRec?.drAmount ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
            boolean hasPaidRecord = (payRec != null && (payRec.paymentStatus in ['PAID', 'PARTIAL']))
            String payModeCode = hasPaidRecord ? ((payRec.paymentMode ?: 'CASH').toUpperCase()) : 'PENDING'
            BigDecimal receivedAmount = 0.00G
            BigDecimal upiPartAmt = 0.00G
            BigDecimal cashPartAmt = 0.00G
            BigDecimal roundoffDiff = 0.00G
            String paymentTypeLabel = 'Pending'

            if (hasPaidRecord) {
                receivedAmount = (payRec.paidAmount ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
                if (payModeCode == 'UPI') {
                    paymentTypeLabel = 'UPI'
                    upiPartAmt = receivedAmount
                } else if (payModeCode == 'CASH') {
                    paymentTypeLabel = 'Cash'
                    cashPartAmt = receivedAmount
                    roundoffDiff = (receivedAmount + txnCrAmount - txnDrAmount - exactOrderTotal).setScale(2, RoundingMode.HALF_UP)
                } else if (payModeCode == 'UPI_CASH') {
                    paymentTypeLabel = 'UPI + Cash'
                    if (payRec.cashBreakdownJson) {
                        try {
                            def bd = slurper.parseText(payRec.cashBreakdownJson)
                            if (bd instanceof Map) {
                                upiPartAmt = new BigDecimal((bd.upiAmount ?: 0).toString()).setScale(2, RoundingMode.HALF_UP)
                                cashPartAmt = new BigDecimal((bd.netCashPaid ?: 0).toString()).setScale(2, RoundingMode.HALF_UP)
                            }
                        } catch (Exception ignored) {}
                    }
                    if (cashPartAmt == 0.00G && receivedAmount > upiPartAmt) {
                        cashPartAmt = (receivedAmount - upiPartAmt).setScale(2, RoundingMode.HALF_UP)
                    }
                    roundoffDiff = (receivedAmount + txnCrAmount - txnDrAmount - exactOrderTotal).setScale(2, RoundingMode.HALF_UP)
                } else {
                    paymentTypeLabel = payModeCode
                }
                if (overallStatus == 'COMPLETED') {
                    grpPaidAmt = receivedAmount
                }
            } else if (overallStatus == 'COMPLETED') {
                receivedAmount = exactOrderTotal
                paymentTypeLabel = '-'
                payModeCode = 'NONE'
            }

            BigDecimal txnLossAmt = ((payModeCode in ['CASH', 'UPI_CASH']) && roundoffDiff < 0.00G)
                ? (-roundoffDiff).setScale(2, RoundingMode.HALF_UP)
                : 0.00G

            result << [
                transactionNumber: txnNo,
                totalPaidAmount: exactOrderTotal,
                receivedAmount: receivedAmount.setScale(2, RoundingMode.HALF_UP),
                crAmount: txnCrAmount,
                drAmount: txnDrAmount,
                paymentModeCode: payModeCode,
                paymentTypeLabel: paymentTypeLabel,
                upiPartAmount: upiPartAmt.setScale(2, RoundingMode.HALF_UP),
                cashPartAmount: cashPartAmt.setScale(2, RoundingMode.HALF_UP),
                roundoffDiff: roundoffDiff.setScale(2, RoundingMode.HALF_UP),
                lossAmount: txnLossAmt,
                completedCount: grpCompleted,
                pendingCount: grpPending,
                paidAmount: grpPaidAmt.setScale(2, RoundingMode.HALF_UP),
                unpaidAmount: grpUnpaidAmt.setScale(2, RoundingMode.HALF_UP),
                customerName: custName ?: 'Walk-in Customer',
                customerMobile: custMobile ?: '',
                dateCreated: items[0]?.dateCreated,
                overallStatus: overallStatus,
                businessTypes: bizCodes,
                businessLabels: bizLabels,
                items: orderedItems,
                itemDetails: itemDetails
            ]
        }
        return result
    }

    private Map<String, Map> buildTransactionEditMap(List<Map> transactionGroups, Map<String, Map> businessTypes, Map<String, String> allBusinessLabels, String insourceShopName = 'E-Sevai Store') {
        Map<String, Map> editMap = new LinkedHashMap<>()
        groovy.json.JsonSlurper slurper = new groovy.json.JsonSlurper()
        transactionGroups.each { Map grp ->
            String txnNo = grp.transactionNumber as String
            List<Map> itemPayloads = []
            (grp.items as List<JobOrder>).each { JobOrder j ->
                String code = j.businessType ?: 'E_SEVAI'
                Map bizCfg = businessTypes[code]
                List<Map> jobEntries = (bizCfg?.jobNames ?: []) as List<Map>
                Map matchedJob = jobEntries.find { (it.name?.toString()?.trim()) == (j.serviceName?.trim()) }
                def parsedExtras = j.customFieldsJson ? slurper.parseText(j.customFieldsJson) : []
                def discExt = (parsedExtras instanceof List) ? parsedExtras.find { it.key == 'discount' } : null
                BigDecimal discPct = 0.00G
                if (discExt) {
                    String rawPct = (discExt.percent != null) ? discExt.percent.toString() : (discExt.value?.toString()?.contains('%') ? discExt.value.toString().substring(0, discExt.value.toString().indexOf('%')) : '0')
                    try {
                        discPct = new BigDecimal(rawPct.replaceAll('[^0-9.]', '') ?: '0')
                    } catch (NumberFormatException ignored) {}
                }
                int qty = Math.max(1, (j.quantity ?: 1) as int)
                BigDecimal unitAmt = (j.unitPrice ?: 0.00G) as BigDecimal
                BigDecimal partyCharge = (matchedJob?.partyCharge != null) ? ((matchedJob.partyCharge as BigDecimal).setScale(2, RoundingMode.HALF_UP)) : 0.00G
                BigDecimal serviceCharge = (matchedJob?.serviceCharge != null) ? ((matchedJob.serviceCharge as BigDecimal).setScale(2, RoundingMode.HALF_UP)) : unitAmt
                BigDecimal svcTotal = (unitAmt * qty).setScale(2, RoundingMode.HALF_UP)
                BigDecimal discAmt = (svcTotal * discPct / 100.00G).setScale(2, RoundingMode.HALF_UP)
                BigDecimal taxable = (svcTotal - discAmt).max(0.00G).setScale(2, RoundingMode.HALF_UP)
                BigDecimal grand = (j.feeAmount ?: taxable).setScale(2, RoundingMode.HALF_UP)
                BigDecimal taxAmt = (grand - taxable).max(0.00G).setScale(2, RoundingMode.HALF_UP)

                String srcDisp = ((parsedExtras instanceof List) ? parsedExtras.find { it.key == 'source_type' }?.value?.toString() : null) ?: 'Insource'
                String rawPartyDisp = ((parsedExtras instanceof List) ? parsedExtras.find { it.key == 'party_name' }?.value?.toString()?.trim() : null)
                String partyDisp = (rawPartyDisp && !(srcDisp == 'Insource' && rawPartyDisp in ['In-House Store', 'In-House Shop']))
                    ? rawPartyDisp
                    : (srcDisp == 'Insource' ? insourceShopName : 'Unassigned')

                List<Map> taxBreakdown = []
                if (matchedJob && matchedJob.gstApplied == true) {
                    List<Map> normTaxes = (matchedJob.normalTaxes ?: []) as List<Map>
                    boolean showGst = normTaxes.isEmpty() || ((matchedJob.sgstPercent ?: 0.00G) > 0.00G) || ((matchedJob.cgstPercent ?: 0.00G) > 0.00G) || ((matchedJob.igstPercent ?: 0.00G) > 0.00G)
                    if (showGst) {
                        BigDecimal cgPct = (matchedJob.cgstPercent ?: 0.00G) as BigDecimal
                        BigDecimal sgPct = (matchedJob.sgstPercent ?: 0.00G) as BigDecimal
                        BigDecimal igPct = (matchedJob.igstPercent ?: 0.00G) as BigDecimal
                        if (cgPct > 0.00G) taxBreakdown << [label: "CGST (${cgPct.stripTrailingZeros().toPlainString()}%)", amount: (taxable * cgPct / 100.00G).setScale(2, RoundingMode.HALF_UP)]
                        if (sgPct > 0.00G) taxBreakdown << [label: "SGST (${sgPct.stripTrailingZeros().toPlainString()}%)", amount: (taxable * sgPct / 100.00G).setScale(2, RoundingMode.HALF_UP)]
                        if (igPct > 0.00G) taxBreakdown << [label: "IGST (${igPct.stripTrailingZeros().toPlainString()}%)", amount: (taxable * igPct / 100.00G).setScale(2, RoundingMode.HALF_UP)]
                    }
                    normTaxes.each { Map nt ->
                        BigDecimal nPct = (nt.taxPercent ?: 0.00G) as BigDecimal
                        if (nPct > 0.00G) {
                            taxBreakdown << [label: "${nt.name ?: 'Tax'} (${nPct.stripTrailingZeros().toPlainString()}%)", amount: (taxable * nPct / 100.00G).setScale(2, RoundingMode.HALF_UP)]
                        }
                    }
                } else if (taxAmt > 0.00G) {
                    taxBreakdown << [label: 'Tax', amount: taxAmt]
                }

                itemPayloads << [
                    id: j.id,
                    businessType: code,
                    businessLabel: bizCfg?.label ?: allBusinessLabels[code] ?: code,
                    jobNameId: matchedJob?.id ?: '',
                    serviceName: j.serviceName,
                    sourceDisplay: srcDisp,
                    partyDisplay: partyDisp,
                    partyCharge: partyCharge,
                    serviceCharge: serviceCharge,
                    unitAmount: unitAmt,
                    quantity: qty,
                    serviceChargesTotal: svcTotal,
                    discountPct: discPct,
                    discountAmt: discAmt,
                    taxableAmt: taxable,
                    totalTax: taxAmt,
                    taxBreakdown: taxBreakdown,
                    grandTotal: grand
                ]
            }
            editMap[txnNo] = [
                transactionNumber: txnNo,
                overallStatus: grp.overallStatus ?: 'PENDING',
                customerName: (grp.customerName == 'Walk-in Customer') ? '' : (grp.customerName ?: ''),
                customerMobile: grp.customerMobile ?: '',
                crAmount: (grp.crAmount ?: 0.00G),
                drAmount: (grp.drAmount ?: 0.00G),
                receivedAmount: (grp.receivedAmount ?: 0.00G),
                items: itemPayloads
            ]
        }
        return editMap
    }

    private String ensureUniqueLineJobNumber(String candidate, Set<String> usedJobNumbers = [] as Set<String>) {
        if (!usedJobNumbers.contains(candidate) && !JobOrder.findByJobNumber(candidate)) {
            return candidate
        }
        for (int attempt = 0; attempt < 20; attempt++) {
            String nextNo = generateUniqueJobNumber()
            if (!usedJobNumbers.contains(nextNo)) {
                return nextNo
            }
        }
        return 'JOB-' + System.currentTimeMillis().toString().takeRight(7)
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
