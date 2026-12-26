package com.esevai

import grails.gorm.transactions.Transactional
import org.hibernate.FetchMode
import java.math.RoundingMode

@Transactional
class BusinessTypeService {

    private static volatile boolean schemaChecked = false
    private static volatile boolean priceDetailsDirty = true

    void markPriceDetailsDirty() {
        priceDetailsDirty = true
    }

    void syncAllPriceDetailsIfNeeded() {
        if (priceDetailsDirty || PriceDetail.count() == 0) {
            syncAllPriceDetails()
        }
    }

    void ensureSeeded() {
        if (schemaChecked) return
        synchronized (BusinessTypeService) {
            if (!schemaChecked) {
                try {
                    BusinessTypeConfig.withSession { session ->
                        List<Object[]> colRows = session.createNativeQuery(
                            "SELECT TABLE_NAME, COLUMN_NAME FROM information_schema.columns " +
                            "WHERE table_schema = DATABASE() AND table_name IN ('tax_master','business_job_mapping','job_order','tax_job_mapping')"
                        ).list() as List<Object[]>
                        Map<String, Set<String>> colsByTable = [:].withDefault { [] as Set<String> }
                        colRows.each { Object[] r ->
                            if (r[0] && r[1]) colsByTable[r[0].toString().toLowerCase()] << r[1].toString().toLowerCase()
                        }

                        if (colsByTable['tax_master']?.contains('tax_rate')) {
                            session.createNativeQuery("ALTER TABLE tax_master DROP COLUMN tax_rate").executeUpdate()
                        }
                        ['business_type_name', 'job_name_label', 'sgst_percent', 'cgst_percent', 'igst_percent', 'partner_name', 'service_charge'].each { String col ->
                            if (colsByTable['business_job_mapping']?.contains(col)) {
                                session.createNativeQuery("ALTER TABLE business_job_mapping DROP COLUMN ${col}").executeUpdate()
                            }
                        }

                        if (colsByTable.containsKey('tax_master') && !colsByTable['tax_master'].isEmpty()) {
                            migrateLegacyTaxMaster(session)
                            List fks = session.createNativeQuery(
                                "SELECT TABLE_NAME, CONSTRAINT_NAME FROM information_schema.KEY_COLUMN_USAGE " +
                                "WHERE TABLE_SCHEMA = DATABASE() AND REFERENCED_TABLE_NAME = 'tax_master'"
                            ).list()
                            fks.each { row ->
                                String tbl = row[0]?.toString()
                                String fkName = row[1]?.toString()
                                if (tbl && fkName) {
                                    session.createNativeQuery("ALTER TABLE `${tbl}` DROP FOREIGN KEY `${fkName}`").executeUpdate()
                                }
                            }
                            if (colsByTable['tax_job_mapping']?.contains('tax_master_id')) {
                                session.createNativeQuery("ALTER TABLE tax_job_mapping DROP COLUMN tax_master_id").executeUpdate()
                            }
                            session.createNativeQuery("DROP TABLE IF EXISTS tax_master").executeUpdate()
                        }
                        if (colsByTable['job_order']?.contains('active')) {
                            session.createNativeQuery("UPDATE job_order SET active = 1 WHERE active IS NULL").executeUpdate()
                        }
                        if (colsByTable['tax_job_mapping']?.contains('active')) {
                            session.createNativeQuery("UPDATE tax_job_mapping SET active = 1 WHERE active IS NULL").executeUpdate()
                        }
                    }
                } catch (Exception ignored) {}
                schemaChecked = true
            }
        }
        try {
            syncAllPriceDetailsIfNeeded()
        } catch (Exception ignored) {}
    }

