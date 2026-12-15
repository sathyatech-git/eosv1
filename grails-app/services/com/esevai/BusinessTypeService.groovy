package com.esevai

import grails.converters.JSON
import grails.gorm.transactions.Transactional

@Transactional
class BusinessTypeService {

    private static volatile boolean schemaChecked = false

    void ensureSeeded() {
        if (schemaChecked) return
        synchronized (BusinessTypeService) {
            if (!schemaChecked) {
                try {
                    JobNameConfig.withSession { session ->
                        session.createNativeQuery("ALTER TABLE job_name_config MODIFY COLUMN business_type_id BIGINT NULL").executeUpdate()
                    }
                } catch (Exception ignored) {}
                schemaChecked = true
            }
        }
    }

    private void seedJobNamesForConfig(BusinessTypeConfig cfg, List<Map> services) {
        services.eachWithIndex { Map svc, int idx ->
            String svcName = (svc.name ?: cfg.label) as String
            BigDecimal svcPrice = svc.price != null ? (svc.price as BigDecimal) : (cfg.defaultFee ?: 0.00)
            String jCode = buildCode(svcName, 80)
            JobNameConfig jn = new JobNameConfig(
                businessType: cfg,
                code: jCode,
                label: svcName,
                description: cfg.subLabel ?: '',
                defaultFee: svcPrice,
                displayOrder: idx + 1,
                active: true
            ).save(flush: true, failOnError: true)
            seedTemplateFieldsForJobName(cfg, jn, svcPrice)
        }
    }

    private void seedTemplateFieldsForJobName(BusinessTypeConfig cfg, JobNameConfig jn, BigDecimal unitPriceDefault) {
        int order = 1
        String svcLower = (jn.label ?: '').toLowerCase()

        if (cfg.requiresCustomer || cfg.showCustomerOptional) {
            boolean reqCust = cfg.requiresCustomer == true
            new JobFieldConfig(
                jobName: jn,
                fieldKey: 'customer_name',
                fieldLabel: 'Customer Name',
                fieldType: 'TEXT',
                placeholder: 'e.g. Karthik Raja',
                required: reqCust,
                displayOrder: order++,
                active: true
            ).save(flush: true, failOnError: true)
            new JobFieldConfig(
                jobName: jn,
                fieldKey: 'customer_mobile',
                fieldLabel: 'Customer Mobile',
                fieldType: 'TEL',
                placeholder: '10-digit mobile number',
                required: reqCust,
                displayOrder: order++,
                active: true
            ).save(flush: true, failOnError: true)
        }

        if (cfg.paperSizesCsv) {
            new JobFieldConfig(
                jobName: jn,
                fieldKey: 'paper_size',
                fieldLabel: 'Sheet / Paper Size',
                fieldType: 'SELECT',
                optionsCsv: cfg.paperSizesCsv,
                defaultValue: cfg.defaultPaperSize ?: splitCsv(cfg.paperSizesCsv)[0],
                required: true,
                displayOrder: order++,
                active: true
            ).save(flush: true, failOnError: true)
        }

        if (cfg.printSidesCsv) {
            new JobFieldConfig(
                jobName: jn,
                fieldKey: 'print_side',
                fieldLabel: 'Print Side',
                fieldType: 'SELECT',
                optionsCsv: cfg.printSidesCsv,
                defaultValue: cfg.defaultPrintSide ?: splitCsv(cfg.printSidesCsv)[0],
                required: true,
                displayOrder: order++,
                active: true
            ).save(flush: true, failOnError: true)
        }

        if (cfg.colorModesCsv) {
            String defColor = cfg.defaultColorMode ?: splitCsv(cfg.colorModesCsv)[0]
            if (svcLower.contains('color')) defColor = 'Color'
            else if (svcLower.contains('black & white') || svcLower.contains('(b&w)')) defColor = 'Black & White'
            new JobFieldConfig(
                jobName: jn,
                fieldKey: 'color_mode',
                fieldLabel: 'Color Mode',
                fieldType: 'SELECT',
                optionsCsv: cfg.colorModesCsv,
                defaultValue: defColor,
                required: true,
                displayOrder: order++,
                active: true
            ).save(flush: true, failOnError: true)
        }

        if (cfg.usesQuantity) {
            new JobFieldConfig(
                jobName: jn,
                fieldKey: 'quantity',
                fieldLabel: 'No. of Copies / Qty',
                fieldType: 'NUMBER',
                placeholder: '1',
                defaultValue: '1',
                required: true,
                displayOrder: order++,
                active: true
            ).save(flush: true, failOnError: true)
            new JobFieldConfig(
                jobName: jn,
                fieldKey: 'unit_price',
                fieldLabel: 'Price Per Copy (₹)',
                fieldType: 'NUMBER',
                placeholder: '0.00',
                defaultValue: unitPriceDefault.setScale(2, BigDecimal.ROUND_HALF_UP).toPlainString(),
                required: true,
                displayOrder: order++,
                active: true
            ).save(flush: true, failOnError: true)
        }
    }

