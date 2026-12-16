package com.esevai

import grails.gorm.transactions.Transactional

@Transactional
class BusinessTypeService {

    void ensureSeeded() {
        if (JobNameConfig.count() == 0) {
            BusinessTypeConfig bt1 = BusinessTypeConfig.findByCode('PHOTOCOPY') ?: new BusinessTypeConfig(code: 'PHOTOCOPY', label: 'Photocopy', subLabel: 'Xerox & Scanning', icon: 'bi-files', defaultFee: 10.00G, displayOrder: 1, active: true).save(flush: true, failOnError: true)
            BusinessTypeConfig bt2 = BusinessTypeConfig.findByCode('PRINTOUT') ?: new BusinessTypeConfig(code: 'PRINTOUT', label: 'Printout', subLabel: 'B&W and Color Prints', icon: 'bi-printer-fill', defaultFee: 5.00G, displayOrder: 2, active: true).save(flush: true, failOnError: true)

            JobNameConfig j1 = new JobNameConfig(code: 'COLOR_XEROX', label: 'Color Xerox', defaultFee: 10.00G, serviceCharge: 2.00G, gstApplied: true, routingType: 'INSOURCE', displayOrder: 1, active: true).save(flush: true, failOnError: true)
            JobNameConfig j2 = new JobNameConfig(code: 'LASER_PRINTOUT', label: 'Laser Printout (B&W)', defaultFee: 5.00G, serviceCharge: 1.00G, gstApplied: false, routingType: 'INSOURCE', displayOrder: 2, active: true).save(flush: true, failOnError: true)

            new BusinessJobMapping(businessType: bt1, jobName: j1, displayOrder: 1, active: true).save(flush: true, failOnError: true)
            new BusinessJobMapping(businessType: bt2, jobName: j2, displayOrder: 1, active: true).save(flush: true, failOnError: true)
        }
    }