    private void migrateLegacyTaxMaster(def session) {
        List rows = session.createNativeQuery(
            "SELECT id, tax_name, tax_category, master_type, description, mapped_tax_type_id " +
            "FROM tax_master ORDER BY id ASC"
        ).list()
        Map<Long, TaxTypeConfig> typeCfgByMasterId = [:]
        Map<Long, TaxNameConfig> nameCfgByMasterId = [:]

        rows.each { row ->
            Long id = (row[0] as Number)?.longValue()
            String taxName = row[1]?.toString()?.trim()
            String taxCat = (row[2]?.toString()?.trim()?.toUpperCase() == 'NORMAL_TAX') ? 'NORMAL_TAX' : 'GST'
            String mType = (row[3]?.toString()?.trim()?.toUpperCase() ?: '')
            String desc = row[4]?.toString()?.trim()
            if (!taxName) return

            boolean isType = (mType == 'TAX_TYPE') ||
                (!mType && (desc?.equalsIgnoreCase('Tax Type') || taxName.toUpperCase() in ['GST', 'NORMAL TAX', 'COMMON TAX', 'OTHER TAX']))
            if (isType) {
                String tCode = buildCode(taxName, 60) ?: ('TAX_TYPE_' + id)
                TaxTypeConfig tt = TaxTypeConfig.findByCode(tCode) ?: TaxTypeConfig.findByLabel(taxName)
                if (!tt) {
                    tt = new TaxTypeConfig(
                        code: tCode,
                        label: taxName,
                        taxCategory: taxCat,
                        description: desc,
                        displayOrder: ((TaxTypeConfig.count() ?: 0) + 1) as int,
                        active: true
                    ).save(flush: true, failOnError: true)
                }
                typeCfgByMasterId[id] = tt
            } else {
                String nCode = buildCode(taxName, 80) ?: ('TAX_NAME_' + id)
                TaxNameConfig tn = TaxNameConfig.findByCode(nCode) ?: TaxNameConfig.findByLabel(taxName)
                if (!tn) {
                    tn = new TaxNameConfig(
                        code: nCode,
                        label: taxName,
                        taxCategory: taxCat,
                        description: desc,
                        displayOrder: ((TaxNameConfig.count() ?: 0) + 1) as int,
                        active: true
                    ).save(flush: true, failOnError: true)
                }
                nameCfgByMasterId[id] = tn
            }
        }

        rows.each { row ->
            Long id = (row[0] as Number)?.longValue()
            Long mappedId = (row[5] as Number)?.longValue()
            if (mappedId != null) {
                TaxTypeConfig tt = typeCfgByMasterId[mappedId]
                TaxNameConfig tn = nameCfgByMasterId[id]
                if (tt && tn && !TaxTypeMapping.findByTaxTypeAndTaxName(tt, tn)) {
                    int nextOrd = ((TaxTypeMapping.findAllByTaxType(tt).collect { it.displayOrder ?: 0 }.max() ?: 0) + 1)
                    new TaxTypeMapping(
                        taxType: tt,
                        taxName: tn,
                        displayOrder: nextOrd,
                        active: true
                    ).save(flush: true, failOnError: true)
                }
            }
        }

        Number hasTjmLegacyCol = session.createNativeQuery(
            "SELECT COUNT(*) FROM information_schema.columns " +
            "WHERE table_schema = DATABASE() AND table_name = 'tax_job_mapping' AND column_name = 'tax_master_id'"
        ).uniqueResult() as Number
        if (hasTjmLegacyCol && hasTjmLegacyCol.intValue() > 0) {
            session.createNativeQuery(
                "UPDATE tax_job_mapping tjm " +
                "JOIN tax_master tm ON tm.id = tjm.tax_master_id " +
                "JOIN tax_name tn ON tn.label = tm.tax_name " +
                "SET tjm.tax_name_id = tn.id " +
                "WHERE tjm.tax_name_id IS NULL"
            ).executeUpdate()
        }
    }

