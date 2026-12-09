package com.esevai

import grails.gorm.transactions.Transactional
import org.hibernate.FetchMode

class JobOrderController {

    private static final Map<String, Map> BUSINESS_TYPES = [
        PHOTOCOPY: [
            label: 'Photocopy',
            subLabel: 'Xerox, Scanning',
            searchAlias: 'xerox',
            icon: 'bi-files',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            paperSizes: ['A4', 'A3', 'A2', 'A1', 'A0', 'Legal', 'Letter', 'A5'],
            defaultPaperSize: 'A4',
            printSides: ['Single Side', 'Double Side'],
            defaultPrintSide: 'Single Side',
            colorModes: ['Black & White', 'Color'],
            defaultColorMode: 'Black & White',
            defaultFee: 2.00,
            services: [
                [name: 'Black & White Xerox', price: 2.00],
                [name: 'Color Xerox', price: 10.00],
                [name: 'Jumbo / Plan Xerox (A2 / A1 / A0)', price: 40.00],
                [name: 'Document Scanning (PDF)', price: 15.00],
                [name: 'Scan & Print Copy', price: 20.00]
            ]
        ],
        PRINTOUT: [
            label: 'Printout',
            subLabel: 'Copies & Price',
            icon: 'bi-printer-fill',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            paperSizes: ['A4', 'A3', 'A2', 'A1', 'A0', 'Legal', 'Letter', 'A5'],
            defaultPaperSize: 'A4',
            printSides: ['Single Side', 'Double Side'],
            defaultPrintSide: 'Single Side',
            colorModes: ['Black & White', 'Color'],
            defaultColorMode: 'Black & White',
            defaultFee: 5.00,
            services: [
                [name: 'Laser Printout (B&W)', price: 5.00],
                [name: 'Color Printout', price: 15.00],
                [name: 'Duplex / Back-to-Back Printout', price: 8.00],
                [name: 'Legal / Bond Paper Printout', price: 15.00]
            ]
        ],
        MONEY_TRANSFER: [
            label: 'Money Transfer',
            subLabel: 'Name & Mobile',
            searchText: 'money transfer dmt imps aeps',
            icon: 'bi-cash-coin',
            requiresCustomer: true,
            showCustomerOptional: false,
            usesQuantity: false,
            defaultFee: 20.00,
            services: [
                [name: 'Domestic Money Transfer (IMPS / NEFT)', price: 20.00],
                [name: 'AEPS Cash Withdrawal', price: 10.00],
                [name: 'Micro-ATM Cash Service', price: 15.00],
                [name: 'Bank Balance / Mini Statement', price: 5.00]
            ]
        ],
        CERTIFICATES: [
            label: 'Certificates',
            subLabel: 'Name & Mobile',
            searchText: 'certificates community income nativity birth death',
            icon: 'bi-award-fill',
            requiresCustomer: true,
            showCustomerOptional: false,
            usesQuantity: false,
            defaultFee: 60.00,
            services: [
                [name: 'Community Certificate', price: 60.00],
                [name: 'Income Certificate', price: 60.00],
                [name: 'Nativity Certificate', price: 60.00],
                [name: 'First Graduate Certificate', price: 60.00],
                [name: 'Residence Certificate', price: 60.00],
                [name: 'OBC / Caste Certificate', price: 60.00],
                [name: 'Birth / Death Certificate', price: 60.00]
            ]
        ],
        LAMINATION: [
            label: 'Lamination',
            subLabel: 'Copies & Price',
            icon: 'bi-layers-fill',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            paperSizes: ['A4', 'ID Card', 'Legal', 'A3', 'A2', 'A1', 'A5'],
            defaultPaperSize: 'A4',
            defaultFee: 30.00,
            services: [
                [name: 'A4 Pouch Lamination', price: 30.00],
                [name: 'ID / Aadhaar Card Lamination', price: 20.00],
                [name: 'Legal Size Lamination', price: 40.00],
                [name: 'Heavy Gloss Lamination', price: 50.00]
            ]
        ],
        PHOTOS: [
            label: 'Photos',
            subLabel: 'Copies & Price',
            icon: 'bi-camera-fill',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            paperSizes: ['Passport Size', 'Stamp Size', '4x6', '5x7', 'A4 Photo Sheet'],
            defaultPaperSize: 'Passport Size',
            defaultFee: 40.00,
            services: [
                [name: 'Passport Size Photos (8 Nos)', price: 40.00],
                [name: 'Stamp Size Photos', price: 40.00],
                [name: '4x6 Glossy Photo Print', price: 30.00],
                [name: 'Photo Resize / Softcopy', price: 20.00]
            ]
        ],
        BOOK_BINDING: [
            label: 'Book Binding',
            subLabel: 'Copies & Price',
            icon: 'bi-book-fill',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            paperSizes: ['A4', 'A3', 'A5', 'Legal', 'Letter'],
            defaultPaperSize: 'A4',
            defaultFee: 40.00,
            services: [
                [name: 'Spiral Binding', price: 40.00],
                [name: 'Soft Cover Book Binding', price: 60.00],
                [name: 'Hard Cover / Project Binding', price: 150.00],
                [name: 'Wiro Binding', price: 70.00]
            ]
        ],
        CLAIMS: [
            label: 'Claims',
            subLabel: 'Name & Mobile',
            searchText: 'claims epfo pf insurance welfare subsidy',
            icon: 'bi-shield-check',
            requiresCustomer: true,
            showCustomerOptional: false,
            usesQuantity: false,
            defaultFee: 100.00,
            services: [
                [name: 'EPFO / PF Withdrawal Claim', price: 100.00],
                [name: 'Insurance Claim Filing', price: 150.00],
                [name: 'Scholarship / Welfare Claim', price: 80.00],
                [name: 'Subsidy / Compensation Claim', price: 100.00]
            ]
        ],
        IDENTITY_CARD: [
            label: 'Identity Card',
            subLabel: 'Name & Mobile',
            searchText: 'identity card id aadhaar pan voter pvc',
            icon: 'bi-person-badge-fill',
            requiresCustomer: true,
            showCustomerOptional: false,
            usesQuantity: false,
            defaultFee: 50.00,
            services: [
                [name: 'PVC Aadhaar / Smart ID Print', price: 50.00],
                [name: 'PAN Card Application / Correction', price: 107.00],
                [name: 'Voter ID Registration / Update', price: 50.00],
                [name: 'Smart Ration / DL Card Print', price: 60.00]
            ]
        ],
        PRINTING_JOBS: [
            label: 'Printing Jobs',
            subLabel: 'Copies & Price',
            icon: 'bi-file-earmark-richtext-fill',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            paperSizes: ['A4', 'A3', 'A2', 'A1', 'A0', 'Legal', 'Custom / Card'],
            defaultPaperSize: 'A4',
            printSides: ['Single Side', 'Double Side'],
            defaultPrintSide: 'Single Side',
            colorModes: ['Color', 'Black & White'],
            defaultColorMode: 'Color',
            defaultFee: 100.00,
            services: [
                [name: 'Visiting Cards Print', price: 100.00],
                [name: 'Pamphlet / Flyer Printing', price: 250.00],
                [name: 'Invitation / Notice Printing', price: 200.00],
                [name: 'Custom Bulk Print Job', price: 150.00]
            ]
        ],
        DOCUMENT_PREPARING: [
            label: 'Document Preparing',
            subLabel: 'Quick Work',
            searchText: 'document preparing typing resume dtp affidavit drafting',
            icon: 'bi-file-earmark-word-fill',
            requiresCustomer: false,
            showCustomerOptional: true,
            usesQuantity: false,
            defaultFee: 50.00,
            services: [
                [name: 'Resume / Bio-Data Preparation', price: 50.00],
                [name: 'Affidavit / Agreement Typing', price: 100.00],
                [name: 'Application / Letter Drafting', price: 50.00],
                [name: 'PDF Merge / Format Preparation', price: 40.00]
            ]
        ],
        BILL_PAYMENTS: [
            label: 'Bill Payments',
            subLabel: 'Quick Billing',
            searchText: 'bill payments eb electricity gas water recharge fastag',
            icon: 'bi-receipt',
            requiresCustomer: false,
            showCustomerOptional: true,
            usesQuantity: false,
            defaultFee: 20.00,
            services: [
                [name: 'EB / Electricity Bill Payment', price: 20.00],
                [name: 'Gas / Water Tax Payment', price: 20.00],
                [name: 'Mobile / DTH / Broadband Recharge', price: 10.00],
                [name: 'FASTag / EMI Payment', price: 20.00]
            ]
        ],
        ONLINE_SERVICES: [
            label: 'Online Services',
            subLabel: 'Quick Work',
            searchText: 'online services portal patta exam passport ration',
            icon: 'bi-globe2',
            requiresCustomer: false,
            showCustomerOptional: true,
            usesQuantity: false,
            defaultFee: 60.00,
            services: [
                [name: 'Patta / Chitta / EC Extract', price: 60.00],
                [name: 'Exam / College Application', price: 100.00],
                [name: 'Passport Seva Online Apply', price: 150.00],
                [name: 'Other Online Portal Service', price: 60.00]
            ]
        ],
        TICKET_BOOKING: [
            label: 'Ticket Booking',
            subLabel: 'Quick Booking',
            searchText: 'ticket booking train bus flight travel',
            icon: 'bi-ticket-perforated-fill',
            requiresCustomer: false,
            showCustomerOptional: true,
            usesQuantity: false,
            defaultFee: 50.00,
            services: [
                [name: 'Train Ticket Booking (IRCTC)', price: 50.00],
                [name: 'Bus Ticket Booking', price: 30.00],
                [name: 'Flight Ticket Booking', price: 150.00],
                [name: 'Temple / Event Ticket Booking', price: 40.00]
            ]
        ]
    ]

