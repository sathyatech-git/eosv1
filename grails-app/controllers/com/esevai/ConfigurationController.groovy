package com.esevai

import grails.converters.JSON
import grails.gorm.transactions.Transactional
import org.hibernate.FetchMode
import java.math.RoundingMode

class ConfigurationController {

    AuthService authService
    BusinessTypeService businessTypeService

    def index(Long bizId, Long jobId, String tab, String section) {
        def account = resolveCurrentAccount()
        if (!account) return

        response.setHeader('Cache-Control', 'no-store, no-cache, must-revalidate, max-age=0')
        response.setHeader('Pragma', 'no-cache')
        businessTypeService.ensureSeeded()
        boolean isAdmin = account.isAdmin()
        boolean isMasterAjax = (request.getHeader('X-Requested-With') == 'XMLHttpRequest')

        List<BusinessTypeConfig> businessTypes = businessTypeService.listActiveConfigs()
        List<MasterNameType> businessMasterTypes = MasterNameType.findAllByScopeAndActive('BUSINESS', true, [sort: 'displayOrder', order: 'asc']) ?: []
        List<MasterNameType> taxMasterTypes = MasterNameType.findAllByScopeAndActive('TAX', true, [sort: 'displayOrder', order: 'asc']) ?: []
        BusinessTypeConfig selectedBiz = bizId ? businessTypes.find { it.id == bizId } : null

        List<BusinessJobMapping> allMappings = BusinessJobMapping.createCriteria().list {
            eq('active', true)
            fetchMode('businessType', FetchMode.JOIN)
            fetchMode('jobName', FetchMode.JOIN)
        } as List<BusinessJobMapping>

        List<BusinessJobMapping> activeMappings = allMappings
            .findAll { it.businessType?.active == true && it.jobName?.active == true }
            .sort { BusinessJobMapping a, BusinessJobMapping b ->
                ((a.businessType?.displayOrder ?: 9999) <=> (b.businessType?.displayOrder ?: 9999)) ?:
                ((a.displayOrder ?: 0) <=> (b.displayOrder ?: 0)) ?:
                (a.id <=> b.id)
            }

        Map<Long, Integer> jobNameCounts = [:]
        List<JobNameConfig> jobNames = []
        Set<Long> mappedJobIds = new LinkedHashSet<>()
        Map<Long, List<BusinessTypeConfig>> bizByJobId = [:].withDefault { [] }
        Map<Long, BusinessJobMapping> selectedBizMappingByJobId = [:]
        Set<Long> configuredBjmJobIds = new LinkedHashSet<>()

        activeMappings.each { BusinessJobMapping bjm ->
            Long btId = bjm.businessType.id
            Long jId = bjm.jobName.id
            jobNameCounts[btId] = (jobNameCounts[btId] ?: 0) + 1
            mappedJobIds.add(jId)
            bizByJobId[jId] << bjm.businessType
            if (bjm.routingConfigured == true || bjm.serviceRate != null) {
                configuredBjmJobIds.add(jId)
            }
            if (selectedBiz && btId == selectedBiz.id) {
                jobNames << bjm.jobName
                selectedBizMappingByJobId[jId] = bjm
            }
        }

        JobNameConfig selectedJob = jobId ? jobNames.find { it.id == jobId } : null
        String activeSection = ['job', 'party', 'price', 'gst'].contains(section) ? section : (['party', 'price', 'gst'].contains(tab) ? tab : 'job')
        String activeTab = (activeSection == 'gst')
            ? 'gst'
            : (['master', 'mapping', 'routing', 'party', 'price'].contains(tab) ? tab : 'master')
        String roleTitle = isAdmin ? 'Administrator' : (account.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : 'Customer')
        User shopUser = (account instanceof User && account.shopName) ? (account as User) : null
        String storeName = shopUser?.shopName
            ?: EsevaiMayyam.findByMayyamTypeAndActive('INSOURCE', true)?.partyName
            ?: User.findByApprovalStatus('APPROVED', [sort: 'id', order: 'asc'])?.shopName
            ?: 'E-Sevai Store'

        if (isMasterAjax) {
            List<TaxJobMapping> selectedJobTaxMappings = jobNames ? (TaxJobMapping.createCriteria().list {
                'in'('jobName', jobNames)
                or {
                    eq('active', true)
                    isNull('active')
                }
                fetchMode('taxName', FetchMode.JOIN)
            } as List<TaxJobMapping>) : []
            Map<Long, List<TaxJobMapping>> selectedTaxMap = selectedJobTaxMappings
                .findAll { it.jobName?.id != null }
                .groupBy { it.jobName.id }
            Map<Long, BigDecimal> routingTotalByJobId = jobNames.collectEntries { JobNameConfig jn ->
                [(jn.id): computeJobGrandTotal(jn, selectedTaxMap[jn.id] ?: [], selectedBiz?.id, selectedBizMappingByJobId[jn.id], configuredBjmJobIds.contains(jn.id))]
            }
            render(view: 'index', model: [
                user: account,
                shop: shopUser,
                storeName: storeName,
                isAdmin: isAdmin,
                roleTitle: roleTitle,
                activeSection: activeSection,
                activeTab: activeTab,
                businessTypes: businessTypes,
                businessMasterTypes: businessMasterTypes,
                taxMasterTypes: taxMasterTypes,
                selectedBiz: selectedBiz,
                jobNames: jobNames,
                selectedJob: selectedJob,
                selectedBizMappingByJobId: selectedBizMappingByJobId,
                configuredBjmJobIds: configuredBjmJobIds,
                routingTotalByJobId: routingTotalByJobId,
                unmappedJobs: [],
                mappedJobs: [],
                routingJobs: [],
                bizLabelsByJobId: [:],
                bizIconsByJobId: [:],
                routingPayloads: [],
                partyDetails: [],
                taxTypeMasters: [],
                taxNameMasters: [],
                taxTypeMappings: [],
                primaryTypeIdByNameId: [:],
                taxJobMappings: [],
                priceDetails: [],
                jobNameCounts: jobNameCounts
            ])
            return
        }

        List<JobNameConfig> routingJobs = JobNameConfig.createCriteria().list {
            eq('active', true)
            fetchMode('mayyam', FetchMode.JOIN)
        } as List<JobNameConfig>
        routingJobs.sort { JobNameConfig a, JobNameConfig b ->
            ((bizByJobId[a.id]?.getAt(0)?.displayOrder ?: 9999) <=> (bizByJobId[b.id]?.getAt(0)?.displayOrder ?: 9999)) ?:
            ((a.displayOrder ?: 0) <=> (b.displayOrder ?: 0)) ?:
            (a.id <=> b.id)
        }

        List<JobNameConfig> unmappedJobs = routingJobs.findAll { !mappedJobIds.contains(it.id) }
        Map<Long, String> bizLabelsByJobId = [:]
        Map<Long, String> bizIconsByJobId = [:]
        routingJobs.each { JobNameConfig rj ->
            List<BusinessTypeConfig> bts = bizByJobId[rj.id]
            bizLabelsByJobId[rj.id] = bts ? bts.collect { it.label }.unique().join(', ') : 'Unmapped'
            bizIconsByJobId[rj.id] = bts?.getAt(0)?.icon ?: 'bi-card-list'
        }

        businessTypeService.syncAllPriceDetailsIfNeeded()
        List<PriceDetail> priceDetailRows = PriceDetail.createCriteria().list {
            eq('active', true)
            fetchMode('businessType', FetchMode.JOIN)
            fetchMode('jobName', FetchMode.JOIN)
            fetchMode('mayyam', FetchMode.JOIN)
        } as List<PriceDetail>
        priceDetailRows.sort { PriceDetail a, PriceDetail b ->
            ((a.businessType?.displayOrder ?: 9999) <=> (b.businessType?.displayOrder ?: 9999)) ?:
            ((a.jobName?.displayOrder ?: 9999) <=> (b.jobName?.displayOrder ?: 9999)) ?:
            (a.id <=> b.id)
        }
        List<TaxTypeConfig> taxTypeMasters = TaxTypeConfig.findAllByActive(true, [sort: 'displayOrder', order: 'asc'])
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
        List<TaxNameConfig> taxNameMasters = TaxNameConfig.findAllByActive(true, [sort: 'displayOrder', order: 'asc'])
            .sort { a, b -> (a.displayOrder <=> b.displayOrder) ?: (a.id <=> b.id) }
        List<TaxTypeMapping> rawTaxTypeMappings = TaxTypeMapping.createCriteria().list {
            eq('active', true)
            fetchMode('taxType', FetchMode.JOIN)
            fetchMode('taxName', FetchMode.JOIN)
            order('displayOrder', 'asc')
            order('id', 'asc')
        } as List<TaxTypeMapping>
        List<Map> taxTypeMappings = rawTaxTypeMappings.findResults { TaxTypeMapping ttm ->
            if (!ttm.taxType || !ttm.taxName) return null
            [
                id: ttm.id,
                taxTypeId: ttm.taxType.id,
                taxNameId: ttm.taxName.id,
                taxTypeName: ttm.taxType.label,
                taxNameLabel: ttm.taxName.label,
                taxNameDesc: ttm.taxName.description ?: 'Tax Name',
                taxCategory: ttm.taxName.taxCategory ?: 'GST'
            ]
        }
        Map<Long, Long> primaryTypeIdByNameId = [:]
        taxTypeMappings.each { Map m ->
            if (m.taxNameId && !primaryTypeIdByNameId.containsKey(m.taxNameId)) {
                primaryTypeIdByNameId[m.taxNameId as Long] = m.taxTypeId as Long
            }
        }
        List<TaxJobMapping> taxJobMappings = TaxJobMapping.createCriteria().list {
            or {
                eq('active', true)
                isNull('active')
            }
            fetchMode('taxName', FetchMode.JOIN)
            fetchMode('businessType', FetchMode.JOIN)
            fetchMode('jobName', FetchMode.JOIN)
            fetchMode('jobName.mayyam', FetchMode.JOIN)
        } as List<TaxJobMapping>
        taxJobMappings = taxJobMappings.findAll {
            it.taxName?.active != false &&
            (it.businessType == null || it.businessType.active != false) &&
            it.jobName?.active != false
        }
        Map<Long, List<TaxJobMapping>> taxMappingsByJobId = taxJobMappings
            .findAll { it.jobName?.id != null }
            .groupBy { it.jobName.id }

        List<Map> routingPayloads = activeMappings.collect { BusinessJobMapping bjm ->
            JobNameConfig rj = bjm.jobName
            buildJobRoutingPayload(rj, bjm.businessType, bjm.businessType?.label ?: 'Unmapped', taxMappingsByJobId[rj.id] ?: [], bjm.businessType?.id, bjm, configuredBjmJobIds.contains(rj.id))
        } + unmappedJobs.collect { JobNameConfig uj ->
            buildJobRoutingPayload(uj, null, 'Unmapped', taxMappingsByJobId[uj.id] ?: [], null, null, false)
        }
        Map<Long, BigDecimal> routingTotalByJobId = jobNames.collectEntries { JobNameConfig jn ->
            [(jn.id): computeJobGrandTotal(jn, taxMappingsByJobId[jn.id] ?: [], selectedBiz?.id, selectedBizMappingByJobId[jn.id], configuredBjmJobIds.contains(jn.id))]
        }

        render(view: 'index', model: [
            user: account,
            shop: shopUser,
            storeName: storeName,
            isAdmin: isAdmin,
            roleTitle: roleTitle,
            activeSection: activeSection,
            activeTab: activeTab,
            businessTypes: businessTypes,
            businessMasterTypes: businessMasterTypes,
            taxMasterTypes: taxMasterTypes,
            selectedBiz: selectedBiz,
            jobNames: jobNames,
            selectedJob: selectedJob,
            selectedBizMappingByJobId: selectedBizMappingByJobId,
            configuredBjmJobIds: configuredBjmJobIds,
            routingTotalByJobId: routingTotalByJobId,
            unmappedJobs: unmappedJobs,
            mappedJobs: activeMappings,
            routingJobs: routingJobs,
            bizLabelsByJobId: bizLabelsByJobId,
            bizIconsByJobId: bizIconsByJobId,
            routingPayloads: routingPayloads,
            partyDetails: EsevaiMayyam.findAllByActive(true, [sort: 'partyName', order: 'asc']),
            taxTypeMasters: taxTypeMasters,
            taxNameMasters: taxNameMasters,
            taxTypeMappings: taxTypeMappings,
            primaryTypeIdByNameId: primaryTypeIdByNameId,
            taxJobMappings: taxJobMappings,
            priceDetails: priceDetailRows,
            jobNameCounts: jobNameCounts
        ])
    }