    void syncAllPriceDetails() {
        List<BusinessJobMapping> allMappings = BusinessJobMapping.createCriteria().list {
            eq('active', true)
            fetchMode('businessType', FetchMode.JOIN)
            fetchMode('jobName', FetchMode.JOIN)
            fetchMode('mayyam', FetchMode.JOIN)
        } as List<BusinessJobMapping>
        List<BusinessJobMapping> activeMappings = allMappings.findAll {
            it.businessType?.active == true && it.jobName?.active == true
        }
        Set<Long> configuredBjmJobIds = activeMappings
            .findAll { it.routingConfigured == true || it.serviceRate != null }
            .collect { it.jobName.id } as Set<Long>

        List<JobNameConfig> allJobs = activeMappings.collect { it.jobName }.unique { it.id }
        List<TaxJobMapping> allTaxes = allJobs ? (TaxJobMapping.createCriteria().list {
            'in'('jobName', allJobs)
            or {
                eq('active', true)
                isNull('active')
            }
            fetchMode('taxName', FetchMode.JOIN)
            fetchMode('businessType', FetchMode.JOIN)
        } as List<TaxJobMapping>) : []
        Map<Long, List<TaxJobMapping>> taxByJobId = allTaxes
            .findAll { it.jobName?.id != null && it.taxName != null }
            .groupBy { it.jobName.id }
        String insourceStoreName = resolveInsourceShopName()

        Map<String, PriceDetail> existingPdMap = [:]
        PriceDetail.list().each { PriceDetail existingPd ->
            if (existingPd.businessType && existingPd.jobName) {
                existingPdMap["${existingPd.businessType.id}:${existingPd.jobName.id}"] = existingPd
            }
        }

        boolean anySaved = false
        Set<String> activeKeys = new LinkedHashSet<>()
        activeMappings.each { BusinessJobMapping bjm ->
            BusinessTypeConfig bt = bjm.businessType
            JobNameConfig jn = bjm.jobName
            String pairKey = "${bt.id}:${jn.id}"
            activeKeys.add(pairKey)

            Map routingState = resolveMappingRoutingState(bjm, jn, configuredBjmJobIds.contains(jn.id))
            String rMode = (routingState.routingType ?: 'INSOURCE').toString().toUpperCase()
            EsevaiMayyam effMayyam = routingState.mayyam as EsevaiMayyam
            String resolvedParty = (rMode == 'OUTSOURCE')
                ? (effMayyam?.partyName ?: routingState.partnerName ?: 'Unassigned')
                : (effMayyam?.partyName ?: insourceStoreName)
            BigDecimal svcRate = [((routingState.serviceRate ?: 0.00G) as BigDecimal), 0.00G].max().setScale(2, RoundingMode.HALF_UP)
            BigDecimal prVal = routingState.partyRate as BigDecimal
            BigDecimal scVal = routingState.serviceCharge as BigDecimal
            BigDecimal rawPr = (prVal != null && prVal > 0.00G) ? prVal : ((scVal != null && scVal > 0.00G) ? scVal : 0.00G)
            BigDecimal partyRate = (rMode == 'OUTSOURCE') ? [rawPr, 0.00G].max().setScale(2, RoundingMode.HALF_UP) : 0.00G
            BigDecimal baseTotal = (svcRate + partyRate).setScale(2, RoundingMode.HALF_UP)

            boolean gstOn = (routingState.gstApplied == true)
            BigDecimal taxPct = 0.00G
            BigDecimal taxAmt = 0.00G
            if (gstOn) {
                List<TaxJobMapping> validTaxes = (taxByJobId[jn.id] ?: [])
                List<TaxJobMapping> scoped = validTaxes.findAll { it.businessType == null || it.businessType.id == bt.id }
                Map<Long, TaxJobMapping> dedup = new LinkedHashMap<>()
                scoped.each { TaxJobMapping tjm ->
                    Long tnId = tjm.taxName?.id ?: tjm.id
                    TaxJobMapping prev = dedup[tnId]
                    if (!prev || (tjm.businessType != null && prev.businessType == null)) {
                        dedup[tnId] = tjm
                    }
                }
                List<TaxJobMapping> uniq = dedup.values() as List<TaxJobMapping>
                if (!uniq.isEmpty()) {
                    List<TaxJobMapping> normalList = uniq.findAll { (it.taxName?.taxCategory ?: '').toUpperCase() == 'NORMAL_TAX' }
                    List<TaxJobMapping> gstList = uniq.findAll { (it.taxName?.taxCategory ?: 'GST').toUpperCase() != 'NORMAL_TAX' }
                    if (!gstList.isEmpty() || normalList.isEmpty()) {
                        BigDecimal sPct = [100.00G, (uniq.sum { it.sgstPercent ?: 0.00G } ?: 0.00G)].min()
                        BigDecimal cPct = [100.00G, (uniq.sum { it.cgstPercent ?: 0.00G } ?: 0.00G)].min()
                        BigDecimal iPct = [100.00G, (uniq.sum { it.igstPercent ?: 0.00G } ?: 0.00G)].min()
                        taxPct += (sPct + cPct + iPct)
                        taxAmt += (baseTotal * sPct / 100.00G).setScale(2, RoundingMode.HALF_UP)
                        taxAmt += (baseTotal * cPct / 100.00G).setScale(2, RoundingMode.HALF_UP)
                        taxAmt += (baseTotal * iPct / 100.00G).setScale(2, RoundingMode.HALF_UP)
                    }
                    normalList.each { TaxJobMapping nt ->
                        BigDecimal nPct = [(nt.taxPercent ?: 0.00G), 0.00G].max()
                        taxPct += nPct
                        taxAmt += (baseTotal * nPct / 100.00G).setScale(2, RoundingMode.HALF_UP)
                    }
                } else if (validTaxes.isEmpty()) {
                    BigDecimal sPct = [((routingState.sgstPercent ?: 0.00G) as BigDecimal), 0.00G].max()
                    BigDecimal cPct = [((routingState.cgstPercent ?: 0.00G) as BigDecimal), 0.00G].max()
                    BigDecimal iPct = [((routingState.igstPercent ?: 0.00G) as BigDecimal), 0.00G].max()
                    taxPct = sPct + cPct + iPct
                    taxAmt += (baseTotal * sPct / 100.00G).setScale(2, RoundingMode.HALF_UP)
                    taxAmt += (baseTotal * cPct / 100.00G).setScale(2, RoundingMode.HALF_UP)
                    taxAmt += (baseTotal * iPct / 100.00G).setScale(2, RoundingMode.HALF_UP)
                }
            }
            taxPct = taxPct.setScale(2, RoundingMode.HALF_UP)
            taxAmt = taxAmt.setScale(2, RoundingMode.HALF_UP)
            BigDecimal gTotal = (baseTotal + taxAmt).setScale(2, RoundingMode.HALF_UP)

            PriceDetail pd = existingPdMap[pairKey] ?: new PriceDetail(businessType: bt, jobName: jn)
            boolean isDirty = (pd.id == null) ||
                pd.routingType != rMode ||
                pd.mayyam?.id != effMayyam?.id ||
                pd.partyName != resolvedParty ||
                pd.serviceRate != svcRate ||
                pd.partyRate != partyRate ||
                pd.taxPercent != taxPct ||
                pd.taxAmount != taxAmt ||
                pd.grandTotal != gTotal ||
                pd.gstApplied != gstOn ||
                pd.active != true
            if (isDirty) {
                pd.routingType = rMode
                pd.mayyam = effMayyam
                pd.partyName = resolvedParty
                pd.serviceRate = svcRate
                pd.partyRate = partyRate
                pd.taxPercent = taxPct
                pd.taxAmount = taxAmt
                pd.grandTotal = gTotal
                pd.gstApplied = gstOn
                pd.active = true
                pd.save(flush: false, failOnError: true)
                anySaved = true
            }
        }

        existingPdMap.values().each { PriceDetail pd ->
            String key = pd.businessType ? "${pd.businessType.id}:${pd.jobName?.id}" : null
            if ((!key || !activeKeys.contains(key)) && pd.active) {
                pd.active = false
                pd.save(flush: false, failOnError: true)
                anySaved = true
            }
        }
        if (anySaved) {
            PriceDetail.withSession { s -> s.flush() }
        }
        priceDetailsDirty = false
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

    String resolveInsourceShopName(String preferredShopName = null) {
        String pref = preferredShopName?.toString()?.trim()
        if (pref) return pref
        String mayyamName = EsevaiMayyam.findByMayyamTypeAndActive('INSOURCE', true)?.partyName?.trim()
        if (mayyamName) return mayyamName
        String ownerShop = User.findByApprovalStatus('APPROVED', [sort: 'id', order: 'asc'])?.shopName?.trim()
        if (ownerShop) return ownerShop
        return 'E-Sevai Store'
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

        List<TaxJobMapping> allJobTaxes = allJobNames ? (TaxJobMapping.createCriteria().list {
            'in'('jobName', allJobNames)
            or {
                eq('active', true)
                isNull('active')
            }
            fetchMode('taxName', FetchMode.JOIN)
            fetchMode('businessType', FetchMode.JOIN)
        } as List<TaxJobMapping>) : []
        Map<Long, List<TaxJobMapping>> taxMappingsByJobId = allJobTaxes
            .findAll { it.jobName?.id != null && it.taxName != null }
            .groupBy { it.jobName.id }

        String insourceStoreName = resolveInsourceShopName()
        Set<Long> configuredBjmJobIds = allMappings
            .findAll { it.routingConfigured == true || it.serviceRate != null }
            .collect { it.jobName.id } as Set<Long>

        configs.each { BusinessTypeConfig cfg ->
            List<BusinessJobMapping> btMappings = allMappings.findAll { it.businessType?.id == cfg.id }
            List<Map> jobNameEntries = btMappings.collect { BusinessJobMapping bjm ->
                JobNameConfig jn = bjm.jobName
                List<JobFieldConfig> jFields = fieldsByJobId[jn.id] ?: []
                Map routingState = resolveMappingRoutingState(bjm, jn, configuredBjmJobIds.contains(jn.id))
                String rMode = routingState.routingType as String
                EsevaiMayyam effectiveMayyam = routingState.mayyam as EsevaiMayyam
                String resolvedParty = (rMode == 'OUTSOURCE')
                    ? (effectiveMayyam?.partyName ?: routingState.partnerName ?: '')
                    : (effectiveMayyam?.partyName ?: insourceStoreName)
                BigDecimal rawParty = routingState.partyRate as BigDecimal
                BigDecimal rawLegacySvc = routingState.serviceCharge as BigDecimal
                BigDecimal partyCharge = (rMode == 'OUTSOURCE')
                    ? (((rawParty != null && rawParty > 0.00G) ? rawParty : ((rawLegacySvc != null && rawLegacySvc > 0.00G) ? rawLegacySvc : 0.00G)).setScale(2, RoundingMode.HALF_UP))
                    : 0.00G
                BigDecimal serviceCharge = ((routingState.serviceRate ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)

                List<TaxJobMapping> allForJob = taxMappingsByJobId[jn.id] ?: []
                List<TaxJobMapping> scopedForBiz = allForJob.findAll { it.businessType == null || it.businessType.id == cfg.id }
                Map<Long, TaxJobMapping> uniqueByTaxMaster = new LinkedHashMap<>()
                scopedForBiz.each { TaxJobMapping tjm ->
                    Long tmId = tjm.taxName?.id ?: tjm.id
                    TaxJobMapping prev = uniqueByTaxMaster[tmId]
                    if (!prev || (tjm.businessType != null && prev.businessType == null)) {
                        uniqueByTaxMaster[tmId] = tjm
                    }
                }
                List<TaxJobMapping> uniqueTaxes = uniqueByTaxMaster.values() as List<TaxJobMapping>

                BigDecimal sgstPct
                BigDecimal cgstPct
                BigDecimal igstPct
                List<Map> normalTaxes = []
                if (!uniqueTaxes.isEmpty()) {
                    sgstPct = [100.00G, (uniqueTaxes.sum { it.sgstPercent ?: 0.00G } ?: 0.00G)].min().setScale(2, RoundingMode.HALF_UP)
                    cgstPct = [100.00G, (uniqueTaxes.sum { it.cgstPercent ?: 0.00G } ?: 0.00G)].min().setScale(2, RoundingMode.HALF_UP)
                    igstPct = [100.00G, (uniqueTaxes.sum { it.igstPercent ?: 0.00G } ?: 0.00G)].min().setScale(2, RoundingMode.HALF_UP)
                    normalTaxes = uniqueTaxes
                        .findAll { (it.taxName?.taxCategory ?: '').toUpperCase() == 'NORMAL_TAX' }
                        .collect { TaxJobMapping nt ->
                            [name: (nt.taxName?.label ?: 'Cess'), taxPercent: (nt.taxPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP)]
                        }
                } else if (allForJob.isEmpty()) {
                    sgstPct = ((routingState.sgstPercent ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
                    cgstPct = ((routingState.cgstPercent ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
                    igstPct = ((routingState.igstPercent ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
                } else {
                    sgstPct = 0.00G
                    cgstPct = 0.00G
                    igstPct = 0.00G
                }

                [
                    id: jn.id,
                    code: jn.code,
                    name: jn.label,
                    description: jn.description ?: '',
                    price: serviceCharge,
                    routingType: rMode,
                    partyId: effectiveMayyam?.id,
                    partyName: resolvedParty,
                    partyCharge: partyCharge,
                    serviceCharge: serviceCharge,
                    gstApplied: (routingState.gstApplied == true || !scopedForBiz.isEmpty()),
                    sgstPercent: sgstPct,
                    cgstPercent: cgstPct,
                    igstPercent: igstPct,
                    normalTaxes: normalTaxes,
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
        markPriceDetailsDirty()

        return [success: true, message: "Business type '${label}' updated successfully.", config: target]
    }

    Map removeBusinessType(Long id) {
        BusinessTypeConfig config = id ? BusinessTypeConfig.get(id) : null
        if (!config || !config.active) {
            return [success: false, message: 'Business type not found.']
        }

        String removedLabel = config.label
        BusinessJobMapping.where { businessType == config }.updateAll(active: false)
        TaxJobMapping.where { businessType == config }.updateAll(active: false)
        PriceDetail.where { businessType == config }.updateAll(active: false)
        config.active = false
        config.save(flush: true, failOnError: true)
        markPriceDetailsDirty()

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

        BusinessJobMapping.where { businessType == config }.updateAll(active: false)
        TaxJobMapping.where { businessType == config }.updateAll(active: false)
        PriceDetail.where { businessType == config }.updateAll(active: false)

        config.active = false
        config.save(flush: true, failOnError: true)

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
        markPriceDetailsDirty()
        return [success: true, message: "'${jn.label}' mapped to ${biz.label}."]
    }

    Map unmapJobName(Long jobId, Long bizId = null, Long mappingId = null) {
        if (mappingId) {
            BusinessJobMapping mapping = BusinessJobMapping.get(mappingId)
            if (mapping) {
                String label = mapping.jobName?.label ?: 'Job'
                Long mappedBizId = mapping.businessType?.id
                mapping.active = false
                mapping.save(flush: true, failOnError: true)
                if (mapping.businessType && mapping.jobName) {
                    PriceDetail.where { businessType == mapping.businessType && jobName == mapping.jobName }.updateAll(active: false)
                }
                markPriceDetailsDirty()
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
                BusinessJobMapping.where { businessType == bt && jobName == jn }.updateAll(active: false)
                PriceDetail.where { businessType == bt && jobName == jn }.updateAll(active: false)
            }
        } else {
            BusinessJobMapping firstMap = BusinessJobMapping.findByJobNameAndActive(jn, true) ?: BusinessJobMapping.findByJobName(jn)
            resolvedBizId = firstMap?.businessType?.id
            BusinessJobMapping.where { jobName == jn }.updateAll(active: false)
            PriceDetail.where { jobName == jn }.updateAll(active: false)
        }
        markPriceDetailsDirty()
        return [success: true, message: "'${label}' unmapped.", businessTypeId: resolvedBizId]
    }

    static Map resolveMappingRoutingState(BusinessJobMapping bjm, JobNameConfig jn, boolean anyBjmConfiguredForJob) {
        if (bjm != null && (bjm.routingConfigured == true || bjm.serviceRate != null)) {
            return [
                serviceRate: (bjm.serviceRate != null ? bjm.serviceRate : 0.00G),
                routingType: (bjm.routingType ?: 'INSOURCE').toUpperCase(),
                mayyam: bjm.mayyam,
                partnerName: bjm.mayyam?.partyName,
                partyRate: (bjm.partyRate ?: 0.00G),
                serviceCharge: 0.00G,
                gstApplied: (bjm.gstApplied == true),
                routingConfigured: (bjm.routingConfigured == true),
                sgstPercent: 0.00G,
                cgstPercent: 0.00G,
                igstPercent: 0.00G
            ]
        }
        if (!anyBjmConfiguredForJob && jn != null) {
            return [
                serviceRate: (jn.defaultFee ?: 0.00G),
                routingType: (jn.routingType ?: 'INSOURCE').toUpperCase(),
                mayyam: jn.mayyam,
                partnerName: jn.partnerName,
                partyRate: (jn.partyRate ?: 0.00G),
                serviceCharge: (jn.serviceCharge ?: 0.00G),
                gstApplied: (jn.gstApplied == true),
                routingConfigured: (jn.routingConfigured == true),
                sgstPercent: (jn.sgstPercent ?: 0.00G),
                cgstPercent: (jn.cgstPercent ?: 0.00G),
                igstPercent: (jn.igstPercent ?: 0.00G)
            ]
        }
        return [
            serviceRate: 0.00G,
            routingType: 'INSOURCE',
            mayyam: null,
            partnerName: null,
            partyRate: 0.00G,
            serviceCharge: 0.00G,
            gstApplied: false,
            routingConfigured: false,
            sgstPercent: 0.00G,
            cgstPercent: 0.00G,
            igstPercent: 0.00G
        ]
    }

    Map updateJobRouting(Long jobId, Map params) {
        JobNameConfig jn = jobId ? JobNameConfig.get(jobId) : null
        if (!jn || !jn.active) {
            return [success: false, message: 'Please select a valid Job Name.']
        }
        String rType = (params.routingType ?: 'INSOURCE').toString().trim().toUpperCase()
        if (!['INSOURCE', 'OUTSOURCE'].contains(rType)) rType = 'INSOURCE'

        Long bizId = null
        try {
            if (params.businessTypeId?.toString()?.trim()) {
                bizId = Long.parseLong(params.businessTypeId.toString().trim())
            }
        } catch (NumberFormatException ignored) {}
        BusinessTypeConfig bt = bizId ? BusinessTypeConfig.get(bizId) : null
        BusinessJobMapping bjm = (bt != null) ? BusinessJobMapping.findByBusinessTypeAndJobNameAndActive(bt, jn, true) : null

        BigDecimal fallbackFee = (bjm?.serviceRate != null ? bjm.serviceRate : (jn.defaultFee ?: 0.00G))
        def rawFee = params.containsKey('serviceRate') ? params.serviceRate : params.defaultFee
        BigDecimal fee = parseBigDecimalOrDefault(rawFee, fallbackFee)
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

        if (bjm != null) {
            // Preserve legacy values on sibling BusinessJobMappings if this is the first time
            // per-business routing is saved on a shared JobNameConfig.
            List<BusinessJobMapping> allActiveMappings = BusinessJobMapping.findAllByJobNameAndActive(jn, true)
            boolean hadNoBjmConfigured = !allActiveMappings.any { it.routingConfigured == true || it.serviceRate != null }
            if (hadNoBjmConfigured && allActiveMappings.size() > 1 && jn.routingConfigured == true) {
                allActiveMappings.each { BusinessJobMapping sibling ->
                    if (sibling.id != bjm.id) {
                        sibling.routingType = jn.routingType ?: 'INSOURCE'
                        sibling.serviceRate = jn.defaultFee ?: 0.00G
                        sibling.partyRate = jn.partyRate ?: 0.00G
                        sibling.mayyam = jn.mayyam
                        sibling.gstApplied = (jn.gstApplied == true)
                        sibling.routingConfigured = (jn.routingConfigured == true)
                        sibling.save(flush: true, failOnError: true)
                    }
                }
            }
            bjm.routingType = rType
            bjm.serviceRate = fee
            bjm.partyRate = partyRate
            bjm.mayyam = resolvedMayyam
            bjm.gstApplied = gstApplied
            bjm.routingConfigured = true
            bjm.save(flush: true, failOnError: true)

            if (allActiveMappings.size() <= 1) {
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
            }
        } else {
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
        }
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
        List<BusinessJobMapping> mappings = BusinessJobMapping.findAllByJobNameAndActive(jn, true)
        Long bizId = mappings ? mappings[0].businessType?.id : null

        BusinessJobMapping.where { jobName == jn }.updateAll(active: false)
        TaxJobMapping.where { jobName == jn }.updateAll(active: false)
        PriceDetail.where { jobName == jn }.updateAll(active: false)
        JobFieldConfig.where { jobName == jn }.updateAll(active: false)
        jn.active = false
        jn.save(flush: true, failOnError: true)
        markPriceDetailsDirty()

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
        jf.active = false
        jf.save(flush: true, failOnError: true)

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