    private static final Map<String, String> LEGACY_BUSINESS_LABELS = [
        E_SEVAI: 'E-Sevai Service',
        XEROX_PRINT: 'Xerox & Print',
        SCAN_DTP: 'Scan, DTP & Lamination',
        ONLINE_APPLICATION: 'Online Form & Billing'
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
            legacyBusinessLabels: LEGACY_BUSINESS_LABELS,
            serviceTypes: allServiceNames,
            showForm: params.showForm == 'true',
            formData: params
        ])
    }

    @Transactional
    def save() {
        User user = resolveCurrentUser()
        if (!user) return

        String businessType = (params.businessType ?: 'PHOTOCOPY').trim().toUpperCase()
        if (!BUSINESS_TYPES.containsKey(businessType)) {
            businessType = 'PHOTOCOPY'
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
            flash.error = "Customer name and mobile number are required for ${bizConfig.label} orders."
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

        List<String> allowedPaperSizes = (bizConfig.paperSizes ?: []) as List<String>
        List<String> allowedPrintSides = (bizConfig.printSides ?: []) as List<String>
        List<String> allowedColorModes = (bizConfig.colorModes ?: []) as List<String>

        String paperSize = params.paperSize?.toString()?.trim()
        String printSide = params.printSide?.toString()?.trim()
        String colorMode = params.colorMode?.toString()?.trim()

        String resolvedPaperSize = allowedPaperSizes ? (allowedPaperSizes.contains(paperSize) ? paperSize : (bizConfig.defaultPaperSize as String)) : null
        String resolvedPrintSide = allowedPrintSides ? (allowedPrintSides.contains(printSide) ? printSide : (bizConfig.defaultPrintSide as String)) : null
        String resolvedColorMode = allowedColorModes ? (allowedColorModes.contains(colorMode) ? colorMode : (bizConfig.defaultColorMode as String)) : null

        String jobNumber = generateUniqueJobNumber()
        JobOrder jobOrder = new JobOrder(
            jobNumber: jobNumber,
            businessType: businessType,
            customerName: resolvedCustomerName,
            customerMobile: resolvedCustomerMobile,
            serviceName: serviceName,
            paperSize: resolvedPaperSize,
            printSide: resolvedPrintSide,
            colorMode: resolvedColorMode,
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

        String specSummary = [resolvedPaperSize, resolvedPrintSide, resolvedColorMode].findAll { it }.join(', ')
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