    @Transactional
    def saveMaster() {
        def account = resolveCurrentAccount()
        if (!account) return

        String masterType = params.masterType?.toString()?.trim()?.toUpperCase()
        String masterName = params.masterName?.toString()?.trim()
        MasterNameType mnt = masterType ? MasterNameType.findByTypeKeyAndActive(masterType, true) : null
        if (!mnt || !masterName) {
            flash.error = !mnt ? 'Please select a valid Master Name Type.' : 'Please enter a Description.'
            redirect(action: 'index', params: [section: 'job', tab: 'master'])
            return
        }

        Map payload = new LinkedHashMap(params)
        payload.remove('masterName')
        Map result
        if (mnt.handler == 'BUSINESS_TYPE') {
            payload.label = masterName
            payload.servicesCsv = ''
            result = businessTypeService.saveBusinessMaster(payload)
        } else if (mnt.handler == 'JOB_NAME') {
            payload.label = ''
            payload.servicesCsv = masterName
            result = businessTypeService.saveBusinessMaster(payload)
        } else {
            flash.error = "'${mnt.label}' cannot be saved from Business Master."
            redirect(action: 'index', params: [section: 'job', tab: 'master'])
            return
        }

        if (result.success) {
            BusinessTypeConfig cfg = result.config as BusinessTypeConfig
            flash.message = result.message
            Map redir = [section: 'job', tab: 'master']
            if (cfg?.id) redir.bizId = cfg.id
            redirect(action: 'index', params: redir)
        } else {
            flash.error = result.message
            redirect(action: 'index', params: [tab: 'master'])
        }
    }

