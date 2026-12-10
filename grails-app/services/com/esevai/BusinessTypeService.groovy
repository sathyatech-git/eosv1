package com.esevai

import grails.converters.JSON
import grails.gorm.transactions.Transactional
import groovy.json.JsonSlurper

@Transactional
class BusinessTypeService {

    private static final List<Map> DEFAULT_CONFIGS = [
        [
            code: 'PHOTOCOPY',
            label: 'Photocopy',
            subLabel: 'Xerox, Scanning',
            searchAlias: 'xerox',
            icon: 'bi-files',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            defaultFee: 2.00,
            paperSizes: ['A4', 'A3', 'A2', 'A1', 'A0', 'Legal', 'Letter', 'A5'],
            defaultPaperSize: 'A4',
            printSides: ['Single Side', 'Double Side'],
            defaultPrintSide: 'Single Side',
            colorModes: ['Black & White', 'Color'],
            defaultColorMode: 'Black & White',
            services: [
                [name: 'Black & White Xerox', price: 2.00],
                [name: 'Color Xerox', price: 10.00],
                [name: 'Jumbo / Plan Xerox (A2 / A1 / A0)', price: 40.00],
                [name: 'Document Scanning (PDF)', price: 15.00],
                [name: 'Scan & Print Copy', price: 20.00]
            ]
        ],
        [
            code: 'PRINTOUT',
            label: 'Printout',
            subLabel: 'Copies & Price',
            icon: 'bi-printer-fill',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            defaultFee: 5.00,
            paperSizes: ['A4', 'A3', 'A2', 'A1', 'A0', 'Legal', 'Letter', 'A5'],
            defaultPaperSize: 'A4',
            printSides: ['Single Side', 'Double Side'],
            defaultPrintSide: 'Single Side',
            colorModes: ['Black & White', 'Color'],
            defaultColorMode: 'Black & White',
            services: [
                [name: 'Laser Printout (B&W)', price: 5.00],
                [name: 'Color Printout', price: 15.00],
                [name: 'Duplex / Back-to-Back Printout', price: 8.00],
                [name: 'Legal / Bond Paper Printout', price: 15.00]
            ]
        ],
        [
            code: 'MONEY_TRANSFER',
            label: 'Money Transfer',
            subLabel: 'Name & Mobile',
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
        [
            code: 'CERTIFICATES',
            label: 'Certificates',
            subLabel: 'Name & Mobile',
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
        [
            code: 'LAMINATION',
            label: 'Lamination',
            subLabel: 'Copies & Price',
            icon: 'bi-layers-fill',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            defaultFee: 30.00,
            paperSizes: ['A4', 'ID Card', 'Legal', 'A3', 'A2', 'A1', 'A5'],
            defaultPaperSize: 'A4',
            services: [
                [name: 'A4 Pouch Lamination', price: 30.00],
                [name: 'ID / Aadhaar Card Lamination', price: 20.00],
                [name: 'Legal Size Lamination', price: 40.00],
                [name: 'Heavy Gloss Lamination', price: 50.00]
            ]
        ],
        [
            code: 'PHOTOS',
            label: 'Photos',
            subLabel: 'Copies & Price',
            icon: 'bi-camera-fill',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            defaultFee: 40.00,
            paperSizes: ['Passport Size', 'Stamp Size', '4x6', '5x7', 'A4 Photo Sheet'],
            defaultPaperSize: 'Passport Size',
            services: [
                [name: 'Passport Size Photos (8 Nos)', price: 40.00],
                [name: 'Stamp Size Photos', price: 40.00],
                [name: '4x6 Glossy Photo Print', price: 30.00],
                [name: 'Photo Resize / Softcopy', price: 20.00]
            ]
        ],
        [
            code: 'BOOK_BINDING',
            label: 'Book Binding',
            subLabel: 'Copies & Price',
            icon: 'bi-book-fill',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            defaultFee: 40.00,
            paperSizes: ['A4', 'A3', 'A5', 'Legal', 'Letter'],
            defaultPaperSize: 'A4',
            services: [
                [name: 'Spiral Binding', price: 40.00],
                [name: 'Soft Cover Book Binding', price: 60.00],
                [name: 'Hard Cover / Project Binding', price: 150.00],
                [name: 'Wiro Binding', price: 70.00]
            ]
        ],
        [
            code: 'CLAIMS',
            label: 'Claims',
            subLabel: 'Name & Mobile',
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
        [
            code: 'IDENTITY_CARD',
            label: 'Identity Card',
            subLabel: 'Name & Mobile',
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
        [
            code: 'PRINTING_JOBS',
            label: 'Printing Jobs',
            subLabel: 'Copies & Price',
            icon: 'bi-file-earmark-richtext-fill',
            requiresCustomer: false,
            showCustomerOptional: false,
            usesQuantity: true,
            defaultFee: 100.00,
            paperSizes: ['A4', 'A3', 'A2', 'A1', 'A0', 'Legal', 'Custom / Card'],
            defaultPaperSize: 'A4',
            printSides: ['Single Side', 'Double Side'],
            defaultPrintSide: 'Single Side',
            colorModes: ['Color', 'Black & White'],
            defaultColorMode: 'Color',
            services: [
                [name: 'Visiting Cards Print', price: 100.00],
                [name: 'Pamphlet / Flyer Printing', price: 250.00],
                [name: 'Invitation / Notice Printing', price: 200.00],
                [name: 'Custom Bulk Print Job', price: 150.00]
            ]
        ],
        [
            code: 'DOCUMENT_PREPARING',
            label: 'Document Preparing',
            subLabel: 'Quick Work',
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
        [
            code: 'BILL_PAYMENTS',
            label: 'Bill Payments',
            subLabel: 'Quick Billing',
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
        [
            code: 'ONLINE_SERVICES',
            label: 'Online Services',
            subLabel: 'Quick Work',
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
        [
            code: 'TICKET_BOOKING',
            label: 'Ticket Booking',
            subLabel: 'Quick Booking',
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

    private static volatile boolean initialSeedChecked = false

    void ensureSeeded() {
        if (initialSeedChecked) return
        synchronized (BusinessTypeService) {
            if (initialSeedChecked) return
            if (BusinessTypeConfig.count() == 0) {
                DEFAULT_CONFIGS.eachWithIndex { Map item, int idx ->
                    new BusinessTypeConfig(
                        code: item.code as String,
                        label: item.label as String,
                        subLabel: item.subLabel as String,
                        searchAlias: item.searchAlias as String,
                        icon: item.icon as String,
                        requiresCustomer: item.requiresCustomer as boolean,
                        showCustomerOptional: item.showCustomerOptional as boolean,
                        usesQuantity: item.usesQuantity as boolean,
                        defaultFee: (item.defaultFee ?: 0.00) as BigDecimal,
                        paperSizesCsv: item.paperSizes ? (item.paperSizes as List).join(',') : null,
                        defaultPaperSize: item.defaultPaperSize as String,
                        printSidesCsv: item.printSides ? (item.printSides as List).join(',') : null,
                        defaultPrintSide: item.defaultPrintSide as String,
                        colorModesCsv: item.colorModes ? (item.colorModes as List).join(',') : null,
                        defaultColorMode: item.defaultColorMode as String,
                        servicesJson: (item.services as JSON).toString(),
                        displayOrder: idx + 1,
                        active: true
                    ).save(flush: true, failOnError: true)
                }
            }
            initialSeedChecked = true
        }
    }

    @Transactional(readOnly = true)
    List<BusinessTypeConfig> listActiveConfigs() {
        BusinessTypeConfig.findAllByActive(true, [sort: 'displayOrder', order: 'asc'])
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
    }

    @Transactional(readOnly = true)
    Map<String, Map> getActiveBusinessTypesMap() {
        Map<String, Map> result = new LinkedHashMap<>()
        listActiveConfigs().each { BusinessTypeConfig cfg ->
            List<String> paperSizes = splitCsv(cfg.paperSizesCsv)
            List<String> printSides = splitCsv(cfg.printSidesCsv)
            List<String> colorModes = splitCsv(cfg.colorModesCsv)
            List<Map> services = parseServices(cfg.servicesJson, cfg.label, cfg.defaultFee)

            Map entry = [
                id: cfg.id,
                label: cfg.label,
                subLabel: cfg.subLabel ?: '',
                searchAlias: cfg.searchAlias ?: '',
                icon: cfg.icon ?: 'bi-briefcase-fill',
                requiresCustomer: cfg.requiresCustomer == true,
                showCustomerOptional: cfg.showCustomerOptional == true,
                usesQuantity: cfg.usesQuantity == true,
                defaultFee: cfg.defaultFee ?: 0.00,
                services: services
            ]
            if (paperSizes) {
                entry.paperSizes = paperSizes
                entry.defaultPaperSize = cfg.defaultPaperSize ?: paperSizes[0]
            }
            if (printSides) {
                entry.printSides = printSides
                entry.defaultPrintSide = cfg.defaultPrintSide ?: printSides[0]
            }
            if (colorModes) {
                entry.colorModes = colorModes
                entry.defaultColorMode = cfg.defaultColorMode ?: colorModes[0]
            }
            result[cfg.code] = entry
        }
        return result
    }

    @Transactional(readOnly = true)
    Map<String, String> getAllLabelsMap() {
        Map<String, String> labels = [:]
        BusinessTypeConfig.list().each { BusinessTypeConfig cfg ->
            labels[cfg.code] = cfg.label
        }
        return labels
    }

    Map addBusinessType(Map params) {
        String label = params.label?.toString()?.trim()
        if (!label) {
            return [success: false, message: 'Please enter a business type name.']
        }

        String rawCode = label.toUpperCase().replaceAll(/[^A-Z0-9]+/, '_').replaceAll(/^_+|_+$/, '')
        if (!rawCode) {
            return [success: false, message: 'Business type name must contain letters or numbers.']
        }
        if (rawCode.length() > 60) {
            rawCode = rawCode.substring(0, 60)
        }

        BusinessTypeConfig existing = BusinessTypeConfig.findByCode(rawCode)
        if (existing && existing.active) {
            return [success: false, message: "Business type '${label}' already exists."]
        }

        String customerMode = params.customerMode?.toString()?.trim()?.toUpperCase() ?: 'WALK_IN'
        boolean requiresCustomer = (customerMode == 'REQUIRED')
        boolean showCustomerOptional = (customerMode == 'OPTIONAL')
        boolean usesQuantity = ['true', 'on', '1', 'yes'].contains(params.usesQuantity?.toString()?.trim()?.toLowerCase())

        BigDecimal defaultFee = 20.00
        if (params.defaultFee?.toString()?.trim()) {
            try {
                defaultFee = new BigDecimal(params.defaultFee.toString().trim())
                if (defaultFee < 0) defaultFee = 0.00
            } catch (NumberFormatException ignored) {
                return [success: false, message: 'Please enter a valid default fee amount.']
            }
        }

        String subLabel = params.subLabel?.toString()?.trim()
        if (!subLabel) {
            subLabel = usesQuantity ? 'Copies & Price' : (requiresCustomer ? 'Name & Mobile' : 'Quick Service')
        }
        String icon = params.icon?.toString()?.trim() ?: 'bi-briefcase-fill'
        String searchAlias = params.searchAlias?.toString()?.trim()?.toLowerCase() ?: null

        List<String> paperSizes = splitCsv(params.paperSizesCsv?.toString())
        List<String> printSides = ['true', 'on', '1', 'yes'].contains(params.includePrintSide?.toString()?.trim()?.toLowerCase())
            ? ['Single Side', 'Double Side'] : []
        List<String> colorModes = ['true', 'on', '1', 'yes'].contains(params.includeColorMode?.toString()?.trim()?.toLowerCase())
            ? ['Black & White', 'Color'] : []

        List<String> serviceNames = splitCsv(params.servicesCsv?.toString())
        List<Map> services = serviceNames
            ? serviceNames.collect { [name: it, price: defaultFee] }
            : [[name: label, price: defaultFee]]

        Integer maxOrder = BusinessTypeConfig.createCriteria().get {
            projections { max('displayOrder') }
        } as Integer ?: 0

        BusinessTypeConfig target = existing ?: new BusinessTypeConfig(code: rawCode)
        target.label = label
        target.subLabel = subLabel
        target.searchAlias = searchAlias
        target.icon = icon
        target.requiresCustomer = requiresCustomer
        target.showCustomerOptional = showCustomerOptional
        target.usesQuantity = usesQuantity
        target.defaultFee = defaultFee
        target.paperSizesCsv = paperSizes ? paperSizes.join(',') : null
        target.defaultPaperSize = paperSizes ? paperSizes[0] : null
        target.printSidesCsv = printSides ? printSides.join(',') : null
        target.defaultPrintSide = printSides ? printSides[0] : null
        target.colorModesCsv = colorModes ? colorModes.join(',') : null
        target.defaultColorMode = colorModes ? colorModes[0] : null
        target.servicesJson = (services as JSON).toString()
        target.displayOrder = existing ? existing.displayOrder : (maxOrder + 1)
        target.active = true
        target.save(flush: true, failOnError: true)

        return [success: true, message: "Business type '${label}' added successfully.", config: target]
    }

    Map removeBusinessType(Long id) {
        BusinessTypeConfig config = id ? BusinessTypeConfig.get(id) : null
        if (!config || !config.active) {
            return [success: false, message: 'Business type not found.']
        }

        String removedLabel = config.label
        long usedCount = JobOrder.countByBusinessType(config.code)
        if (usedCount > 0) {
            config.active = false
            config.save(flush: true, failOnError: true)
        } else {
            config.delete(flush: true)
        }

        return [success: true, message: "Business type '${removedLabel}' removed."]
    }

    static List<String> splitCsv(String csv) {
        if (!csv) return []
        return csv.split(',').collect { it.trim() }.findAll { it }.unique()
    }

    private static List<Map> parseServices(String jsonText, String fallbackLabel, BigDecimal fallbackFee) {
        if (jsonText) {
            try {
                def parsed = new JsonSlurper().parseText(jsonText)
                if (parsed instanceof List && !parsed.isEmpty()) {
                    return parsed.collect {
                        [name: (it.name ?: fallbackLabel) as String, price: (it.price != null ? (it.price as BigDecimal) : fallbackFee)]
                    }
                }
            } catch (Exception ignored) {}
        }
        return [[name: fallbackLabel ?: 'Service', price: fallbackFee ?: 0.00]]
    }
}