    @Transactional(readOnly = true)
    List<BusinessTypeConfig> listActiveConfigs() {
        BusinessTypeConfig.findAllByActive(true, [sort: 'displayOrder', order: 'asc'])
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
    }

    @Transactional(readOnly = true)
    List<JobNameConfig> listJobNamesForBusinessType(Long businessTypeId) {
        if (!businessTypeId) return []
        BusinessTypeConfig bt = BusinessTypeConfig.get(businessTypeId)
        if (!bt || !bt.active) return []
        JobNameConfig.findAllByBusinessTypeAndActive(bt, true, [sort: 'displayOrder', order: 'asc'])
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
    }

    @Transactional(readOnly = true)
    List<JobFieldConfig> listFieldsForJobName(Long jobNameId) {
        if (!jobNameId) return []
        JobNameConfig jn = JobNameConfig.get(jobNameId)
        if (!jn || !jn.active) return []
        JobFieldConfig.findAllByJobNameAndActive(jn, true, [sort: 'displayOrder', order: 'asc'])
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
    }

    @Transactional(readOnly = true)
    Map<Long, Integer> getJobNameCountsByBusinessType() {
        Map<Long, Integer> counts = [:]
        JobNameConfig.findAllByActive(true).each { JobNameConfig jn ->
            Long btId = jn.businessType?.id
            if (btId) counts[btId] = (counts[btId] ?: 0) + 1
        }
        return counts
    }

    @Transactional(readOnly = true)
    Map<Long, Integer> getFieldCountsByJobName(Long businessTypeId) {
        Map<Long, Integer> counts = [:]
        if (!businessTypeId) return counts
        List<JobNameConfig> jobNames = listJobNamesForBusinessType(businessTypeId)
        if (!jobNames) return counts
        JobFieldConfig.findAllByJobNameInListAndActive(jobNames, true).each { JobFieldConfig jf ->
            Long jnId = jf.jobName?.id
            if (jnId) counts[jnId] = (counts[jnId] ?: 0) + 1
        }
        return counts
    }