    @Transactional
    def mapJob() {
        def account = resolveCurrentAccount()
        if (!account) return

        Map result = businessTypeService.mapJobNameToBusinessType(
            params.long('jobId'),
            params.long('businessTypeId'),
            params.long('mappingId')
        )
        if (result.success) {
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        redirect(action: 'index', params: [tab: 'mapping', mapFilter: params.mapFilter ?: 'new'])
    }

    @Transactional
    def unmapJob(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        Map result = businessTypeService.unmapJobName(id, params.long('bizId'), params.long('mappingId'))
        if (result.success) {
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        if (params.tab == 'master') {
            Map redir = [section: 'job', tab: 'master']
            Long targetBizId = params.long('bizId') ?: (result.businessTypeId as Long)
            if (targetBizId) redir.bizId = targetBizId
            redirect(action: 'index', params: redir)
            return
        }
        redirect(action: 'index', params: [tab: 'mapping', mapFilter: 'existing'])
    }

    @Transactional
    def saveMappingModal() {
        def account = resolveCurrentAccount()
        if (!account) return

        String mode = (params.mode ?: 'new').toString().trim().toLowerCase()
        Long bizId = params.long('businessTypeId')
        List<Long> jobIdList = (params.jobIds?.toString() ?: '')
            .split(',')
            .collect { it.trim() }
            .findAll { it }
            .collect {
                try { Long.parseLong(it) } catch (NumberFormatException ignored) { null }
            }
            .findAll { it != null }

        if (!jobIdList) {
            flash.error = (mode == 'exist') ? 'Select at least one job to unmap.' : 'Select at least one New job to map.'
            redirect(action: 'index', params: [section: 'job', tab: 'master', bizId: bizId])
            return
        }

        int successCount = 0
        String lastErr = null
        if (mode == 'exist') {
            jobIdList.each { Long jId ->
                Map res = businessTypeService.unmapJobName(jId, bizId)
                if (res.success) successCount++
                else lastErr = res.message
            }
            if (successCount > 0) {
                flash.message = "Moved ${successCount} job(s) back to New."
            } else {
                flash.error = lastErr ?: 'Could not unmap selected jobs.'
            }
        } else {
            if (!bizId) {
                flash.error = 'Please select a Business Type.'
                redirect(action: 'index', params: [section: 'job', tab: 'master'])
                return
            }
            jobIdList.each { Long jId ->
                Map res = businessTypeService.mapJobNameToBusinessType(jId, bizId)
                if (res.success) successCount++
                else lastErr = res.message
            }
            if (successCount > 0) {
                BusinessTypeConfig bt = BusinessTypeConfig.get(bizId)
                flash.message = "Mapped ${successCount} job(s) to ${bt?.label ?: 'Business Type'}."
            } else {
                flash.error = lastErr ?: 'Could not map selected jobs.'
            }
        }
        redirect(action: 'index', params: [section: 'job', tab: 'master', bizId: bizId])
    }

    def fetchJobRoutingDetails(Long jobId, Long businessTypeId) {
        if (!resolveCurrentAccount(false)) {
            render([success: false, message: 'Unauthorized'] as JSON)
            return
        }
        JobNameConfig rj = jobId ? JobNameConfig.get(jobId) : null
        if (!rj || !rj.active) {
            render([success: false, message: 'Job not found'] as JSON)
            return
        }
        BusinessTypeConfig targetBiz = businessTypeId ? BusinessTypeConfig.get(businessTypeId) : null
        BusinessJobMapping targetBjm = (targetBiz != null)
            ? BusinessJobMapping.findByBusinessTypeAndJobNameAndActive(targetBiz, rj, true)
            : BusinessJobMapping.findByJobNameAndActive(rj, true)
        BusinessTypeConfig resolvedBiz = targetBiz ?: targetBjm?.businessType
        List<BusinessJobMapping> allActiveForJob = BusinessJobMapping.findAllByJobNameAndActive(rj, true)
        boolean anyBjmConfigured = allActiveForJob.any { it.routingConfigured == true || it.serviceRate != null }
        List<TaxJobMapping> jobTaxes = TaxJobMapping.createCriteria().list {
            eq('jobName', rj)
            or {
                eq('active', true)
                isNull('active')
            }
            fetchMode('taxName', FetchMode.JOIN)
            fetchMode('businessType', FetchMode.JOIN)
        } as List<TaxJobMapping>
        Map payload = buildJobRoutingPayload(rj, resolvedBiz, resolvedBiz?.label ?: 'Unmapped', jobTaxes, resolvedBiz?.id, targetBjm, anyBjmConfigured)
        render(([success: true, data: payload] as JSON))
    }

    private Map buildJobRoutingPayload(JobNameConfig rj, BusinessTypeConfig firstBiz, String bizLabelText, List<TaxJobMapping> jobTaxes = [], Long targetBizId = null, BusinessJobMapping targetBjm = null, boolean anyBjmConfigured = false) {
        Map routingState = BusinessTypeService.resolveMappingRoutingState(targetBjm, rj, anyBjmConfigured)
        BigDecimal svcRate = ((routingState.serviceRate ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
        BigDecimal rawPr = routingState.partyRate as BigDecimal
        BigDecimal rawSc = routingState.serviceCharge as BigDecimal
        BigDecimal partyRate = (rawPr != null && rawPr > 0.00G)
            ? rawPr
            : ((rawSc != null && rawSc > 0.00G) ? rawSc : 0.00G)

        List<TaxJobMapping> validTaxes = (jobTaxes ?: []).findAll { it.taxName != null }
        List<TaxJobMapping> scopedTaxes = (targetBizId != null)
            ? scopeTaxMappingsForBiz(validTaxes, targetBizId)
            : validTaxes

        BigDecimal sgst
        BigDecimal igst
        BigDecimal cgst
        if (targetBizId != null) {
            if (!scopedTaxes.isEmpty()) {
                Map<String, BigDecimal> pctMap = aggregateGstPercents(scopedTaxes)
                sgst = pctMap.sgst
                cgst = pctMap.cgst
                igst = pctMap.igst
            } else if (validTaxes.isEmpty()) {
                sgst = ((routingState.sgstPercent ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
                igst = ((routingState.igstPercent ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
                cgst = ((routingState.cgstPercent ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
            } else {
                sgst = 0.00G
                igst = 0.00G
                cgst = 0.00G
            }
        } else {
            sgst = ((routingState.sgstPercent ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
            igst = ((routingState.igstPercent ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
            cgst = ((routingState.cgstPercent ?: 0.00G) as BigDecimal).setScale(2, RoundingMode.HALF_UP)
        }
        boolean gstApplied = (routingState.gstApplied == true)

        EsevaiMayyam resolvedMayyam = routingState.mayyam as EsevaiMayyam
        String partyDisplay = resolvedMayyam?.partyName ?: (routingState.partnerName as String) ?: ''
        List<String> mappedParties = partyDisplay ? [partyDisplay] : []

        List<Map> taxMappingsList = scopedTaxes.collect { TaxJobMapping tjm ->
            [
                bizId: (tjm.businessType?.id ?: '')?.toString(),
                taxCategory: (tjm.taxName.taxCategory ?: 'GST').toUpperCase(),
                taxName: (tjm.taxName.label ?: ''),
                sgstPercent: (tjm.sgstPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP),
                cgstPercent: (tjm.cgstPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP),
                igstPercent: (tjm.igstPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP),
                taxPercent: (tjm.taxPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
            ]
        }

        return [
            id: rj.id?.toString(),
            label: rj.label ?: '',
            bizId: firstBiz?.id ? firstBiz.id.toString() : '',
            bizLabel: bizLabelText ?: 'Unmapped',
            routingType: (routingState.routingType ?: 'INSOURCE') as String,
            partnerName: partyDisplay,
            serviceRate: svcRate,
            partyRate: partyRate.setScale(2, RoundingMode.HALF_UP),
            gstApplied: gstApplied,
            sgstPercent: sgst,
            igstPercent: igst,
            cgstPercent: cgst,
            mappedParties: mappedParties,
            taxMappings: taxMappingsList
        ]
    }

    @Transactional
    def saveRouting() {
        def account = resolveCurrentAccount()
        if (!account) return

        Map result = businessTypeService.updateJobRouting(params.long('jobId'), params)
        businessTypeService.markPriceDetailsDirty()
        JobNameConfig jobCfg = result.jobName as JobNameConfig
        if (result.success) {
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        Map redir = [section: params.section ?: 'job', tab: 'master']
        Long bizIdParam = params.long('businessTypeId') ?: (jobCfg ? BusinessJobMapping.findByJobNameAndActive(jobCfg, true)?.businessType?.id : null)
        if (bizIdParam) redir.bizId = bizIdParam
        if (jobCfg?.id) redir.jobId = jobCfg.id
        redirect(action: 'index', params: redir)
    }

    @Transactional
    def save() {
        def account = resolveCurrentAccount()
        if (!account) return

        Long editId = params.long('id')
        String masterType = params.masterType?.toString()?.trim()?.toUpperCase()
        MasterNameType mnt = masterType ? MasterNameType.findByTypeKeyAndActive(masterType, true) : null
        if (!mnt) {
            flash.error = 'Please select a valid Master Name Type.'
            redirect(action: 'index', params: [section: 'job', tab: 'master'])
            return
        }
        if (editId && mnt.handler == 'JOB_NAME') {
            Map convResult = businessTypeService.convertBusinessTypeToJobName(editId, params)
            if (convResult.success) {
                flash.message = convResult.message
            } else {
                flash.error = convResult.message
            }
            redirect(action: 'index', params: [section: 'job', tab: 'master'])
            return
        }

        Map result = editId ? businessTypeService.updateBusinessType(editId, params) : businessTypeService.addBusinessType(params)
        if (result.success) {
            BusinessTypeConfig cfg = result.config as BusinessTypeConfig
            flash.message = result.message
            redirect(action: 'index', params: [bizId: cfg?.id])
        } else {
            flash.error = result.message
            redirect(action: 'index', params: editId ? [bizId: editId] : [:])
        }
    }

    @Transactional
    def delete(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        Map result = businessTypeService.removeBusinessType(id)
        if (result.success) {
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        redirect(action: 'index')
    }

    @Transactional
    def saveJobName() {
        def account = resolveCurrentAccount()
        if (!account) return

        Long editId = params.long('id')
        Map result = editId ? businessTypeService.updateJobName(editId, params) : businessTypeService.addJobName(params)
        if (result.success) {
            JobNameConfig jn = result.jobName as JobNameConfig
            BusinessTypeConfig bt = result.businessType as BusinessTypeConfig
            flash.message = result.message
            redirect(action: 'index', params: [bizId: bt?.id, jobId: jn?.id])
        } else {
            flash.error = result.message
            Map redir = [:]
            if (params.businessTypeId) redir.bizId = params.businessTypeId
            if (editId) redir.jobId = editId
            redirect(action: 'index', params: redir)
        }
    }

    @Transactional
    def deleteJobName(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        Map result = businessTypeService.removeJobName(id)
        if (result.success) {
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        Map redir = [:]
        if (params.tab) redir.tab = params.tab
        if (params.mapFilter) redir.mapFilter = params.mapFilter
        if (!params.tab && result.businessTypeId) redir.bizId = result.businessTypeId
        redirect(action: 'index', params: redir)
    }

    @Transactional
    def saveField() {
        def account = resolveCurrentAccount()
        if (!account) return

        Long editId = params.long('id')
        Map result = editId ? businessTypeService.updateJobField(editId, params) : businessTypeService.addJobField(params)
        if (result.success) {
            flash.message = result.message
            redirect(action: 'index', params: [bizId: result.businessTypeId, jobId: result.jobNameId])
        } else {
            flash.error = result.message
            redirect(action: 'index', params: [bizId: params.businessTypeId, jobId: params.jobNameId])
        }
    }

    @Transactional
    def deleteField(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        Map result = businessTypeService.removeJobField(id)
        if (result.success) {
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        Map redir = [:]
        if (result.businessTypeId) redir.bizId = result.businessTypeId
        if (result.jobNameId) redir.jobId = result.jobNameId
        redirect(action: 'index', params: redir)
    }

    @Transactional
    def saveParty() {
        def account = resolveCurrentAccount()
        if (!account) return

        String pName = params.partyName?.toString()?.trim()
        EsevaiMayyam mayyam = params.id
            ? EsevaiMayyam.get(params.long('id'))
            : ((pName ? EsevaiMayyam.findByPartyName(pName) : null) ?: new EsevaiMayyam())
        if (!mayyam) {
            flash.error = 'E-Sevai Mayyam record not found.'
            redirect(action: 'index', params: [tab: 'party', section: 'party'])
            return
        }

        String requestedType = params.mayyamType?.toString()?.trim()?.toUpperCase()
        mayyam.mayyamType = ['INSOURCE', 'OUTSOURCE'].contains(requestedType) ? requestedType : (mayyam.mayyamType ?: 'OUTSOURCE')
        mayyam.partyName = pName
        mayyam.contactPerson = params.contactPerson?.toString()?.trim() ?: null
        mayyam.mobileNumber = params.mobileNumber?.toString()?.trim() ?: null
        mayyam.email = params.email?.toString()?.trim() ?: null
        mayyam.address = params.address?.toString()?.trim() ?: null
        mayyam.gstin = params.gstin?.toString()?.trim()?.toUpperCase() ?: null
        mayyam.latitude = params.latitude?.toString()?.trim() ?: null
        mayyam.longitude = params.longitude?.toString()?.trim() ?: null
        mayyam.notes = params.notes?.toString()?.trim() ?: null
        mayyam.active = params.active == null ? true : params.boolean('active')

        if (mayyam.save(flush: true)) {
            JobNameConfig.findAllByMayyam(mayyam).each { JobNameConfig jcfg ->
                jcfg.partnerName = mayyam.partyName
                jcfg.routingType = mayyam.mayyamType
                jcfg.save(flush: true)
            }
            flash.message = "E-Sevai Mayyam '${mayyam.partyName}' saved."
            businessTypeService.markPriceDetailsDirty()
        } else {
            flash.error = mayyam.errors.allErrors.collect { it.defaultMessage ?: it.code }.join(', ')
        }
        redirect(action: 'index', params: [tab: 'party', section: 'party'])
    }

    @Transactional
    def deleteParty(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        EsevaiMayyam mayyam = id ? EsevaiMayyam.get(id) : null
        if (mayyam) {
            String name = mayyam.partyName
            JobNameConfig.findAllByMayyam(mayyam).each { JobNameConfig jcfg ->
                jcfg.mayyam = null
                if (jcfg.partnerName == name) {
                    jcfg.partnerName = null
                    jcfg.routingType = 'INSOURCE'
                }
                jcfg.save(flush: true)
            }
            mayyam.active = false
            mayyam.save(flush: true, failOnError: true)
            businessTypeService.markPriceDetailsDirty()
            flash.message = "E-Sevai Mayyam '${name}' deleted."
        } else {
            flash.error = 'E-Sevai Mayyam record not found.'
        }
        redirect(action: 'index', params: [tab: 'party', section: 'party'])
    }

    @Transactional
    def savePartyMapping() {
        def account = resolveCurrentAccount()
        if (!account) return

        JobNameConfig jobCfg = params.long('jobId') ? JobNameConfig.get(params.long('jobId')) : null
        if (!jobCfg) {
            flash.error = 'Job not found.'
            redirect(action: 'index', params: [section: 'party', tab: 'party'])
            return
        }

        List<Long> partyIds = params.list('partyIds').findAll { it }.collect { it.toLong() }
        EsevaiMayyam pt = partyIds ? EsevaiMayyam.get(partyIds[0]) : null
        if (pt) {
            jobCfg.mayyam = pt
            jobCfg.partnerName = pt.partyName
            jobCfg.routingType = (pt.mayyamType == 'INSOURCE') ? 'INSOURCE' : 'OUTSOURCE'
            flash.message = "Mapped '${jobCfg.label}' to ${pt.partyName}."
        } else {
            jobCfg.mayyam = null
            jobCfg.partnerName = null
            jobCfg.routingType = 'INSOURCE'
            flash.message = "Unmapped '${jobCfg.label}'."
        }
        jobCfg.save(flush: true)
        redirect(action: 'index', params: [section: 'party', tab: params.returnTab ?: 'party'])
    }

    @Transactional
    def savePartyMappingBatch() {
        def account = resolveCurrentAccount()
        if (!account) return

        EsevaiMayyam pt = params.long('partyId') ? EsevaiMayyam.get(params.long('partyId')) : null
        if (!pt) {
            flash.error = 'Please select a party.'
            redirect(action: 'index', params: [section: 'party', tab: 'party'])
            return
        }

        String mode = params.mode?.toString()?.toLowerCase() ?: 'new'
        List<Long> jobIds = params.list('jobIds').findAll { it }.collect { it.toLong() }

        if (mode == 'exist') {
            JobNameConfig.findAllByMayyam(pt).each { JobNameConfig existingJob ->
                if (!jobIds.contains(existingJob.id)) {
                    existingJob.mayyam = null
                    existingJob.partnerName = null
                    existingJob.routingType = 'INSOURCE'
                    existingJob.save(flush: true)
                }
            }
        }

        jobIds.each { Long jid ->
            JobNameConfig jcfg = JobNameConfig.get(jid)
            if (jcfg) {
                jcfg.mayyam = pt
                jcfg.partnerName = pt.partyName
                jcfg.routingType = (pt.mayyamType == 'INSOURCE') ? 'INSOURCE' : 'OUTSOURCE'
                jcfg.save(flush: true)
            }
        }

        flash.message = "Saved party mapping for '${pt.partyName}'."
        redirect(action: 'index', params: [section: 'party', tab: 'party'])
    }

    @Transactional
    def savePartyRouter() {
        def account = resolveCurrentAccount()
        if (!account) return

        JobNameConfig jobCfg = params.long('jobId') ? JobNameConfig.get(params.long('jobId')) : null
        if (!jobCfg) {
            flash.error = 'Please select a job first.'
            redirect(action: 'index', params: [section: 'party', tab: 'party'])
            return
        }

        jobCfg.serviceCharge = params.serviceCharge ? new BigDecimal(params.serviceCharge.toString()) : 0.00G
        jobCfg.gstApplied = params.boolean('gstApplied') ?: false
        jobCfg.save(flush: true)

        flash.message = "Saved Party Router for '${jobCfg.label}'."
        redirect(action: 'index', params: [section: 'party', tab: 'party'])
    }

    @Transactional
    def saveTaxMaster() {
        def account = resolveCurrentAccount()
        if (!account) return

        String masterType = params.masterType?.toString()?.trim()?.toUpperCase()
        MasterNameType mnt = masterType ? MasterNameType.findByTypeKeyAndActive(masterType, true) : null
        if (!mnt || mnt.scope != 'TAX' || mnt.handler != 'TAX_MASTER') {
            flash.error = 'Please select a valid Tax Master type.'
            redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
            return
        }

        Map result = persistTaxMasterEntry(params)
        if (result.success) {
            flash.message = result.message
            redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: result.taxId])
        } else {
            flash.error = result.message
            redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
        }
    }

    private static String buildTaxCode(String label, int maxLen) {
        String raw = (label ?: '').toUpperCase().replaceAll(/[^A-Z0-9]+/, '_').replaceAll(/^_+|_+$/, '')
        return raw.length() > maxLen ? raw.substring(0, maxLen) : raw
    }

    private Map persistTaxMasterEntry(Map params) {
        String masterType = (params.masterType ?: '').toString().trim().toUpperCase()
        String rawDesc = params.description?.toString()?.trim()
        String rawHint = expandTaxHint(params.hint?.toString()?.trim())
        String explicitName = params.taxName?.toString()?.trim()
        String taxLabel = explicitName ?: rawDesc
        if (!taxLabel) {
            return [success: false, message: 'Please enter a Tax Type or Tax Name.']
        }

        String explicitCat = params.taxCategory?.toString()?.trim()?.toUpperCase()
        String taxCategory
        if (['GST', 'NORMAL_TAX'].contains(explicitCat)) {
            taxCategory = explicitCat
        } else {
            String up = taxLabel.toUpperCase()
            taxCategory = (up.contains('GST') || up.contains('SGST') || up.contains('CGST') || up.contains('IGST')) ? 'GST' : 'NORMAL_TAX'
        }

        String description = rawHint ?: (
            (explicitName && rawDesc && explicitName != rawDesc)
                ? rawDesc
                : (masterType == 'TAX_TYPE' ? 'Tax Type' : (taxCategory == 'GST' ? 'GST' : 'Normal Tax'))
        )
        Long editId = params.long('id')
        boolean isType = (masterType == 'TAX_TYPE')

        if (isType) {
            String code = buildTaxCode(taxLabel, 60)
            if (!code) return [success: false, message: 'Tax Type must contain letters or numbers.']
            TaxTypeConfig tt = editId ? TaxTypeConfig.get(editId) : null
            if (editId && !tt) return [success: false, message: 'Tax Type entry not found.']
            TaxTypeConfig dup = TaxTypeConfig.findByCode(code) ?: TaxTypeConfig.findByLabel(taxLabel)
            if (dup && dup.id != tt?.id) {
                if (!editId) tt = dup
                else return [success: false, message: "Tax Type '${taxLabel}' already exists."]
            }
            if (!tt) {
                tt = new TaxTypeConfig(code: code, displayOrder: ((TaxTypeConfig.count() ?: 0) + 1) as int)
            }
            tt.code = code
            tt.label = taxLabel
            tt.taxCategory = taxCategory
            tt.description = description
            tt.active = true
            if (tt.save(flush: true)) {
                return [success: true, taxId: tt.id, message: "Tax Master '${tt.label}' saved."]
            }
            return [success: false, message: tt.errors.allErrors.collect { it.defaultMessage ?: it.code }.join(', ')]
        }

        String code = buildTaxCode(taxLabel, 80)
        if (!code) return [success: false, message: 'Tax Name must contain letters or numbers.']
        TaxNameConfig tn = editId ? TaxNameConfig.get(editId) : null
        if (editId && !tn) return [success: false, message: 'Tax Name entry not found.']
        TaxNameConfig dup = TaxNameConfig.findByCode(code) ?: TaxNameConfig.findByLabel(taxLabel)
        if (dup && dup.id != tn?.id) {
            if (!editId) tn = dup
            else return [success: false, message: "Tax Name '${taxLabel}' already exists."]
        }
        if (!tn) {
            tn = new TaxNameConfig(code: code, displayOrder: ((TaxNameConfig.count() ?: 0) + 1) as int)
        }
        tn.code = code
        tn.label = taxLabel
        tn.taxCategory = taxCategory
        tn.description = description
        tn.active = true
        if (tn.save(flush: true)) {
            return [success: true, taxId: tn.id, message: "Tax Master '${tn.label}' saved."]
        }
        return [success: false, message: tn.errors.allErrors.collect { it.defaultMessage ?: it.code }.join(', ')]
    }

    @Transactional
    def deleteTaxMaster(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        String mType = (params.masterType ?: 'TAX_TYPE').toString().trim().toUpperCase()
        if (mType == 'TAX_NAME') {
            TaxNameConfig tn = id ? TaxNameConfig.get(id) : null
            if (tn) {
                String name = tn.label
                List<TaxJobMapping> mappings = TaxJobMapping.findAllByTaxName(tn).findAll { it.active != false }
                List<JobNameConfig> affectedJobs = mappings.collect { it.jobName }.findAll { it }.unique { it.id }
                mappings.each { TaxJobMapping tjm ->
                    tjm.active = false
                    tjm.save(flush: true)
                }
                affectedJobs.each { JobNameConfig jn -> syncJobTaxFields(jn) }
                TaxTypeMapping.where { taxName == tn }.updateAll(active: false)
                tn.active = false
                tn.save(flush: true)
                flash.message = "Tax Master '${name}' deleted."
            } else {
                flash.error = 'Tax Name entry not found.'
            }
        } else {
            TaxTypeConfig tt = id ? TaxTypeConfig.get(id) : null
            if (tt) {
                String name = tt.label
                TaxTypeMapping.where { taxType == tt }.updateAll(active: false)
                tt.active = false
                tt.save(flush: true)
                flash.message = "Tax Master '${name}' deleted."
            } else {
                flash.error = 'Tax Type entry not found.'
            }
        }
        redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
    }

    @Transactional
    def unmapTaxName(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        TaxNameConfig tn = id ? TaxNameConfig.get(id) : null
        Long reqTypeId = params.long('typeId')
        TaxTypeConfig taxType = reqTypeId ? TaxTypeConfig.get(reqTypeId) : null
        if (tn && taxType) {
            TaxTypeMapping.where { taxType == taxType && taxName == tn }.updateAll(active: false)
            flash.message = "Unmapped '${tn.label}' from '${taxType.label}'."
        } else {
            flash.error = 'Tax Name mapping not found.'
        }
        Map redir = [section: 'gst', tab: 'gst']
        if (reqTypeId) redir.taxId = reqTypeId
        redirect(action: 'index', params: redir)
    }

    @Transactional
    def deleteTaxMapping(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        TaxJobMapping tjm = id ? TaxJobMapping.get(id) : null
        TaxNameConfig tn = tjm?.taxName
        Long taxId = tn ? TaxTypeMapping.findByTaxNameAndActive(tn, true, [sort: 'id', order: 'asc'])?.taxType?.id : null
        if (tjm) {
            JobNameConfig jn = tjm.jobName
            String label = jn?.label ?: 'Job'
            String taxLabel = tn?.label ?: 'Tax'
            tjm.active = false
            tjm.save(flush: true)
            businessTypeService.markPriceDetailsDirty()
            if (jn) {
                syncJobTaxFields(jn)
            }
            flash.message = "Unmapped '${label}' from '${taxLabel}'."
        } else {
            flash.error = 'Tax Mapping entry not found.'
        }
        Map redir = [section: 'gst', tab: 'gst']
        if (taxId) redir.taxId = taxId
        redirect(action: 'index', params: redir)
    }

    @Transactional
    def saveTaxMappingModal() {
        def account = resolveCurrentAccount()
        if (!account) return

        if (params.containsKey('taxTypeId') || params.containsKey('taxNameIds')) {
            String mode = (params.mode ?: 'new').toString().trim().toLowerCase()
            Long taxTypeId = params.long('taxTypeId')
            TaxTypeConfig ttCfg = taxTypeId ? TaxTypeConfig.get(taxTypeId) : null
            if (!ttCfg) {
                flash.error = 'Please select a Tax Type.'
                redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
                return
            }

            List<Long> taxNameIdList = (params.taxNameIds?.toString() ?: '')
                .split(',')
                .collect { it.trim() }
                .findAll { it }
                .collect {
                    try { Long.parseLong(it) } catch (NumberFormatException ignored) { null }
                }
                .findAll { it != null }

            if (!taxNameIdList) {
                flash.error = (mode == 'exist') ? 'Select at least one Tax Name to unmap.' : 'Select at least one Tax Name to map.'
                redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: ttCfg.id])
                return
            }

            int count = 0
            if (mode == 'exist') {
                taxNameIdList.each { Long tnId ->
                    TaxNameConfig tnCfg = TaxNameConfig.get(tnId)
                    if (!tnCfg) return
                    int deactivated = TaxTypeMapping.where { taxType == ttCfg && taxName == tnCfg && active == true }.updateAll(active: false) as int
                    if (deactivated > 0) count++
                }
                flash.message = count > 0
                    ? "Unmapped ${count} tax name(s) from ${ttCfg.label}."
                    : 'No matching tax name mappings found to unmap.'
            } else {
                Integer maxOrder = TaxTypeMapping.findAllByTaxType(ttCfg).collect { it.displayOrder ?: 0 }.max() ?: 0
                taxNameIdList.each { Long tnId ->
                    TaxNameConfig tnCfg = TaxNameConfig.get(tnId)
                    if (tnCfg) {
                        TaxTypeMapping existingMap = TaxTypeMapping.findByTaxTypeAndTaxName(ttCfg, tnCfg)
                        if (!existingMap) {
                            maxOrder++
                            new TaxTypeMapping(
                                taxType: ttCfg,
                                taxName: tnCfg,
                                displayOrder: maxOrder,
                                active: true
                            ).save(flush: true, failOnError: true)
                            count++
                        } else if (!existingMap.active) {
                            existingMap.active = true
                            existingMap.save(flush: true, failOnError: true)
                            count++
                        }
                    }
                }
                flash.message = count > 0
                    ? "Mapped ${count} tax name(s) to ${ttCfg.label}."
                    : "Selected tax name(s) are already mapped to ${ttCfg.label}."
            }
            redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: ttCfg.id])
            return
        }

        if (!params.containsKey('businessTypeId') && !params.containsKey('jobIds') && (params.masterType || params.taxName || params.description)) {
            Map res = persistTaxMasterEntry(params)
            if (res.success) {
                flash.message = res.message
                redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: res.taxId])
            } else {
                flash.error = res.message
                redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
            }
            return
        }

        String mode = (params.mode ?: 'new').toString().trim().toLowerCase()
        Long bizId = params.long('businessTypeId')
        BusinessTypeConfig bt = bizId ? BusinessTypeConfig.get(bizId) : null
        if (!bt || !bt.active) {
            flash.error = 'Please select a Business Type.'
            redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
            return
        }

        Long taxMasterId = params.long('taxMasterId')
        TaxNameConfig tm = taxMasterId ? TaxNameConfig.get(taxMasterId) : null
        if (!tm) {
            flash.error = 'Please select a Tax Name.'
            redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
            return
        }

        List<Long> jobIdList = (params.jobIds?.toString() ?: '')
            .split(',')
            .collect { it.trim() }
            .findAll { it }
            .collect {
                try { Long.parseLong(it) } catch (NumberFormatException ignored) { null }
            }
            .findAll { it != null }

        if (!jobIdList) {
            flash.error = (mode == 'exist') ? 'Select at least one job to unmap.' : 'Select at least one Job Name to map.'
            redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
            return
        }

        int count = 0
        if (mode == 'exist') {
            jobIdList.each { Long jId ->
                JobNameConfig jn = JobNameConfig.get(jId)
                if (!jn) return
                int deactivated = TaxJobMapping.where {
                    taxName == tm && jobName == jn && (businessType == bt || businessType == null) && active != false
                }.updateAll(active: false) as int
                if (deactivated > 0) {
                    count++
                    jn.gstApplied = hasConfiguredTax(jn)
                    jn.save(flush: true)
                }
            }
            flash.message = count > 0
                ? "Unmapped ${count} job(s) from ${tm.label} (${bt.label})."
                : 'No matching tax mappings found to unmap.'
        } else {
            jobIdList.each { Long jId ->
                JobNameConfig jn = JobNameConfig.get(jId)
                if (!jn || !jn.active) return
                TaxJobMapping existingTjm = TaxJobMapping.findByTaxNameAndBusinessTypeAndJobName(tm, bt, jn)
                if (!existingTjm) {
                    new TaxJobMapping(taxName: tm, businessType: bt, jobName: jn, active: true).save(flush: true, failOnError: true)
                    if (tm.taxCategory == 'GST') {
                        jn.gstApplied = true
                        jn.save(flush: true)
                    }
                    count++
                } else if (existingTjm.active == false) {
                    existingTjm.active = true
                    existingTjm.save(flush: true, failOnError: true)
                    if (tm.taxCategory == 'GST') {
                        jn.gstApplied = true
                        jn.save(flush: true)
                    }
                    count++
                }
            }
            flash.message = count > 0
                ? "Mapped ${count} job(s) from ${bt.label} to ${tm.label}."
                : "Selected job(s) are already mapped to ${tm.label}."
        }
        redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: tm.id])
    }

    @Transactional
    def saveTaxRouting() {
        def account = resolveCurrentAccount()
        if (!account) return

        Long taxMasterId = params.long('taxMasterId')
        TaxNameConfig tm = taxMasterId ? TaxNameConfig.get(taxMasterId) : null
        if (!tm) {
            flash.error = 'Please select a Tax Name.'
            redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
            return
        }

        TaxTypeMapping firstTtm = TaxTypeMapping.findByTaxNameAndActive(tm, true, [sort: 'id', order: 'asc'])
        Long fallbackTypeId = params.long('taxTypeId') ?: firstTtm?.taxType?.id ?: tm.id

        List<Map<String, Long>> routePairs = []
        Set<String> seenPairs = new LinkedHashSet<>()
        String rawPairs = params.routePairs?.toString()?.trim()
        if (rawPairs) {
            rawPairs.split(',').each { String token ->
                String clean = token?.trim()
                if (!clean || !clean.contains(':')) return
                String[] parts = clean.split(':', 2)
                try {
                    Long bId = Long.parseLong(parts[0].trim())
                    Long jId = Long.parseLong(parts[1].trim())
                    String key = "${bId}:${jId}"
                    if (bId != null && jId != null && seenPairs.add(key)) {
                        routePairs << [bizId: bId, jobId: jId]
                    }
                } catch (NumberFormatException ignored) {}
            }
        }

        if (!routePairs) {
            List<Long> bizIdList = (params.businessTypeId?.toString() ?: '')
                .split(',')
                .collect { it.trim() }
                .findAll { it }
                .collect {
                    try { Long.parseLong(it) } catch (NumberFormatException ignored) { null }
                }
                .findAll { it != null }
            List<Long> jobIdList = (params.jobIds?.toString() ?: '')
                .split(',')
                .collect { it.trim() }
                .findAll { it }
                .collect {
                    try { Long.parseLong(it) } catch (NumberFormatException ignored) { null }
                }
                .findAll { it != null }

            if (!bizIdList) {
                flash.error = 'Please select at least one Business Type.'
                redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: fallbackTypeId])
                return
            }
            if (!jobIdList) {
                flash.error = 'Please select at least one Job Name.'
                redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: fallbackTypeId])
                return
            }
            bizIdList.each { Long bId ->
                jobIdList.each { Long jId ->
                    String key = "${bId}:${jId}"
                    if (seenPairs.add(key)) {
                        routePairs << [bizId: bId, jobId: jId]
                    }
                }
            }
        }

        BigDecimal pct = parseTaxPercent(params.taxPercent)
        BigDecimal sgst = 0.00G
        BigDecimal cgst = 0.00G
        BigDecimal igst = 0.00G
        String tmUpper = (tm.label ?: '').toUpperCase()
        if (tm.taxCategory != 'NORMAL_TAX') {
            if (tmUpper.contains('IGST')) {
                igst = pct
            } else if (tmUpper.contains('SGST') && tmUpper.contains('CGST')) {
                sgst = (pct / 2.0G).setScale(2, RoundingMode.HALF_UP)
                cgst = (pct - sgst).setScale(2, RoundingMode.HALF_UP)
            } else if (tmUpper.contains('SGST')) {
                sgst = pct
            } else if (tmUpper.contains('CGST')) {
                cgst = pct
            } else {
                sgst = (pct / 2.0G).setScale(2, RoundingMode.HALF_UP)
                cgst = (pct - sgst).setScale(2, RoundingMode.HALF_UP)
            }
        }

        int savedCount = 0
        Map<Long, BusinessTypeConfig> bizCache = [:]
        Map<Long, JobNameConfig> jobsToSync = [:]
        routePairs.each { Map<String, Long> pair ->
            BusinessTypeConfig bt = bizCache.computeIfAbsent(pair.bizId) { Long id -> BusinessTypeConfig.get(id) }
            JobNameConfig jn = JobNameConfig.get(pair.jobId)
            if (!bt || !bt.active || !jn || !jn.active) return
            if (!rawPairs && params.businessTypeId?.toString()?.contains(',') && !BusinessJobMapping.findByBusinessTypeAndJobNameAndActive(bt, jn, true)) {
                return
            }
            TaxJobMapping tjm = TaxJobMapping.findByTaxNameAndBusinessTypeAndJobName(tm, bt, jn)
                ?: new TaxJobMapping(taxName: tm, businessType: bt, jobName: jn)
            tjm.sgstPercent = sgst
            tjm.cgstPercent = cgst
            tjm.igstPercent = igst
            tjm.taxPercent = pct
            tjm.active = true
            tjm.save(flush: true, failOnError: true)
            jobsToSync[jn.id] = jn
            savedCount++
        }
        jobsToSync.values().each { JobNameConfig jn ->
            syncJobTaxFields(jn)
        }
        routePairs.each { Map<String, Long> pair ->
            BusinessTypeConfig bt = bizCache[pair.bizId]
            JobNameConfig jn = jobsToSync[pair.jobId]
            if (!bt || !jn) return
            BusinessJobMapping bjm = BusinessJobMapping.findByBusinessTypeAndJobNameAndActive(bt, jn, true)
            if (bjm && (bjm.routingConfigured == true || bjm.serviceRate != null)) {
                bjm.gstApplied = true
                bjm.save(flush: true, failOnError: true)
            }
        }

        Long displayTaxId = fallbackTypeId
        businessTypeService.markPriceDetailsDirty()
        flash.message = savedCount > 0
            ? "Tax Routing saved (${tm.label} ${pct}%) for ${savedCount} job(s)."
            : 'No matching jobs found for Tax Routing.'
        redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: displayTaxId])
    }

    private static List<TaxJobMapping> scopeTaxMappingsForBiz(List<TaxJobMapping> allTaxes, Long targetBizId) {
        List<TaxJobMapping> valid = (allTaxes ?: []).findAll { it.taxName != null }
        if (targetBizId == null) return valid
        return valid.findAll { it.businessType == null || it.businessType.id == targetBizId }
    }

    private static List<TaxJobMapping> deduplicateByTaxMaster(List<TaxJobMapping> taxes) {
        Map<Long, TaxJobMapping> byTaxMaster = new LinkedHashMap<>()
        (taxes ?: []).each { TaxJobMapping tjm ->
            Long tmId = tjm.taxName?.id ?: tjm.id
            TaxJobMapping existing = byTaxMaster[tmId]
            if (!existing || (tjm.businessType != null && existing.businessType == null) ||
                ((tjm.lastUpdated ?: tjm.dateCreated) && (!existing.lastUpdated || tjm.lastUpdated >= existing.lastUpdated))) {
                byTaxMaster[tmId] = tjm
            }
        }
        return byTaxMaster.values() as List<TaxJobMapping>
    }

    private static Map<String, BigDecimal> aggregateGstPercents(List<TaxJobMapping> taxes) {
        List<TaxJobMapping> uniqueTaxes = deduplicateByTaxMaster(taxes)
        BigDecimal totalSgst = uniqueTaxes.sum { it.sgstPercent ?: 0.00G } ?: 0.00G
        BigDecimal totalCgst = uniqueTaxes.sum { it.cgstPercent ?: 0.00G } ?: 0.00G
        BigDecimal totalIgst = uniqueTaxes.sum { it.igstPercent ?: 0.00G } ?: 0.00G
        return [
            sgst: [100.00G, totalSgst].min().setScale(2, RoundingMode.HALF_UP),
            cgst: [100.00G, totalCgst].min().setScale(2, RoundingMode.HALF_UP),
            igst: [100.00G, totalIgst].min().setScale(2, RoundingMode.HALF_UP)
        ]
    }

    private void syncJobTaxFields(JobNameConfig jn) {
        if (!jn) return
        List<TaxJobMapping> allForJob = TaxJobMapping.findAllByJobName(jn).findAll { it.active != false }
        Map<String, BigDecimal> pctMap = aggregateGstPercents(allForJob)
        jn.sgstPercent = pctMap.sgst
        jn.cgstPercent = pctMap.cgst
        jn.igstPercent = pctMap.igst
        jn.gstApplied = hasConfiguredTax(jn)
        jn.routingConfigured = true
        jn.save(flush: true, failOnError: true)
    }

    private static boolean hasConfiguredTax(JobNameConfig jn) {
        if (!jn) return false
        return TaxJobMapping.findAllByJobName(jn).any {
            it.active != false && (
                it.taxName?.taxCategory == 'GST' ||
                (it.taxPercent ?: 0.00G) > 0.00G ||
                (it.sgstPercent ?: 0.00G) > 0.00G ||
                (it.cgstPercent ?: 0.00G) > 0.00G ||
                (it.igstPercent ?: 0.00G) > 0.00G
            )
        }
    }

    private static final Map<String, String> TAX_HINT_FULL_FORMS = [
        gst : 'Goods and Services Tax',
        igst: 'Integrated Goods and Services Tax',
        sgst: 'State Goods and Services Tax',
        cgst: 'Central Goods and Services Tax'
    ]

    private static String expandTaxHint(String rawHint) {
        if (!rawHint) return null
        return TAX_HINT_FULL_FORMS[rawHint.trim().toLowerCase()] ?: rawHint
    }

    private static BigDecimal computeJobGrandTotal(JobNameConfig jn, List<TaxJobMapping> jobTaxes = [], Long targetBizId = null, BusinessJobMapping targetBjm = null, boolean anyBjmConfigured = false) {
        if (!jn) return 0.00G
        Map routingState = BusinessTypeService.resolveMappingRoutingState(targetBjm, jn, anyBjmConfigured)
        BigDecimal svcRate = [((routingState.serviceRate ?: 0.00G) as BigDecimal), 0.00G].max().setScale(2, RoundingMode.HALF_UP)
        boolean isOut = (((routingState.routingType ?: 'INSOURCE') as String).toUpperCase() == 'OUTSOURCE')
        BigDecimal prVal = routingState.partyRate as BigDecimal
        BigDecimal scVal = routingState.serviceCharge as BigDecimal
        BigDecimal rawPartyRate = (prVal != null && prVal > 0.00G)
            ? prVal
            : ((scVal != null && scVal > 0.00G) ? scVal : 0.00G)
        BigDecimal partyRate = isOut ? [rawPartyRate, 0.00G].max().setScale(2, RoundingMode.HALF_UP) : 0.00G
        BigDecimal baseTotal = (svcRate + partyRate).setScale(2, RoundingMode.HALF_UP)

        if (routingState.gstApplied != true) {
            return baseTotal
        }

        List<TaxJobMapping> validTaxes = (jobTaxes ?: []).findAll { it.taxName != null }
        List<TaxJobMapping> scopedTaxes = (targetBizId != null)
            ? deduplicateByTaxMaster(scopeTaxMappingsForBiz(validTaxes, targetBizId))
            : deduplicateByTaxMaster(validTaxes)

        if (targetBizId != null && scopedTaxes.isEmpty() && !validTaxes.isEmpty()) {
            return baseTotal
        }

        List<TaxJobMapping> normalMapped = scopedTaxes.findAll { (it.taxName.taxCategory ?: '').toUpperCase() == 'NORMAL_TAX' }
        List<TaxJobMapping> gstMapped = scopedTaxes.findAll { (it.taxName.taxCategory ?: 'GST').toUpperCase() != 'NORMAL_TAX' }
        boolean showGstRows = !gstMapped.isEmpty() || normalMapped.isEmpty()

        BigDecimal totalTax = 0.00G
        if (showGstRows) {
            Map<String, BigDecimal> pctMap = !scopedTaxes.isEmpty()
                ? aggregateGstPercents(scopedTaxes)
                : [
                    sgst: [((routingState.sgstPercent ?: 0.00G) as BigDecimal), 0.00G].max(),
                    cgst: [((routingState.cgstPercent ?: 0.00G) as BigDecimal), 0.00G].max(),
                    igst: [((routingState.igstPercent ?: 0.00G) as BigDecimal), 0.00G].max()
                ]
            totalTax += (baseTotal * pctMap.sgst / 100.00G).setScale(2, RoundingMode.HALF_UP)
            totalTax += (baseTotal * pctMap.cgst / 100.00G).setScale(2, RoundingMode.HALF_UP)
            totalTax += (baseTotal * pctMap.igst / 100.00G).setScale(2, RoundingMode.HALF_UP)
        }
        normalMapped.each { TaxJobMapping nm ->
            BigDecimal nPct = [(nm.taxPercent ?: 0.00G), 0.00G].max()
            totalTax += (baseTotal * nPct / 100.00G).setScale(2, RoundingMode.HALF_UP)
        }
        return (baseTotal + totalTax).setScale(2, RoundingMode.HALF_UP)
    }

    private static BigDecimal parseTaxPercent(def raw) {
        if (!raw?.toString()?.trim()) return 0.00G
        try {
            BigDecimal v = new BigDecimal(raw.toString().trim())
            if (v < 0.00G) return 0.00G
            if (v > 100.00G) return 100.00G
            return v.setScale(2, RoundingMode.HALF_UP)
        } catch (NumberFormatException ignored) {
            return 0.00G
        }
    }

    private def resolveCurrentAccount(boolean redirectOnMissing = true) {
        def account = authService.resolveSessionAccount(session)
        if (!account && redirectOnMissing) {
            redirect(controller: 'auth', action: 'login')
            return null
        }
        return account
    }
}