    private void seedTemplateFieldsForJobName(BusinessTypeConfig cfg, JobNameConfig jn, BigDecimal unitPriceDefault) {
        if (!cfg || !jn) return
        if (JobFieldConfig.countByJobNameAndActive(jn, true) > 0) return

        int order = 1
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
                defaultValue: (unitPriceDefault ?: 0.00G).setScale(2, BigDecimal.ROUND_HALF_UP).toPlainString(),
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
        BusinessJobMapping.findAllByBusinessTypeAndActive(bt, true)
            .findAll { it.jobName?.active == true }
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
            .collect { it.jobName }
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
        BusinessJobMapping.findAllByActive(true).each { BusinessJobMapping bjm ->
            if (bjm.businessType?.active == true && bjm.jobName?.active == true) {
                Long btId = bjm.businessType.id
                counts[btId] = (counts[btId] ?: 0) + 1
            }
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
    Map<Long, List<BusinessTypeConfig>> getBusinessTypesByJobIdMap() {
        Map<Long, List<BusinessTypeConfig>> result = [:].withDefault { [] }
        BusinessJobMapping.findAllByActive(true)
            .findAll { it.businessType?.active == true && it.jobName?.active == true }
            .sort { a, b -> (a.businessType?.displayOrder <=> b.businessType?.displayOrder) ?: (a.id <=> b.id) }
            .each { BusinessJobMapping bjm ->
                result[bjm.jobName.id] << bjm.businessType
            }
        return result
    }

    @Transactional(readOnly = true)
    Map<String, Map> getActiveBusinessTypesMap() {
        Map<String, Map> result = new LinkedHashMap<>()
        List<BusinessTypeConfig> configs = listActiveConfigs()
        if (!configs) return result

        List<BusinessJobMapping> allMappings = BusinessJobMapping.findAllByBusinessTypeInListAndActive(configs, true)
            .findAll { it.jobName?.active == true }
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
        Map<Long, List<JobNameConfig>> jobNamesByBizId = [:].withDefault { [] }
        allMappings.each { BusinessJobMapping bjm ->
            jobNamesByBizId[bjm.businessType.id] << bjm.jobName
        }

        List<JobNameConfig> allJobNames = allMappings.collect { it.jobName }.unique { it.id }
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

        Integer maxOrder = BusinessTypeConfig.createCriteria().get {
            projections { max('displayOrder') }
        } as Integer ?: 0

        BusinessTypeConfig target = existing ?: new BusinessTypeConfig(code: rawCode)
        target.label = label
        target.subLabel = subLabel
        target.icon = icon
        target.requiresCustomer = requiresCustomer
        target.showCustomerOptional = showCustomerOptional
        target.usesQuantity = usesQuantity
        target.defaultFee = defaultFee
        target.displayOrder = existing ? existing.displayOrder : (maxOrder + 1)
        target.active = true
        target.save(flush: true, failOnError: true)

        List<String> initialJobNames = splitCsv(params.servicesCsv?.toString())
        initialJobNames.each { String svcName ->
            JobNameConfig jn = createOrGetJobName(svcName, target.subLabel ?: '', defaultFee)
            linkJobToBusinessType(target, jn, true)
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

        target.label = label
        target.subLabel = subLabel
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
        BusinessJobMapping.where { businessType == config }.deleteAll()

        if (usedCount > 0) {
            config.active = false
            config.save(flush: true, failOnError: true)
        } else {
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

        JobNameConfig existingActive = JobNameConfig.findByCodeAndActive(code, true)
        if (existingActive && BusinessJobMapping.countByJobNameAndActive(existingActive, true) == 0) {
            return [success: false, message: "Job Name '${label}' already exists in Mapping (New)."]
        }

        String oldLabel = config.label
        String desc = config.subLabel ?: ''
        BigDecimal fee = config.defaultFee ?: 0.00

        BusinessJobMapping.where { businessType == config }.deleteAll()

        long usedCount = JobOrder.countByBusinessType(config.code)
        if (usedCount > 0) {
            config.active = false
            config.save(flush: true, failOnError: true)
        } else {
            config.delete(flush: true)
        }

        JobNameConfig jn = createOrGetJobName(label, desc, fee)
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

        JobNameConfig existing = JobNameConfig.findByCode(code)
        if (existing && existing.active && BusinessJobMapping.findByBusinessTypeAndJobNameAndActive(biz, existing, true)) {
            return [success: false, message: "Job Name '${label}' already exists under ${biz.label}."]
        }

        BigDecimal defaultFee = parseBigDecimalOrDefault(params.defaultFee, biz.defaultFee ?: 0.00)
        if (defaultFee == null) {
            return [success: false, message: 'Please enter a valid default fee amount.']
        }

        String description = params.description?.toString()?.trim() ?: (biz.subLabel ?: '')
        JobNameConfig jn = createOrGetJobName(label, description, defaultFee)
        linkJobToBusinessType(biz, jn, isTruthy(params.autoAddTemplateFields))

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

        JobNameConfig conflict = JobNameConfig.findByCodeAndActive(code, true)
        if (conflict && conflict.id != jn.id) {
            return [success: false, message: "Job Name '${label}' already exists."]
        }

        BigDecimal defaultFee = parseBigDecimalOrDefault(params.defaultFee, jn.defaultFee ?: biz.defaultFee ?: 0.00)
        if (defaultFee == null) {
            return [success: false, message: 'Please enter a valid default fee amount.']
        }

        jn.code = code
        jn.label = label
        jn.description = params.description != null ? params.description.toString().trim() : (jn.description ?: '')
        jn.defaultFee = defaultFee
        jn.save(flush: true, failOnError: true)

        linkJobToBusinessType(biz, jn, true)
        return [success: true, message: "Job Name '${label}' updated under ${biz.label}.", jobName: jn, businessType: biz]
    }

    @Transactional(readOnly = true)
    List<JobNameConfig> listUnmappedJobNames() {
        List<Long> mappedJobIds = BusinessJobMapping.findAllByActive(true)
            .findAll { it.businessType?.active == true && it.jobName?.active == true }
            .collect { it.jobName.id }
            .unique()
        JobNameConfig.findAllByActive(true)
            .findAll { !mappedJobIds.contains(it.id) }
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
    }

    @Transactional(readOnly = true)
    List<BusinessJobMapping> listMappedJobMappings() {
        BusinessJobMapping.findAllByActive(true)
            .findAll { it.businessType?.active == true && it.jobName?.active == true }
            .sort { a, b -> (a.businessType?.displayOrder <=> b.businessType?.displayOrder) ?: (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
    }

    @Transactional(readOnly = true)
    List<JobNameConfig> listAllActiveJobNames() {
        JobNameConfig.findAllByActive(true)
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
    }

    Map saveBusinessMaster(Map params) {
        String bizLabel = params.label?.toString()?.trim()
        String desc = params.subLabel?.toString()?.trim()
        String icon = params.icon?.toString()?.trim() ?: 'bi-briefcase-fill'
        List<String> jobLabels = splitCsv(params.servicesCsv?.toString())

        if (!bizLabel && !jobLabels) {
            return [success: false, message: 'Please enter a Business Type Name or Job Name.']
        }

        // Case 1: Only Job Name(s) provided -> create unmapped Job Name(s) in job_name table
        if (!bizLabel) {
            int createdCount = 0
            Integer maxOrder = (JobNameConfig.list().collect { it.displayOrder ?: 0 }.max() ?: 0)
            jobLabels.each { String jLabel ->
                String jCode = buildCode(jLabel, 80)
                if (!jCode) return
                JobNameConfig dup = JobNameConfig.findByCodeAndActive(jCode, true)
                if (dup) return
                JobNameConfig inactive = JobNameConfig.findByCodeAndActive(jCode, false)
                maxOrder++
                JobNameConfig jn = inactive ?: new JobNameConfig(code: jCode)
                jn.label = jLabel
                jn.description = desc ?: ''
                jn.defaultFee = 0.00
                jn.routingType = jn.routingType ?: 'INSOURCE'
                jn.displayOrder = inactive ? (jn.displayOrder ?: maxOrder) : maxOrder
                jn.active = true
                jn.save(flush: true, failOnError: true)
                createdCount++
            }
            if (createdCount == 0) {
                return [success: false, message: 'Entered Job Name already exists or is invalid.']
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
            jobLabels.each { String jLabel ->
                String jCode = buildCode(jLabel, 80)
                if (!jCode) return
                JobNameConfig jn = createOrGetJobName(jLabel, existingBiz.subLabel ?: '', existingBiz.defaultFee ?: 0.00)
                if (!BusinessJobMapping.findByBusinessTypeAndJobNameAndActive(existingBiz, jn, true)) {
                    linkJobToBusinessType(existingBiz, jn, true)
                    addedJobs++
                }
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

    Map mapJobNameToBusinessType(Long jobId, Long businessTypeId, Long mappingId = null) {
        JobNameConfig jn = jobId ? JobNameConfig.get(jobId) : null
        if (!jn || !jn.active) {
            return [success: false, message: 'Job Name not found.']
        }
        BusinessTypeConfig biz = businessTypeId ? BusinessTypeConfig.get(businessTypeId) : null
        if (!biz || !biz.active) {
            return [success: false, message: 'Please select a valid Business Type.']
        }

        BusinessJobMapping existingPair = BusinessJobMapping.findByBusinessTypeAndJobName(biz, jn)
        if (existingPair && existingPair.active) {
            if (mappingId && existingPair.id == mappingId) {
                return [success: true, message: "'${jn.label}' is already mapped to ${biz.label}."]
            }
            return [success: false, message: "Job Name '${jn.label}' is already mapped under ${biz.label}."]
        }

        if (mappingId) {
            BusinessJobMapping currentMap = BusinessJobMapping.get(mappingId)
            if (currentMap) {
                currentMap.businessType = biz
                currentMap.active = true
                currentMap.save(flush: true, failOnError: true)
                seedTemplateFieldsForJobName(biz, jn, jn.defaultFee ?: biz.defaultFee ?: 0.00)
                return [success: true, message: "'${jn.label}' mapped to ${biz.label}."]
            }
        }

        linkJobToBusinessType(biz, jn, true)
        return [success: true, message: "'${jn.label}' mapped to ${biz.label}."]
    }

    Map unmapJobName(Long jobId, Long bizId = null, Long mappingId = null) {
        if (mappingId) {
            BusinessJobMapping mapping = BusinessJobMapping.get(mappingId)
            if (mapping) {
                String label = mapping.jobName?.label ?: 'Job'
                Long mappedBizId = mapping.businessType?.id
                mapping.delete(flush: true)
                return [success: true, message: "'${label}' unmapped.", businessTypeId: mappedBizId]
            }
        }

        JobNameConfig jn = jobId ? JobNameConfig.get(jobId) : null
        if (!jn || !jn.active) {
            return [success: false, message: 'Job Name not found.']
        }
        String label = jn.label
        Long resolvedBizId = bizId
        if (bizId) {
            BusinessTypeConfig bt = BusinessTypeConfig.get(bizId)
            if (bt) {
                BusinessJobMapping.where { businessType == bt && jobName == jn }.deleteAll()
            }
        } else {
            BusinessJobMapping firstMap = BusinessJobMapping.findByJobName(jn)
            resolvedBizId = firstMap?.businessType?.id
            BusinessJobMapping.where { jobName == jn }.deleteAll()
        }
        return [success: true, message: "'${label}' unmapped.", businessTypeId: resolvedBizId]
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
        EsevaiMayyam resolvedMayyam = null
        if (rType == 'OUTSOURCE' && partner) {
            resolvedMayyam = EsevaiMayyam.findByPartyNameAndActive(partner, true)
        } else if (rType == 'INSOURCE') {
            resolvedMayyam = EsevaiMayyam.findByMayyamTypeAndActive('INSOURCE', true)
        }

        jn.routingType = rType
        jn.defaultFee = fee
        jn.partyRate = partyRate
        if (params.containsKey('serviceCharge')) {
            BigDecimal sc = parseBigDecimalOrDefault(params.serviceCharge, 0.00G)
            if (sc != null) jn.serviceCharge = sc
        }
        jn.mayyam = resolvedMayyam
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
        List<BusinessJobMapping> mappings = BusinessJobMapping.findAllByJobName(jn)
        Long bizId = mappings ? mappings[0].businessType?.id : null
        List<String> bizCodes = mappings.collect { it.businessType?.code }.findAll { it }
        long usedCount = bizCodes ? JobOrder.countByBusinessTypeInListAndServiceName(bizCodes, jn.label) : JobOrder.countByServiceName(jn.label)

        BusinessJobMapping.where { jobName == jn }.deleteAll()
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
            businessTypeId: parseLongId(params.businessTypeId) ?: BusinessJobMapping.findByJobNameAndActive(jn, true)?.businessType?.id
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
            businessTypeId: parseLongId(params.businessTypeId) ?: BusinessJobMapping.findByJobNameAndActive(field.jobName, true)?.businessType?.id
        ]
    }

    Map removeJobField(Long id) {
        JobFieldConfig jf = id ? JobFieldConfig.get(id) : null
        if (!jf) {
            return [success: false, message: 'Input field not found.']
        }
        String label = jf.fieldLabel
        Long jobNameId = jf.jobName?.id
        Long bizId = jf.jobName ? BusinessJobMapping.findByJobNameAndActive(jf.jobName, true)?.businessType?.id : null
        jf.delete(flush: true)

        return [
            success: true,
            message: "Input field '${label}' removed.",
            jobNameId: jobNameId,
            businessTypeId: bizId
        ]
    }

    private JobNameConfig createOrGetJobName(String label, String description, BigDecimal defaultFee) {
        String code = buildCode(label, 80)
        JobNameConfig existing = JobNameConfig.findByCode(code)
        if (existing) {
            if (!existing.active) {
                existing.active = true
                existing.label = label
                existing.description = description ?: ''
                existing.defaultFee = defaultFee ?: 0.00G
                existing.save(flush: true, failOnError: true)
            }
            return existing
        }
        Integer maxOrder = JobNameConfig.list().collect { it.displayOrder ?: 0 }.max() ?: 0
        new JobNameConfig(
            code: code,
            label: label,
            description: description ?: '',
            defaultFee: defaultFee ?: 0.00G,
            routingType: 'INSOURCE',
            displayOrder: maxOrder + 1,
            active: true
        ).save(flush: true, failOnError: true)
    }

    private void linkJobToBusinessType(BusinessTypeConfig biz, JobNameConfig jn, boolean seedFields) {
        BusinessJobMapping existing = BusinessJobMapping.findByBusinessTypeAndJobName(biz, jn)
        if (existing) {
            if (!existing.active) {
                existing.active = true
                existing.save(flush: true, failOnError: true)
            }
        } else {
            Integer maxOrder = BusinessJobMapping.findAllByBusinessType(biz).collect { it.displayOrder ?: 0 }.max() ?: 0
            new BusinessJobMapping(
                businessType: biz,
                jobName: jn,
                displayOrder: maxOrder + 1,
                active: true
            ).save(flush: true, failOnError: true)
        }
        if (seedFields) {
            seedTemplateFieldsForJobName(biz, jn, jn.defaultFee ?: biz.defaultFee ?: 0.00G)
        }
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
