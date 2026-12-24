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
                fetchMode('taxMaster', FetchMode.JOIN)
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
                taxMasters: [],
                taxTypeMasters: [],
                taxNameMasters: [],
                taxTypeMappings: [],
                taxJobMappings: [],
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

        List<TaxMaster> taxMasters = TaxMaster.createCriteria().list {
            fetchMode('mappedTaxType', FetchMode.JOIN)
            order('id', 'asc')
        } as List<TaxMaster>
        List<TaxMaster> taxTypeMasters = taxMasters.findAll {
            (it.masterType ?: '').toUpperCase() == 'TAX_TYPE' ||
            (!it.masterType && (it.description?.equalsIgnoreCase('Tax Type') || it.taxName?.toUpperCase() in ['GST', 'NORMAL TAX', 'COMMON TAX', 'OTHER TAX']))
        }
        List<TaxMaster> taxNameMasters = taxMasters.findAll { !taxTypeMasters.contains(it) }
        List<TaxTypeMapping> taxTypeMappings = TaxTypeMapping.createCriteria().list {
            eq('active', true)
            fetchMode('taxType', FetchMode.JOIN)
            fetchMode('taxName', FetchMode.JOIN)
            order('displayOrder', 'asc')
            order('id', 'asc')
        } as List<TaxTypeMapping>
        taxTypeMappings = taxTypeMappings.findAll { it.taxType != null && it.taxName != null }
        List<TaxJobMapping> taxJobMappings = TaxJobMapping.createCriteria().list {
            fetchMode('taxMaster', FetchMode.JOIN)
            fetchMode('businessType', FetchMode.JOIN)
            fetchMode('jobName', FetchMode.JOIN)
            fetchMode('jobName.mayyam', FetchMode.JOIN)
        } as List<TaxJobMapping>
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
            taxMasters: taxMasters,
            taxTypeMasters: taxTypeMasters,
            taxNameMasters: taxNameMasters,
            taxTypeMappings: taxTypeMappings,
            taxJobMappings: taxJobMappings,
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
            fetchMode('taxMaster', FetchMode.JOIN)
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

        List<TaxJobMapping> validTaxes = (jobTaxes ?: []).findAll { it.taxMaster != null }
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
                taxCategory: (tjm.taxMaster.taxCategory ?: 'GST').toUpperCase(),
                taxName: (tjm.taxMaster.taxName ?: ''),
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

        EsevaiMayyam mayyam = params.id ? EsevaiMayyam.get(params.long('id')) : new EsevaiMayyam()
        if (!mayyam) {
            flash.error = 'E-Sevai Mayyam record not found.'
            redirect(action: 'index', params: [tab: 'party', section: 'party'])
            return
        }

        String requestedType = params.mayyamType?.toString()?.trim()?.toUpperCase()
        mayyam.mayyamType = ['INSOURCE', 'OUTSOURCE'].contains(requestedType) ? requestedType : (mayyam.mayyamType ?: 'OUTSOURCE')
        mayyam.partyName = params.partyName?.toString()?.trim()
        mayyam.contactPerson = params.contactPerson?.toString()?.trim() ?: null
        mayyam.mobileNumber = params.mobileNumber?.toString()?.trim() ?: null
        mayyam.email = params.email?.toString()?.trim() ?: null
        mayyam.address = params.address?.toString()?.trim() ?: null
        mayyam.gstin = params.gstin?.toString()?.trim()?.toUpperCase() ?: null
        mayyam.notes = params.notes?.toString()?.trim() ?: null
        mayyam.active = params.active == null ? true : params.boolean('active')

        if (mayyam.save(flush: true)) {
            JobNameConfig.findAllByMayyam(mayyam).each { JobNameConfig jcfg ->
                jcfg.partnerName = mayyam.partyName
                jcfg.routingType = mayyam.mayyamType
                jcfg.save(flush: true)
            }
            flash.message = "E-Sevai Mayyam '${mayyam.partyName}' saved."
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
            mayyam.delete(flush: true)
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
            redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: (result.tax as TaxMaster).id])
        } else {
            flash.error = result.message
            redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
        }
    }

    private Map persistTaxMasterEntry(Map params) {
        String masterType = (params.masterType ?: '').toString().trim().toUpperCase()
        String rawDesc = params.description?.toString()?.trim()
        String rawHint = expandTaxHint(params.hint?.toString()?.trim())
        String explicitName = params.taxName?.toString()?.trim()
        String taxName = explicitName ?: rawDesc
        if (!taxName) {
            return [success: false, message: 'Please enter a Tax Type or Tax Name.']
        }

        String explicitCat = params.taxCategory?.toString()?.trim()?.toUpperCase()
        String taxCategory
        if (['GST', 'NORMAL_TAX'].contains(explicitCat)) {
            taxCategory = explicitCat
        } else {
            String up = taxName.toUpperCase()
            taxCategory = (up.contains('GST') || up.contains('SGST') || up.contains('CGST') || up.contains('IGST')) ? 'GST' : 'NORMAL_TAX'
        }

        String description = rawHint ?: (
            (explicitName && rawDesc && explicitName != rawDesc)
                ? rawDesc
                : (masterType == 'TAX_TYPE' ? 'Tax Type' : (taxCategory == 'GST' ? 'GST' : 'Normal Tax'))
        )
        Long editId = params.long('id')
        TaxMaster tax = editId ? TaxMaster.get(editId) : null
        if (editId && !tax) {
            return [success: false, message: 'Tax Master entry not found.']
        }

        TaxMaster duplicate = TaxMaster.findByTaxName(taxName)
        if (duplicate && duplicate.id != tax?.id) {
            if (!editId) {
                tax = duplicate
            } else {
                return [success: false, message: "Tax Master '${taxName}' already exists."]
            }
        }

        String resolvedMasterType = (masterType == 'TAX_TYPE') ? 'TAX_TYPE' : 'TAX_NAME'
        tax = tax ?: new TaxMaster(taxName: taxName)
        tax.taxName = taxName
        tax.taxCategory = taxCategory
        tax.masterType = resolvedMasterType
        tax.description = description

        if (tax.save(flush: true)) {
            return [success: true, tax: tax, message: "Tax Master '${tax.taxName}' saved."]
        }
        return [success: false, message: tax.errors.allErrors.collect { it.defaultMessage ?: it.code }.join(', ')]
    }

    @Transactional
    def deleteTaxMaster(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        TaxMaster tm = id ? TaxMaster.get(id) : null
        if (tm) {
            String name = tm.taxName
            List<TaxJobMapping> mappings = TaxJobMapping.findAllByTaxMaster(tm)
            List<JobNameConfig> affectedJobs = mappings.collect { it.jobName }.findAll { it }.unique { it.id }
            mappings.each { TaxJobMapping tjm ->
                tjm.delete(flush: true)
            }
            affectedJobs.each { JobNameConfig jn ->
                syncJobTaxFields(jn)
            }
            TaxTypeMapping.where { taxType == tm || taxName == tm }.deleteAll()
            TaxMaster.findAllByMappedTaxType(tm).each { TaxMaster child ->
                child.mappedTaxType = null
                child.save(flush: true)
            }
            tm.delete(flush: true)
            flash.message = "Tax Master '${name}' deleted."
        } else {
            flash.error = 'Tax Master entry not found.'
        }
        redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
    }

    @Transactional
    def unmapTaxName(Long id) {
        def account = resolveCurrentAccount()
        if (!account) return

        TaxMaster tn = id ? TaxMaster.get(id) : null
        Long reqTypeId = params.long('typeId') ?: tn?.mappedTaxType?.id
        TaxMaster taxType = reqTypeId ? TaxMaster.get(reqTypeId) : null
        if (tn && taxType) {
            TaxTypeMapping.where { taxType == taxType && taxName == tn }.deleteAll()
            if (tn.mappedTaxType?.id == taxType.id) {
                TaxTypeMapping nextMap = TaxTypeMapping.findByTaxNameAndActive(tn, true, [sort: 'id', order: 'asc'])
                tn.mappedTaxType = nextMap?.taxType
                tn.save(flush: true)
            }
            flash.message = "Unmapped '${tn.taxName}' from '${taxType.taxName}'."
        } else if (tn && tn.mappedTaxType) {
            String typeName = tn.mappedTaxType.taxName
            reqTypeId = tn.mappedTaxType.id
            tn.mappedTaxType = null
            tn.save(flush: true)
            flash.message = "Unmapped '${tn.taxName}' from '${typeName}'."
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
        Long taxId = tjm?.taxMaster?.id
        if (tjm) {
            JobNameConfig jn = tjm.jobName
            String label = jn?.label ?: 'Job'
            String taxName = tjm.taxMaster?.taxName ?: 'Tax'
            tjm.delete(flush: true)
            if (jn) {
                syncJobTaxFields(jn)
            }
            flash.message = "Unmapped '${label}' from '${taxName}'."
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
            TaxMaster taxType = taxTypeId ? TaxMaster.get(taxTypeId) : null
            if (!taxType) {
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
                redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: taxType.id])
                return
            }

            int count = 0
            if (mode == 'exist') {
                taxNameIdList.each { Long tnId ->
                    TaxMaster tn = TaxMaster.get(tnId)
                    if (!tn) return
                    int deleted = TaxTypeMapping.where { taxType == taxType && taxName == tn }.deleteAll() as int
                    boolean legacyMatched = (tn.mappedTaxType?.id == taxType.id)
                    if (legacyMatched) {
                        TaxTypeMapping nextMap = TaxTypeMapping.findByTaxNameAndActive(tn, true, [sort: 'id', order: 'asc'])
                        tn.mappedTaxType = nextMap?.taxType
                        tn.save(flush: true, failOnError: true)
                    }
                    if (deleted > 0 || legacyMatched) count++
                }
                flash.message = count > 0
                    ? "Unmapped ${count} tax name(s) from ${taxType.taxName}."
                    : 'No matching tax name mappings found to unmap.'
            } else {
                Integer maxOrder = TaxTypeMapping.findAllByTaxType(taxType).collect { it.displayOrder ?: 0 }.max() ?: 0
                taxNameIdList.each { Long tnId ->
                    TaxMaster tn = TaxMaster.get(tnId)
                    if (tn && tn.id != taxType.id) {
                        TaxTypeMapping existingMap = TaxTypeMapping.findByTaxTypeAndTaxName(taxType, tn)
                        if (!existingMap) {
                            maxOrder++
                            new TaxTypeMapping(
                                taxType: taxType,
                                taxName: tn,
                                displayOrder: maxOrder,
                                active: true
                            ).save(flush: true, failOnError: true)
                            count++
                        } else if (!existingMap.active) {
                            existingMap.active = true
                            existingMap.save(flush: true, failOnError: true)
                            count++
                        }
                        if (!tn.mappedTaxType) {
                            tn.mappedTaxType = taxType
                            tn.taxCategory = taxType.taxCategory
                            tn.masterType = 'TAX_NAME'
                            tn.save(flush: true, failOnError: true)
                        }
                    }
                }
                flash.message = count > 0
                    ? "Mapped ${count} tax name(s) to ${taxType.taxName}."
                    : "Selected tax name(s) are already mapped to ${taxType.taxName}."
            }
            redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: taxType.id])
            return
        }

        if (!params.containsKey('businessTypeId') && !params.containsKey('jobIds') && (params.masterType || params.taxName || params.description)) {
            Map res = persistTaxMasterEntry(params)
            if (res.success) {
                flash.message = res.message
                redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: (res.tax as TaxMaster).id])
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
        TaxMaster tm = taxMasterId ? TaxMaster.get(taxMasterId) : null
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
                int deleted = TaxJobMapping.where {
                    taxMaster == tm && jobName == jn && (businessType == bt || businessType == null)
                }.deleteAll() as int
                if (deleted > 0) {
                    count++
                    jn.gstApplied = hasConfiguredTax(jn)
                    jn.save(flush: true)
                }
            }
            flash.message = count > 0
                ? "Unmapped ${count} job(s) from ${tm.taxName} (${bt.label})."
                : 'No matching tax mappings found to unmap.'
        } else {
            jobIdList.each { Long jId ->
                JobNameConfig jn = JobNameConfig.get(jId)
                if (!jn || !jn.active) return
                if (!TaxJobMapping.findByTaxMasterAndBusinessTypeAndJobName(tm, bt, jn)) {
                    new TaxJobMapping(taxMaster: tm, businessType: bt, jobName: jn).save(flush: true, failOnError: true)
                    if (tm.taxCategory == 'GST') {
                        jn.gstApplied = true
                        jn.save(flush: true)
                    }
                    count++
                }
            }
            flash.message = count > 0
                ? "Mapped ${count} job(s) from ${bt.label} to ${tm.taxName}."
                : "Selected job(s) are already mapped to ${tm.taxName}."
        }
        redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: tm.id])
    }

    @Transactional
    def saveTaxRouting() {
        def account = resolveCurrentAccount()
        if (!account) return

        Long taxMasterId = params.long('taxMasterId')
        TaxMaster tm = taxMasterId ? TaxMaster.get(taxMasterId) : null
        if (!tm) {
            flash.error = 'Please select a Tax Name.'
            redirect(action: 'index', params: [section: 'gst', tab: 'gst'])
            return
        }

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
                redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: tm.mappedTaxType?.id ?: tm.id])
                return
            }
            if (!jobIdList) {
                flash.error = 'Please select at least one Job Name.'
                redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: tm.mappedTaxType?.id ?: tm.id])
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
        String tmUpper = (tm.taxName ?: '').toUpperCase()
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
            TaxJobMapping tjm = TaxJobMapping.findByTaxMasterAndBusinessTypeAndJobName(tm, bt, jn)
                ?: new TaxJobMapping(taxMaster: tm, businessType: bt, jobName: jn)
            tjm.sgstPercent = sgst
            tjm.cgstPercent = cgst
            tjm.igstPercent = igst
            tjm.taxPercent = pct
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

        Long displayTaxId = params.long('taxTypeId') ?: tm.mappedTaxType?.id ?: TaxTypeMapping.findByTaxNameAndActive(tm, true)?.taxType?.id ?: tm.id
        flash.message = savedCount > 0
            ? "Tax Routing saved (${tm.taxName} ${pct}%) for ${savedCount} job(s)."
            : 'No matching jobs found for Tax Routing.'
        redirect(action: 'index', params: [section: 'gst', tab: 'gst', taxId: displayTaxId])
    }

    private static List<TaxJobMapping> scopeTaxMappingsForBiz(List<TaxJobMapping> allTaxes, Long targetBizId) {
        List<TaxJobMapping> valid = (allTaxes ?: []).findAll { it.taxMaster != null }
        if (targetBizId == null) return valid
        return valid.findAll { it.businessType == null || it.businessType.id == targetBizId }
    }

    private static List<TaxJobMapping> deduplicateByTaxMaster(List<TaxJobMapping> taxes) {
        Map<Long, TaxJobMapping> byTaxMaster = new LinkedHashMap<>()
        (taxes ?: []).each { TaxJobMapping tjm ->
            Long tmId = tjm.taxMaster?.id ?: tjm.id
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
        List<TaxJobMapping> allForJob = TaxJobMapping.findAllByJobName(jn)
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
            it.taxMaster?.taxCategory == 'GST' ||
            (it.taxPercent ?: 0.00G) > 0.00G ||
            (it.sgstPercent ?: 0.00G) > 0.00G ||
            (it.cgstPercent ?: 0.00G) > 0.00G ||
            (it.igstPercent ?: 0.00G) > 0.00G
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

        List<TaxJobMapping> validTaxes = (jobTaxes ?: []).findAll { it.taxMaster != null }
        List<TaxJobMapping> scopedTaxes = (targetBizId != null)
            ? deduplicateByTaxMaster(scopeTaxMappingsForBiz(validTaxes, targetBizId))
            : deduplicateByTaxMaster(validTaxes)

        if (targetBizId != null && scopedTaxes.isEmpty() && !validTaxes.isEmpty()) {
            return baseTotal
        }

        List<TaxJobMapping> normalMapped = scopedTaxes.findAll { (it.taxMaster.taxCategory ?: '').toUpperCase() == 'NORMAL_TAX' }
        List<TaxJobMapping> gstMapped = scopedTaxes.findAll { (it.taxMaster.taxCategory ?: 'GST').toUpperCase() != 'NORMAL_TAX' }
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
