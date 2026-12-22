package com.esevai

import grails.converters.JSON
import grails.gorm.transactions.Transactional
import java.math.RoundingMode

class JobOrderController {

    AuthService authService
    BusinessTypeService businessTypeService

    def index() {
        def account = resolveCurrentAccount()
        if (!account) return

        businessTypeService.ensureSeeded()
        boolean isAdmin = account.isAdmin()
        List<JobOrder> jobOrders = fetchJobOrdersForAccount(account, isAdmin)
        Map<String, Map> businessTypes = businessTypeService.getActiveBusinessTypesMap()
        Map<String, String> allBusinessLabels = businessTypeService.getAllLabelsMap()
        List<String> allServiceNames = businessTypes.values().collectMany { it.services.collect { s -> s.name as String } }.unique()
        String defaultBusinessType = businessTypes.keySet().find { true } ?: ''
        User shopUser = (account instanceof User && account.shopName) ? (account as User) : null
        List<EsevaiMayyam> partyDetails = EsevaiMayyam.findAllByActive(true, [sort: 'partyName', order: 'asc'])
        String storeName = shopUser?.shopName
            ?: partyDetails.find { it.mayyamType == 'INSOURCE' }?.partyName
            ?: User.findByApprovalStatus('APPROVED', [sort: 'id', order: 'asc'])?.shopName
            ?: 'E-Sevai Store'

        render(view: 'index', model: [
            user: account,
            shop: shopUser,
            storeName: storeName,
            partyDetails: partyDetails,
            isAdmin: isAdmin,
            roleTitle: isAdmin ? 'Administrator' : (account.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : 'Customer'),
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
        String businessType = (params.businessType ?: defaultKey).trim().toUpperCase()
        if (!businessTypes.containsKey(businessType)) {
            businessType = defaultKey
        }
        Map bizConfig = businessTypes[businessType]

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
        BigDecimal feeAmount = 0.00G

        if (params.orderMode?.toString()?.trim() == 'summary') {
            int parsedQty = 1
            try {
                if (params.quantity?.toString()?.trim()) {
                    parsedQty = Integer.parseInt(params.quantity.toString().trim())
                }
            } catch (NumberFormatException ignored) {}
            quantity = Math.max(1, parsedQty)

            BigDecimal partyCharges = ((selectedJobCfg.partyCharge ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
            BigDecimal serviceCharge = ((selectedJobCfg.serviceCharge ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
            unitPrice = (partyCharges + serviceCharge).setScale(2, RoundingMode.HALF_UP)
            BigDecimal serviceChargesTotal = (unitPrice * quantity).setScale(2, RoundingMode.HALF_UP)

            BigDecimal discountPercent = 0.00G
            if (params.discount?.toString()?.trim()) {
                try {
                    discountPercent = new BigDecimal(params.discount.toString().trim())
                } catch (NumberFormatException ignored) {
                    flash.error = 'Please enter a valid numeric Discount (%).'
                    redirect(action: 'index', params: [showForm: 'true'])
                    return
                }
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
            feeAmount = (taxableAmt + totalTax).setScale(2, RoundingMode.HALF_UP)

            String sourceDisplay = ((selectedJobCfg.routingType ?: 'INSOURCE') == 'OUTSOURCE') ? 'Outsource' : 'Insource'
            String partyDisplay = selectedJobCfg.partyName?.toString()?.trim() ?: (sourceDisplay == 'Insource' ? 'In-House Store' : 'Unassigned')
            extraCustomValues << [key: 'source_type', label: 'Source', value: sourceDisplay]
            extraCustomValues << [key: 'party_name', label: 'Party', value: partyDisplay]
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
        def account = resolveCurrentAccount()
        if (!account) return

        JobOrder jobOrder = id ? JobOrder.get(id) : null
        if (!jobOrder || !canAccessJobOrder(account, jobOrder)) {
            flash.error = 'Job order not found.'
            redirect(action: 'index')
            return
        }

        String jobNo = jobOrder.jobNumber
        jobOrder.delete(flush: true)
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

    private List<JobOrder> fetchJobOrdersForAccount(def account, boolean isAdmin) {
        if (isAdmin) {
            return JobOrder.list(sort: 'dateCreated', order: 'desc', max: 100)
        }
        if (account instanceof User) {
            return JobOrder.findAllByCreatedBy(account as User, [sort: 'dateCreated', order: 'desc', max: 100])
        }
        return []
    }

    private boolean canAccessJobOrder(def account, JobOrder jobOrder) {
        if (account.isAdmin()) return true
        return (account instanceof User) && jobOrder.createdBy?.id == (account as User).id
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