    @Transactional(readOnly = true)
    Map<String, Map> getActiveBusinessTypesMap() {
        Map<String, Map> result = new LinkedHashMap<>()
        List<BusinessTypeConfig> configs = listActiveConfigs()
        if (!configs) return result

        List<JobNameConfig> allJobNames = JobNameConfig.findAllByBusinessTypeInListAndActive(configs, true)
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
        Map<Long, List<JobNameConfig>> jobNamesByBizId = allJobNames.groupBy { it.businessType?.id }

        List<JobFieldConfig> allFields = allJobNames
            ? JobFieldConfig.findAllByJobNameInListAndActive(allJobNames, true)
                .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
            : []
        Map<Long, List<JobFieldConfig>> fieldsByJobId = allFields.groupBy { it.jobName?.id }

        configs.each { BusinessTypeConfig cfg ->
            List<JobNameConfig> btJobs = jobNamesByBizId[cfg.id] ?: []
            List<Map> jobNameEntries = btJobs.collect { JobNameConfig jn ->
                List<JobFieldConfig> jFields = fieldsByJobId[jn.id] ?: []
                [
                    id: jn.id,
                    code: jn.code,
                    name: jn.label,
                    description: jn.description ?: '',
                    price: jn.defaultFee ?: cfg.defaultFee ?: 0.00,
                    fields: jFields.collect { JobFieldConfig jf ->
                        [
                            id: jf.id,
                            fieldKey: jf.fieldKey,
                            fieldLabel: jf.fieldLabel,
                            fieldType: jf.fieldType,
                            placeholder: jf.placeholder ?: '',
                            options: splitCsv(jf.optionsCsv),
                            defaultValue: jf.defaultValue ?: '',
                            required: jf.required == true
                        ]
                    }
                ]
            }

            result[cfg.code] = [
                id: cfg.id,
                label: cfg.label,
                subLabel: cfg.subLabel ?: '',
                searchAlias: cfg.searchAlias ?: '',
                icon: cfg.icon ?: 'bi-briefcase-fill',
                requiresCustomer: cfg.requiresCustomer == true,
                showCustomerOptional: cfg.showCustomerOptional == true,
                usesQuantity: cfg.usesQuantity == true,
                defaultFee: cfg.defaultFee ?: 0.00,
                jobNames: jobNameEntries,
                services: jobNameEntries.collect { [name: it.name, price: it.price] }
            ]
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

        String rawCode = buildCode(label, 60)
        if (!rawCode) {
            return [success: false, message: 'Business type name must contain letters or numbers.']
        }

        BusinessTypeConfig existing = BusinessTypeConfig.findByCode(rawCode)
        if (existing && existing.active) {
            return [success: false, message: "Business type '${label}' already exists."]
        }

        String customerMode = params.customerMode?.toString()?.trim()?.toUpperCase() ?: 'WALK_IN'
        boolean requiresCustomer = (customerMode == 'REQUIRED')
        boolean showCustomerOptional = (customerMode == 'OPTIONAL')
        boolean usesQuantity = isTruthy(params.usesQuantity)

        BigDecimal defaultFee = parseBigDecimalOrDefault(params.defaultFee, 0.00)
        if (defaultFee == null) {
            return [success: false, message: 'Please enter a valid default fee amount.']
        }

        String subLabel = params.subLabel?.toString()?.trim()
        if (!subLabel) {
            subLabel = usesQuantity ? 'Copies & Price' : (requiresCustomer ? 'Name & Mobile' : 'Quick Service')
        }
        String icon = params.icon?.toString()?.trim() ?: 'bi-briefcase-fill'
        String searchAlias = params.searchAlias?.toString()?.trim()?.toLowerCase() ?: null

        List<String> paperSizes = splitCsv(params.paperSizesCsv?.toString())
        List<String> printSides = isTruthy(params.includePrintSide) ? ['Single Side', 'Double Side'] : []
        List<String> colorModes = isTruthy(params.includeColorMode) ? ['Black & White', 'Color'] : []

        List<String> initialJobNames = splitCsv(params.servicesCsv?.toString())
        List<Map> services = initialJobNames.collect { [name: it, price: defaultFee] }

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
        target.servicesJson = services ? (services as JSON).toString() : null
        target.displayOrder = existing ? existing.displayOrder : (maxOrder + 1)
        target.active = true
        target.save(flush: true, failOnError: true)

        if (initialJobNames) {
            seedJobNamesForConfig(target, services)
        }

        return [success: true, message: "Business type '${label}' added successfully.", config: target]
    }

    Map updateBusinessType(Long id, Map params) {
        BusinessTypeConfig target = id ? BusinessTypeConfig.get(id) : null
        if (!target || !target.active) {
            return [success: false, message: 'Business type not found.']
        }

        String label = params.label?.toString()?.trim()
        if (!label) {
            return [success: false, message: 'Please enter a business type name.']
        }

        String rawCode = buildCode(label, 60)
        if (!rawCode) {
            return [success: false, message: 'Business type name must contain letters or numbers.']
        }

        boolean duplicate = BusinessTypeConfig.findAllByActive(true).any { BusinessTypeConfig bt ->
            bt.id != target.id && (bt.label?.equalsIgnoreCase(label) || bt.code == rawCode)
        }
        if (duplicate) {
            return [success: false, message: "Business type '${label}' already exists."]
        }

        String subLabel = params.subLabel != null ? params.subLabel.toString().trim() : target.subLabel
        String icon = params.icon?.toString()?.trim() ?: target.icon ?: 'bi-briefcase-fill'
        String searchAlias = params.searchAlias?.toString()?.trim()?.toLowerCase() ?: target.searchAlias

        target.label = label
        target.subLabel = subLabel
        target.searchAlias = searchAlias
        target.icon = icon

        if (params.containsKey('customerMode')) {
            String customerMode = params.customerMode?.toString()?.trim()?.toUpperCase() ?: 'WALK_IN'
            target.requiresCustomer = (customerMode == 'REQUIRED')
            target.showCustomerOptional = (customerMode == 'OPTIONAL')
        }
        if (params.containsKey('usesQuantity')) {
            target.usesQuantity = isTruthy(params.usesQuantity)
        }
        if (params.containsKey('defaultFee')) {
            BigDecimal defaultFee = parseBigDecimalOrDefault(params.defaultFee, target.defaultFee ?: 0.00)
            if (defaultFee == null) {
                return [success: false, message: 'Please enter a valid default fee amount.']
            }
            target.defaultFee = defaultFee
        }
        if (params.containsKey('paperSizesCsv')) {
            List<String> paperSizes = splitCsv(params.paperSizesCsv?.toString())
            target.paperSizesCsv = paperSizes ? paperSizes.join(',') : null
            target.defaultPaperSize = paperSizes ? paperSizes[0] : null
        }
        if (params.containsKey('includePrintSide')) {
            List<String> printSides = isTruthy(params.includePrintSide) ? ['Single Side', 'Double Side'] : []
            target.printSidesCsv = printSides ? printSides.join(',') : null
            target.defaultPrintSide = printSides ? printSides[0] : null
        }
        if (params.containsKey('includeColorMode')) {
            List<String> colorModes = isTruthy(params.includeColorMode) ? ['Black & White', 'Color'] : []
            target.colorModesCsv = colorModes ? colorModes.join(',') : null
            target.defaultColorMode = colorModes ? colorModes[0] : null
        }
        target.save(flush: true, failOnError: true)

        return [success: true, message: "Business type '${label}' updated successfully.", config: target]
    }

    Map removeBusinessType(Long id) {
        BusinessTypeConfig config = id ? BusinessTypeConfig.get(id) : null
        if (!config || !config.active) {
            return [success: false, message: 'Business type not found.']
        }

        String removedLabel = config.label
        long usedCount = JobOrder.countByBusinessType(config.code)
        List<JobNameConfig> childJobs = JobNameConfig.findAllByBusinessType(config)

        if (usedCount > 0) {
            childJobs.each { JobNameConfig jn ->
                jn.active = false
                jn.save(flush: true)
            }
            config.active = false
            config.save(flush: true, failOnError: true)
        } else {
            childJobs.each { JobNameConfig jn ->
                JobFieldConfig.findAllByJobName(jn).each { it.delete(flush: true) }
                jn.delete(flush: true)
            }
            config.delete(flush: true)
        }

        return [success: true, message: "Business type '${removedLabel}' removed."]
    }

    Map convertBusinessTypeToJobName(Long id, Map params) {
        BusinessTypeConfig config = id ? BusinessTypeConfig.get(id) : null
        if (!config || !config.active) {
            return [success: false, message: 'Business type not found.']
        }

        String label = params.label?.toString()?.trim()
        if (!label) {
            return [success: false, message: 'Please enter a Job Name.']
        }

        String code = buildCode(label, 80)
        if (!code) {
            return [success: false, message: 'Job Name must contain letters or numbers.']
        }

        JobNameConfig duplicate = JobNameConfig.findByBusinessTypeIsNullAndCodeAndActive(code, true)
        if (duplicate) {
            return [success: false, message: "Job Name '${label}' already exists in Mapping (New)."]
        }

        String oldLabel = config.label
        String desc = config.subLabel ?: ''
        BigDecimal fee = config.defaultFee ?: 0.00

        JobNameConfig.findAllByBusinessType(config).each { JobNameConfig child ->
            child.businessType = null
            child.save(flush: true)
        }

        long usedCount = JobOrder.countByBusinessType(config.code)
        if (usedCount > 0) {
            config.active = false
            config.save(flush: true, failOnError: true)
        } else {
            config.delete(flush: true)
        }

        Integer maxOrder = (JobNameConfig.findAllByBusinessTypeIsNull().collect { it.displayOrder ?: 0 }.max() ?: 0)
        JobNameConfig existingInactive = JobNameConfig.findByBusinessTypeIsNullAndCodeAndActive(code, false)
        JobNameConfig jn = existingInactive ?: new JobNameConfig(businessType: null, code: code)
        jn.label = label
        jn.description = desc
        jn.defaultFee = fee
        jn.routingType = jn.routingType ?: 'INSOURCE'
        jn.displayOrder = existingInactive ? (jn.displayOrder ?: (maxOrder + 1)) : (maxOrder + 1)
        jn.active = true
        jn.save(flush: true, failOnError: true)

        return [success: true, jobName: jn, message: "Changed '${oldLabel}' from Business Type to Job Name '${label}'."]
    }

    Map addJobName(Map params) {
        Long bizId = parseLongId(params.businessTypeId)
        BusinessTypeConfig biz = bizId ? BusinessTypeConfig.get(bizId) : null
        if (!biz || !biz.active) {
            return [success: false, message: 'Please select an active Business Type first.']
        }

        String label = params.label?.toString()?.trim()
        if (!label) {
            return [success: false, message: 'Please enter a Job Name.']
        }

        String code = buildCode(label, 80)
        if (!code) {
            return [success: false, message: 'Job Name must contain letters or numbers.']
        }

        JobNameConfig existing = JobNameConfig.findByBusinessTypeAndCode(biz, code)
        if (existing && existing.active) {
            return [success: false, message: "Job Name '${label}' already exists under ${biz.label}."]
        }

        BigDecimal defaultFee = parseBigDecimalOrDefault(params.defaultFee, biz.defaultFee ?: 0.00)
        if (defaultFee == null) {
            return [success: false, message: 'Please enter a valid default fee amount.']
        }

        Integer maxOrder = JobNameConfig.findAllByBusinessType(biz).collect { it.displayOrder ?: 0 }.max() ?: 0
        String description = params.description?.toString()?.trim() ?: (biz.subLabel ?: '')

        JobNameConfig jn = existing ?: new JobNameConfig(businessType: biz, code: code)
        jn.label = label
        jn.description = description
        jn.defaultFee = defaultFee
        jn.displayOrder = existing ? jn.displayOrder : (maxOrder + 1)
        jn.active = true
        jn.save(flush: true, failOnError: true)

        if (!existing && isTruthy(params.autoAddTemplateFields)) {
            seedTemplateFieldsForJobName(biz, jn, defaultFee)
        }

        return [success: true, message: "Job Name '${label}' added under ${biz.label}.", jobName: jn, businessType: biz]
    }

    Map updateJobName(Long id, Map params) {
        JobNameConfig jn = id ? JobNameConfig.get(id) : null
        if (!jn || !jn.active) {
            return [success: false, message: 'Job Name not found.']
        }

        Long bizId = parseLongId(params.businessTypeId)
        BusinessTypeConfig biz = bizId ? BusinessTypeConfig.get(bizId) : null
        if (!biz || !biz.active) {
            return [success: false, message: 'Please select an active Business Type first.']
        }

        String label = params.label?.toString()?.trim()
        if (!label) {
            return [success: false, message: 'Please enter a Job Name.']
        }

        String code = buildCode(label, 80)
        if (!code) {
            return [success: false, message: 'Job Name must contain letters or numbers.']
        }

        JobNameConfig duplicate = JobNameConfig.findByBusinessTypeAndCodeAndActive(biz, code, true)
        if (duplicate && duplicate.id != jn.id) {
            return [success: false, message: "Job Name '${label}' already exists under ${biz.label}."]
        }

        BigDecimal defaultFee = parseBigDecimalOrDefault(params.defaultFee, jn.defaultFee ?: biz.defaultFee ?: 0.00)
        if (defaultFee == null) {
            return [success: false, message: 'Please enter a valid default fee amount.']
        }

        String description = params.description != null ? params.description.toString().trim() : (jn.description ?: '')

        jn.businessType = biz
        jn.code = code
        jn.label = label
        jn.description = description
        jn.defaultFee = defaultFee
        jn.save(flush: true, failOnError: true)

        return [success: true, message: "Job Name '${label}' updated under ${biz.label}.", jobName: jn, businessType: biz]
    }

    @Transactional(readOnly = true)
    List<JobNameConfig> listUnmappedJobNames() {
        JobNameConfig.findAllByBusinessTypeIsNullAndActive(true)
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
    }

    @Transactional(readOnly = true)
    List<JobNameConfig> listMappedJobNames() {
        JobNameConfig.findAllByBusinessTypeIsNotNullAndActive(true)
            .sort { a, b -> (a.businessType?.displayOrder <=> b.businessType?.displayOrder) ?: (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
    }

    @Transactional(readOnly = true)
    List<JobNameConfig> listAllActiveJobNames() {
        JobNameConfig.findAllByActive(true)
            .sort { a, b -> (a.businessType?.displayOrder ?: 9999) <=> (b.businessType?.displayOrder ?: 9999) ?: (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
    }

    Map saveBusinessMaster(Map params) {
        String bizLabel = params.label?.toString()?.trim()
        String desc = params.subLabel?.toString()?.trim()
        String icon = params.icon?.toString()?.trim() ?: 'bi-briefcase-fill'
        List<String> jobLabels = splitCsv(params.servicesCsv?.toString())

        if (!bizLabel && !jobLabels) {
            return [success: false, message: 'Please enter a Business Type Name or Job Name.']
        }

        // Case 1: Only Job Name(s) provided (no Business Type) -> create as Unmapped ('New' in Mapping)
        if (!bizLabel) {
            int createdCount = 0
            Integer maxOrder = (JobNameConfig.findAllByBusinessTypeIsNull().collect { it.displayOrder ?: 0 }.max() ?: 0)
            jobLabels.each { String jLabel ->
                String jCode = buildCode(jLabel, 80)
                if (!jCode) return
                JobNameConfig dup = JobNameConfig.findByBusinessTypeIsNullAndCodeAndActive(jCode, true)
                if (dup) return
                maxOrder++
                new JobNameConfig(
                    businessType: null,
                    code: jCode,
                    label: jLabel,
                    description: desc ?: '',
                    defaultFee: 0.00,
                    routingType: 'INSOURCE',
                    displayOrder: maxOrder,
                    active: true
                ).save(flush: true, failOnError: true)
                createdCount++
            }
            if (createdCount == 0) {
                return [success: false, message: 'Entered Job Name already exists in New (unmapped) list or is invalid.']
            }
            return [
                success: true,
                message: "${createdCount == 1 ? 'Job Name' : "${createdCount} Job Names"} added to Mapping (New).",
                suggestTab: 'mapping'
            ]
        }

        // Case 2: Business Type Name provided
        String rawCode = buildCode(bizLabel, 60)
        if (!rawCode) {
            return [success: false, message: 'Business Type Name must contain letters or numbers.']
        }

        BusinessTypeConfig existingBiz = BusinessTypeConfig.findByCode(rawCode)
        if (existingBiz && existingBiz.active) {
            if (!jobLabels) {
                return [success: false, message: "Business type '${bizLabel}' already exists. Enter a new Job Name to add under it."]
            }
            if (desc) existingBiz.subLabel = desc
            if (params.icon?.toString()?.trim()) existingBiz.icon = icon
            existingBiz.save(flush: true, failOnError: true)

            int addedJobs = 0
            Integer maxOrder = JobNameConfig.findAllByBusinessType(existingBiz).collect { it.displayOrder ?: 0 }.max() ?: 0
            jobLabels.each { String jLabel ->
                String jCode = buildCode(jLabel, 80)
                if (!jCode) return
                JobNameConfig dup = JobNameConfig.findByBusinessTypeAndCodeAndActive(existingBiz, jCode, true)
                if (dup) return
                maxOrder++
                JobNameConfig jn = new JobNameConfig(
                    businessType: existingBiz,
                    code: jCode,
                    label: jLabel,
                    description: existingBiz.subLabel ?: '',
                    defaultFee: existingBiz.defaultFee ?: 0.00,
                    routingType: 'INSOURCE',
                    displayOrder: maxOrder,
                    active: true
                ).save(flush: true, failOnError: true)
                seedTemplateFieldsForJobName(existingBiz, jn, jn.defaultFee)
                addedJobs++
            }
            if (addedJobs == 0) {
                return [success: false, message: "All entered Job Names already exist under ${existingBiz.label}."]
            }
            return [
                success: true,
                message: "Added ${addedJobs} Job Name(s) under ${existingBiz.label}.",
                config: existingBiz,
                suggestTab: 'master'
            ]
        }

        Map addResult = addBusinessType(params)
        if (addResult.success) {
            addResult.suggestTab = 'master'
        }
        return addResult
    }

    Map mapJobNameToBusinessType(Long jobId, Long businessTypeId) {
        JobNameConfig jn = jobId ? JobNameConfig.get(jobId) : null
        if (!jn || !jn.active) {
            return [success: false, message: 'Job Name not found.']
        }
        BusinessTypeConfig biz = businessTypeId ? BusinessTypeConfig.get(businessTypeId) : null
        if (!biz || !biz.active) {
            return [success: false, message: 'Please select a valid Business Type.']
        }
        JobNameConfig duplicate = JobNameConfig.findByBusinessTypeAndCodeAndActive(biz, jn.code, true)
        if (duplicate) {
            if (duplicate.id == jn.id) {
                return [success: true, message: "'${jn.label}' is already mapped to ${biz.label}."]
            }
            return [success: false, message: "Job Name '${jn.label}' is already mapped under ${biz.label}."]
        }
        Integer maxOrder = JobNameConfig.findAllByBusinessType(biz).collect { it.displayOrder ?: 0 }.max() ?: 0

        if (jn.businessType == null) {
            jn.businessType = biz
            if (!jn.displayOrder || jn.displayOrder < 1) jn.displayOrder = maxOrder + 1
            jn.save(flush: true, failOnError: true)
            if (JobFieldConfig.countByJobNameAndActive(jn, true) == 0) {
                seedTemplateFieldsForJobName(biz, jn, jn.defaultFee ?: biz.defaultFee ?: 0.00)
            }
            return [success: true, message: "'${jn.label}' mapped to ${biz.label}."]
        }

        JobNameConfig target = JobNameConfig.findByBusinessTypeAndCode(biz, jn.code) ?: new JobNameConfig(businessType: biz, code: jn.code)
        target.label = jn.label
        target.description = jn.description
        target.defaultFee = jn.defaultFee ?: biz.defaultFee ?: 0.00
        target.routingType = jn.routingType ?: 'INSOURCE'
        target.partnerName = jn.partnerName
        target.serviceCharge = jn.serviceCharge ?: 0.00G
        target.gstApplied = jn.gstApplied ?: false
        target.displayOrder = maxOrder + 1
        target.active = true
        target.save(flush: true, failOnError: true)

        if (JobFieldConfig.countByJobNameAndActive(target, true) == 0) {
            seedTemplateFieldsForJobName(biz, target, target.defaultFee ?: biz.defaultFee ?: 0.00)
        }
        return [success: true, message: "'${target.label}' mapped to ${biz.label}."]
    }

    Map unmapJobName(Long jobId) {
        JobNameConfig jn = jobId ? JobNameConfig.get(jobId) : null
        if (!jn || !jn.active) {
            return [success: false, message: 'Job Name not found.']
        }
        String label = jn.label
        Long bizId = jn.businessType?.id
        long mappedCopies = JobNameConfig.countByCodeAndBusinessTypeIsNotNullAndActive(jn.code, true)
        long unmappedCopies = JobNameConfig.countByCodeAndBusinessTypeIsNullAndActive(jn.code, true)
        if ((mappedCopies > 1 || unmappedCopies > 0) && jn.businessType != null) {
            removeJobName(jn.id)
        } else {
            jn.businessType = null
            jn.save(flush: true, failOnError: true)
        }
        return [success: true, message: "'${label}' unmapped.", businessTypeId: bizId]
    }

    Map updateJobRouting(Long jobId, Map params) {
        JobNameConfig jn = jobId ? JobNameConfig.get(jobId) : null
        if (!jn || !jn.active) {
            return [success: false, message: 'Please select a valid Job Name.']
        }
        String rType = (params.routingType ?: 'INSOURCE').toString().trim().toUpperCase()
        if (!['INSOURCE', 'OUTSOURCE'].contains(rType)) rType = 'INSOURCE'

        def rawFee = params.containsKey('serviceRate') ? params.serviceRate : params.defaultFee
        BigDecimal fee = parseBigDecimalOrDefault(rawFee, jn.defaultFee ?: 0.00G)
        if (fee == null) {
            return [success: false, message: 'Please enter a valid Service Rate amount.']
        }

        BigDecimal partyRate = (rType == 'OUTSOURCE')
            ? parseBigDecimalOrDefault(params.partyRate, 0.00G)
            : 0.00G
        if (partyRate == null) {
            return [success: false, message: 'Please enter a valid Party Rate amount.']
        }

        boolean gstApplied = params.gstApplied != null &&
            ['true', 'on', '1', 'yes'].contains(params.gstApplied.toString().trim().toLowerCase())

        BigDecimal sgst = gstApplied ? (parseBigDecimalOrDefault(params.sgstPercent, 0.00G) ?: 0.00G) : 0.00G
        BigDecimal igst = gstApplied ? (parseBigDecimalOrDefault(params.igstPercent, 0.00G) ?: 0.00G) : 0.00G
        BigDecimal cgst = gstApplied ? (parseBigDecimalOrDefault(params.cgstPercent, 0.00G) ?: 0.00G) : 0.00G
        if (sgst > 100.0G) sgst = 100.0G
        if (igst > 100.0G) igst = 100.0G
        if (cgst > 100.0G) cgst = 100.0G

        String partner = params.partnerName?.toString()?.trim()
        jn.routingType = rType
        jn.defaultFee = fee
        jn.partyRate = partyRate
        if (params.containsKey('serviceCharge')) {
            BigDecimal sc = parseBigDecimalOrDefault(params.serviceCharge, 0.00G)
            if (sc != null) jn.serviceCharge = sc
        }
        jn.partnerName = (rType == 'OUTSOURCE') ? (partner ?: null) : null
        jn.gstApplied = gstApplied
        jn.routingConfigured = true
        jn.sgstPercent = sgst
        jn.igstPercent = igst
        jn.cgstPercent = cgst
        jn.save(flush: true, failOnError: true)
        return [
            success: true,
            jobName: jn,
            message: "Routing saved for '${jn.label}' (${rType == 'OUTSOURCE' ? 'Outsource' : 'Insource'})."
        ]
    }

    Map removeJobName(Long id) {
        JobNameConfig jn = id ? JobNameConfig.get(id) : null
        if (!jn || !jn.active) {
            return [success: false, message: 'Job Name not found.']
        }

        String label = jn.label
        Long bizId = jn.businessType?.id
        long usedCount = jn.businessType ? JobOrder.countByBusinessTypeAndServiceName(jn.businessType.code, jn.label) : 0L
        if (usedCount > 0) {
            jn.active = false
            jn.save(flush: true, failOnError: true)
        } else {
            JobFieldConfig.findAllByJobName(jn).each { it.delete(flush: true) }
            jn.delete(flush: true)
        }

        return [success: true, message: "Job Name '${label}' removed.", businessTypeId: bizId]
    }

    Map addJobField(Map params) {
        Long jobNameId = parseLongId(params.jobNameId)
        JobNameConfig jn = jobNameId ? JobNameConfig.get(jobNameId) : null
        if (!jn || !jn.active) {
            return [success: false, message: 'Please select an active Job Name first.']
        }

        String fieldLabel = params.fieldLabel?.toString()?.trim()
        if (!fieldLabel) {
            return [success: false, message: 'Please enter a field label.']
        }

        String fieldType = (params.fieldType ?: 'TEXT').toString().trim().toUpperCase()
        if (!['TEXT', 'NUMBER', 'TEL', 'DATE', 'SELECT', 'TEXTAREA'].contains(fieldType)) {
            fieldType = 'TEXT'
        }

        String optionsCsv = splitCsv(params.optionsCsv?.toString()).join(',')
        if (fieldType == 'SELECT' && !optionsCsv) {
            return [success: false, message: 'Please provide comma-separated dropdown options for Select field type.']
        }

        String baseKey = buildCode(fieldLabel, 50).toLowerCase()
        if (!baseKey) {
            baseKey = 'field_' + System.currentTimeMillis().toString().takeRight(4)
        }
        String fieldKey = baseKey
        int suffix = 2
        while (JobFieldConfig.findByJobNameAndFieldKeyAndActive(jn, fieldKey, true)) {
            fieldKey = "${baseKey}_${suffix}"
            suffix++
        }

        Integer maxOrder = JobFieldConfig.findAllByJobName(jn).collect { it.displayOrder ?: 0 }.max() ?: 0

        JobFieldConfig field = new JobFieldConfig(
            jobName: jn,
            fieldKey: fieldKey,
            fieldLabel: fieldLabel,
            fieldType: fieldType,
            placeholder: params.placeholder?.toString()?.trim() ?: null,
            optionsCsv: fieldType == 'SELECT' ? optionsCsv : null,
            defaultValue: params.defaultValue?.toString()?.trim() ?: null,
            required: isTruthy(params.required),
            displayOrder: maxOrder + 1,
            active: true
        ).save(flush: true, failOnError: true)

        return [
            success: true,
            message: "Field '${fieldLabel}' added to ${jn.label}.",
            field: field,
            jobNameId: jn.id,
            businessTypeId: jn.businessType?.id
        ]
    }

    Map updateJobField(Long id, Map params) {
        JobFieldConfig field = id ? JobFieldConfig.get(id) : null
        if (!field || !field.active) {
            return [success: false, message: 'Input field not found.']
        }

        String fieldLabel = params.fieldLabel?.toString()?.trim()
        if (!fieldLabel) {
            return [success: false, message: 'Please enter a field label.']
        }

        String fieldType = (params.fieldType ?: 'TEXT').toString().trim().toUpperCase()
        if (!['TEXT', 'NUMBER', 'TEL', 'DATE', 'SELECT', 'TEXTAREA'].contains(fieldType)) {
            fieldType = 'TEXT'
        }

        String optionsCsv = splitCsv(params.optionsCsv?.toString()).join(',')
        if (fieldType == 'SELECT' && !optionsCsv) {
            return [success: false, message: 'Please provide comma-separated dropdown options for Select field type.']
        }

        field.fieldLabel = fieldLabel
        field.fieldType = fieldType
        field.placeholder = params.placeholder?.toString()?.trim() ?: null
        field.optionsCsv = fieldType == 'SELECT' ? optionsCsv : null
        field.defaultValue = params.defaultValue?.toString()?.trim() ?: null
        field.required = isTruthy(params.required)
        field.save(flush: true, failOnError: true)

        return [
            success: true,
            message: "Field '${fieldLabel}' updated.",
            field: field,
            jobNameId: field.jobName?.id,
            businessTypeId: field.jobName?.businessType?.id
        ]
    }

    Map removeJobField(Long id) {
        JobFieldConfig jf = id ? JobFieldConfig.get(id) : null
        if (!jf) {
            return [success: false, message: 'Input field not found.']
        }
        String label = jf.fieldLabel
        Long jobNameId = jf.jobName?.id
        Long bizId = jf.jobName?.businessType?.id
        jf.delete(flush: true)

        return [
            success: true,
            message: "Input field '${label}' removed.",
            jobNameId: jobNameId,
            businessTypeId: bizId
        ]
    }

    static List<String> splitCsv(String csv) {
        if (!csv) return []
        return csv.split(',').collect { it.trim() }.findAll { it }.unique()
    }

    private static String buildCode(String label, int maxLen) {
        String raw = (label ?: '').toUpperCase().replaceAll(/[^A-Z0-9]+/, '_').replaceAll(/^_+|_+$/, '')
        return raw.length() > maxLen ? raw.substring(0, maxLen) : raw
    }

    private static boolean isTruthy(def val) {
        ['true', 'on', '1', 'yes'].contains(val?.toString()?.trim()?.toLowerCase())
    }

    private static Long parseLongId(def val) {
        try {
            return val?.toString()?.trim() ? Long.parseLong(val.toString().trim()) : null
        } catch (NumberFormatException ignored) {
            return null
        }
    }

    private static BigDecimal parseBigDecimalOrDefault(def val, BigDecimal fallback) {
        if (!val?.toString()?.trim()) return fallback
        try {
            BigDecimal num = new BigDecimal(val.toString().trim())
            return num < 0 ? 0.00 : num
        } catch (NumberFormatException ignored) {
            return null
        }
    }

}
