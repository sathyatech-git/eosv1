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

        activeMappings.each { BusinessJobMapping bjm ->
            Long btId = bjm.businessType.id
            Long jId = bjm.jobName.id
            jobNameCounts[btId] = (jobNameCounts[btId] ?: 0) + 1
            mappedJobIds.add(jId)
            bizByJobId[jId] << bjm.businessType
            if (selectedBiz && btId == selectedBiz.id) {
                jobNames << bjm.jobName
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
            render(view: 'index', model: [
                user: account,
                shop: shopUser,
                storeName: storeName,
                isAdmin: isAdmin,
                roleTitle: roleTitle,
                activeSection: activeSection,
                activeTab: activeTab,
                businessTypes: businessTypes,
                selectedBiz: selectedBiz,
                jobNames: jobNames,
                selectedJob: selectedJob,
                unmappedJobs: [],
                mappedJobs: [],
                routingJobs: [],
                bizLabelsByJobId: [:],
                bizIconsByJobId: [:],
                routingPayloads: [],
                partyDetails: [],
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

        List<Map> routingPayloads = routingJobs.collect { JobNameConfig rj ->
            buildJobRoutingPayload(rj, bizByJobId[rj.id]?.getAt(0), bizLabelsByJobId[rj.id])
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
            selectedBiz: selectedBiz,
            jobNames: jobNames,
            selectedJob: selectedJob,
            unmappedJobs: unmappedJobs,
            mappedJobs: activeMappings,
            routingJobs: routingJobs,
            bizLabelsByJobId: bizLabelsByJobId,
            bizIconsByJobId: bizIconsByJobId,
            routingPayloads: routingPayloads,
            partyDetails: EsevaiMayyam.findAllByActive(true, [sort: 'partyName', order: 'asc']),
            jobNameCounts: jobNameCounts
        ])
    }

    @Transactional
    def saveMaster() {
        def account = resolveCurrentAccount()
        if (!account) return

        Map result = businessTypeService.saveBusinessMaster(params)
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

    def fetchJobRoutingDetails(Long jobId) {
        if (!resolveCurrentAccount(false)) {
            render([success: false, message: 'Unauthorized'] as JSON)
            return
        }
        JobNameConfig rj = jobId ? JobNameConfig.get(jobId) : null
        if (!rj || !rj.active) {
            render([success: false, message: 'Job not found'] as JSON)
            return
        }
        BusinessTypeConfig firstBiz = BusinessJobMapping.findByJobNameAndActive(rj, true)?.businessType
        Map payload = buildJobRoutingPayload(rj, firstBiz, firstBiz?.label ?: 'Unmapped')
        render(([success: true, data: payload] as JSON))
    }

    private Map buildJobRoutingPayload(JobNameConfig rj, BusinessTypeConfig firstBiz, String bizLabelText) {
        BigDecimal svcRate = (rj.defaultFee ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
        BigDecimal partyRate = (rj.partyRate != null && rj.partyRate > 0)
            ? rj.partyRate
            : ((rj.serviceCharge != null && rj.serviceCharge > 0) ? rj.serviceCharge : 0.00G)

        BigDecimal sgst = (rj.sgstPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
        BigDecimal igst = (rj.igstPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
        BigDecimal cgst = (rj.cgstPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
        boolean gstApplied = (rj.gstApplied == true)

        String partyDisplay = rj.mayyam?.partyName ?: rj.partnerName ?: ''
        List<String> mappedParties = partyDisplay ? [partyDisplay] : []

        return [
            id: rj.id?.toString(),
            label: rj.label ?: '',
            bizId: firstBiz?.id ? firstBiz.id.toString() : '',
            bizLabel: bizLabelText ?: 'Unmapped',
            routingType: (rj.routingType ?: 'INSOURCE').toUpperCase(),
            partnerName: partyDisplay,
            serviceRate: svcRate,
            partyRate: partyRate.setScale(2, RoundingMode.HALF_UP),
            gstApplied: gstApplied,
            sgstPercent: sgst,
            igstPercent: igst,
            cgstPercent: cgst,
            mappedParties: mappedParties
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
        if (editId && masterType == 'JOB_NAME') {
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

    private def resolveCurrentAccount(boolean redirectOnMissing = true) {
        def account = authService.resolveSessionAccount(session)
        if (!account && redirectOnMissing) {
            redirect(controller: 'auth', action: 'login')
            return null
        }
        return account
    }
}
