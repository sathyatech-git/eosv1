package com.esevai

import grails.converters.JSON
import grails.gorm.transactions.Transactional
import org.hibernate.FetchMode
import java.math.RoundingMode

class ConfigurationController {

    BusinessTypeService businessTypeService

    private static final List<Map> ICON_OPTIONS = [
        [value: 'bi-briefcase-fill', label: 'General Service'],
        [value: 'bi-files', label: 'Photocopy / Files'],
        [value: 'bi-printer-fill', label: 'Printer / Printout'],
        [value: 'bi-cash-coin', label: 'Money / Cash'],
        [value: 'bi-award-fill', label: 'Certificates'],
        [value: 'bi-layers-fill', label: 'Lamination / Layers'],
        [value: 'bi-camera-fill', label: 'Photos / Camera'],
        [value: 'bi-book-fill', label: 'Book Binding'],
        [value: 'bi-shield-check', label: 'Claims / Welfare'],
        [value: 'bi-person-badge-fill', label: 'Identity Card'],
        [value: 'bi-file-earmark-richtext-fill', label: 'Printing Jobs'],
        [value: 'bi-file-earmark-word-fill', label: 'Document Preparing'],
        [value: 'bi-receipt', label: 'Bill Payments'],
        [value: 'bi-globe2', label: 'Online Services'],
        [value: 'bi-ticket-perforated-fill', label: 'Ticket Booking'],
        [value: 'bi-truck', label: 'Courier / Delivery'],
        [value: 'bi-bank', label: 'Banking / CSC']
    ]

    private static final List<Map> FIELD_TYPE_OPTIONS = [
        [value: 'TEXT', label: 'Text Input'],
        [value: 'NUMBER', label: 'Number'],
        [value: 'TEL', label: 'Mobile Number (10 digits)'],
        [value: 'DATE', label: 'Date Picker'],
        [value: 'SELECT', label: 'Dropdown Select'],
        [value: 'TEXTAREA', label: 'Multi-line Notes']
    ]

    def index(Long bizId, Long jobId, String tab, String section) {
        User user = resolveCurrentUser()
        if (!user) return

        businessTypeService.ensureSeeded()
        boolean isAdmin = user.isAdmin()
        boolean isMasterAjax = (request.getHeader('X-Requested-With') == 'XMLHttpRequest')

        List<BusinessTypeConfig> businessTypes = businessTypeService.listActiveConfigs()
        BusinessTypeConfig selectedBiz = bizId ? businessTypes.find { it.id == bizId } : null

        List<JobNameConfig> routingJobs = JobNameConfig.createCriteria().list {
            eq('active', true)
            fetchMode('businessType', FetchMode.JOIN)
        } as List<JobNameConfig>
        routingJobs.sort { JobNameConfig a, JobNameConfig b ->
            ((a.businessType?.displayOrder ?: 9999) <=> (b.businessType?.displayOrder ?: 9999)) ?:
            ((a.displayOrder ?: 0) <=> (b.displayOrder ?: 0)) ?:
            (a.id <=> b.id)
        }

        Map<Long, Integer> jobNameCounts = [:]
        List<JobNameConfig> jobNames = []
        List<JobNameConfig> unmappedJobs = []
        List<JobNameConfig> mappedJobs = []
        routingJobs.each { JobNameConfig jn ->
            Long btId = jn.businessType?.id
            if (btId != null) {
                jobNameCounts[btId] = (jobNameCounts[btId] ?: 0) + 1
                if (selectedBiz && btId == selectedBiz.id) {
                    jobNames << jn
                }
                if (!isMasterAjax) {
                    mappedJobs << jn
                }
            } else if (!isMasterAjax) {
                unmappedJobs << jn
            }
        }
        if (!isMasterAjax) {
            unmappedJobs.sort { JobNameConfig a, JobNameConfig b ->
                ((a.displayOrder ?: 0) <=> (b.displayOrder ?: 0)) ?: (a.id <=> b.id)
            }
        }

        JobNameConfig selectedJob = jobId ? jobNames.find { it.id == jobId } : null
        String activeTab = ['master', 'mapping', 'routing', 'party', 'price'].contains(tab) ? tab : 'master'
        String activeSection = ['job', 'party', 'price', 'gst'].contains(section) ? section : (activeTab == 'party' ? 'party' : (activeTab == 'price' ? 'price' : 'job'))
        String roleTitle = isAdmin ? 'Administrator' : (user.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : (user.shop ? 'Shop Staff / Employee' : 'Customer'))

        if (isMasterAjax) {
            render(view: 'index', model: [
                user: user,
                shop: user.shop,
                storeName: user.shop?.shopName ?: 'E-Sevai Store',
                isAdmin: isAdmin,
                roleTitle: roleTitle,
                activeSection: activeSection,
                activeTab: activeTab,
                businessTypes: businessTypes,
                selectedBiz: selectedBiz,
                jobNames: jobNames,
                selectedJob: selectedJob,
                jobFields: [],
                unmappedJobs: [],
                mappedJobs: [],
                routingJobs: [],
                routingPayloads: [],
                partyDetails: [],
                partyJobMappings: [],
                priceMasters: [],
                jobNameCounts: jobNameCounts,
                fieldCounts: [:],
                iconOptions: ICON_OPTIONS,
                fieldTypeOptions: FIELD_TYPE_OPTIONS
            ])
            return
        }

        List<JobFieldConfig> jobFields = selectedJob ? businessTypeService.listFieldsForJobName(selectedJob.id) : []
        List<PriceMaster> priceMasters = PriceMaster.createCriteria().list {
            fetchMode('jobNameConfig', FetchMode.JOIN)
        } as List<PriceMaster>
        List<PartyJobMapping> partyJobMappings = PartyJobMapping.createCriteria().list {
            fetchMode('party', FetchMode.JOIN)
            fetchMode('jobNameConfig', FetchMode.JOIN)
        } as List<PartyJobMapping>
        List<ServiceRateMapping> defaultRateMappings = ServiceRateMapping.createCriteria().list {
            eq('active', true)
            isNull('thirdParty')
            fetchMode('gstMapping', FetchMode.JOIN)
        } as List<ServiceRateMapping>
        Map<String, ServiceRateMapping> srmByLabel = [:]
        defaultRateMappings.each { ServiceRateMapping srm ->
            if (srm.serviceName && !srmByLabel.containsKey(srm.serviceName)) {
                srmByLabel[srm.serviceName] = srm
            }
        }

        String storeName = user.shop?.shopName ?: ESevaiShop.findByApprovalStatus('APPROVED', [sort: 'id', order: 'asc'])?.shopName ?: ESevaiShop.list([max: 1, sort: 'id', order: 'asc'])?.getAt(0)?.shopName ?: 'E-Sevai Store'
        Map<Long, PriceMaster> pmByJobId = priceMasters.findAll { it.jobNameConfig?.id }.collectEntries { [(it.jobNameConfig.id): it] }
        Map<Long, List<String>> mappedPartiesByJobId = [:].withDefault { [] }
        partyJobMappings.each { PartyJobMapping pjm ->
            if (pjm.jobNameConfig?.id && pjm.party?.partyName) {
                mappedPartiesByJobId[pjm.jobNameConfig.id] << pjm.party.partyName
            }
        }
        List<Map> routingPayloads = routingJobs.collect { JobNameConfig rj ->
            buildJobRoutingPayload(rj, pmByJobId[rj.id], mappedPartiesByJobId[rj.id], srmByLabel[rj.label])
        }

        render(view: 'index', model: [
            user: user,
            shop: user.shop,
            storeName: storeName,
            isAdmin: isAdmin,
            roleTitle: roleTitle,
            activeSection: activeSection,
            activeTab: activeTab,
            businessTypes: businessTypes,
            selectedBiz: selectedBiz,
            jobNames: jobNames,
            selectedJob: selectedJob,
            jobFields: jobFields,
            unmappedJobs: unmappedJobs,
            mappedJobs: mappedJobs,
            routingJobs: routingJobs,
            routingPayloads: routingPayloads,
            partyDetails: PartyDetail.list(sort: 'partyName', order: 'asc'),
            partyJobMappings: partyJobMappings,
            priceMasters: priceMasters,
            jobNameCounts: jobNameCounts,
            fieldCounts: [:],
            iconOptions: ICON_OPTIONS,
            fieldTypeOptions: FIELD_TYPE_OPTIONS
        ])
    }

    @Transactional
    def saveMaster() {
        User user = resolveCurrentUser()
        if (!user) return

        Map result = businessTypeService.saveBusinessMaster(params)
        if (result.success) {
            BusinessTypeConfig cfg = result.config as BusinessTypeConfig
            new AuditLog(
                user: user,
                action: 'BUSINESS_MASTER_SAVED',
                entityName: cfg ? 'BusinessTypeConfig' : 'JobNameConfig',
                entityId: cfg?.id,
                details: "User [${user.username}] saved Business Master: ${result.message}"
            ).save(flush: true)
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
        User user = resolveCurrentUser()
        if (!user) return

        Map result = businessTypeService.mapJobNameToBusinessType(params.long('jobId'), params.long('businessTypeId'))
        if (result.success) {
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        redirect(action: 'index', params: [tab: 'mapping', mapFilter: params.mapFilter ?: 'new'])
    }

    @Transactional
    def unmapJob(Long id) {
        User user = resolveCurrentUser()
        if (!user) return

        Map result = businessTypeService.unmapJobName(id)
        if (result.success) {
            new AuditLog(
                user: user,
                action: 'JOB_NAME_UNMAPPED',
                entityName: 'JobNameConfig',
                entityId: id,
                details: "User [${user.username}] ${result.message}"
            ).save(flush: true)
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
        User user = resolveCurrentUser()
        if (!user) return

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
                Map res = businessTypeService.unmapJobName(jId)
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
        User sessionUser = session.loggedInUser as User
        if (!sessionUser?.id) {
            render([success: false, message: 'Unauthorized'] as JSON)
            return
        }
        JobNameConfig rj = jobId ? JobNameConfig.get(jobId) : null
        if (!rj || !rj.active) {
            render([success: false, message: 'Job not found'] as JSON)
            return
        }
        PriceMaster pm = PriceMaster.findByJobNameConfig(rj)
        List<String> mappedParties = PartyJobMapping.findAllByJobNameConfig(rj)*.party*.partyName?.findAll { it } ?: []
        ServiceRateMapping srm = rj?.label
            ? ServiceRateMapping.findByServiceNameAndThirdPartyIsNullAndActive(rj.label, true)
            : null
        Map payload = buildJobRoutingPayload(rj, pm, mappedParties, srm)
        render(([success: true, data: payload] as JSON))
    }

    private Map buildJobRoutingPayload(JobNameConfig rj, PriceMaster pmEntry, List<String> mappedParties, ServiceRateMapping srm = null) {

        BigDecimal svcRate = (rj.defaultFee != null && rj.defaultFee > 0)
            ? rj.defaultFee
            : ((pmEntry?.fixRate != null && pmEntry.fixRate > 0)
                ? pmEntry.fixRate
                : (srm?.basePrice ?: (rj.defaultFee ?: 0.00G)))

        BigDecimal partyRate = (rj.partyRate != null && rj.partyRate > 0)
            ? rj.partyRate
            : ((rj.serviceCharge != null && rj.serviceCharge > 0) ? rj.serviceCharge : 0.00G)

        BigDecimal pmSgst = 0.00G
        BigDecimal pmIgst = 0.00G
        BigDecimal pmCgst = 0.00G
        if (pmEntry?.gstPercent != null && pmEntry.gstPercent > 0) {
            if (pmEntry.igst != null && pmEntry.igst > 0) {
                pmIgst = pmEntry.gstPercent.setScale(2, RoundingMode.HALF_UP)
            } else {
                pmCgst = (pmEntry.gstPercent / 2.0G).setScale(2, RoundingMode.HALF_UP)
                pmSgst = (pmEntry.gstPercent - pmCgst).setScale(2, RoundingMode.HALF_UP)
            }
        } else if (srm?.gstMapping?.gstPercent != null && srm.gstMapping.gstPercent > 0) {
            BigDecimal c = (srm.gstMapping.cgstPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
            BigDecimal s = (srm.gstMapping.sgstPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
            if ((c + s) > 0) {
                pmCgst = c
                pmSgst = s
            } else {
                pmIgst = srm.gstMapping.gstPercent.setScale(2, RoundingMode.HALF_UP)
            }
        }

        boolean hasSavedTaxPct = (rj.sgstPercent != null && rj.sgstPercent > 0) ||
            (rj.igstPercent != null && rj.igstPercent > 0) ||
            (rj.cgstPercent != null && rj.cgstPercent > 0)

        BigDecimal sgst = 0.00G
        BigDecimal igst = 0.00G
        BigDecimal cgst = 0.00G
        boolean gstApplied

        if (rj.routingConfigured == true) {
            gstApplied = (rj.gstApplied == true)
            if (gstApplied && !hasSavedTaxPct && (pmSgst + pmIgst + pmCgst) > 0) {
                sgst = pmSgst
                igst = pmIgst
                cgst = pmCgst
            } else {
                sgst = (rj.sgstPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
                igst = (rj.igstPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
                cgst = (rj.cgstPercent ?: 0.00G).setScale(2, RoundingMode.HALF_UP)
            }
        } else {
            sgst = pmSgst
            igst = pmIgst
            cgst = pmCgst
            gstApplied = ((sgst + igst + cgst) > 0) || (rj.gstApplied == true)
        }

        return [
            id: rj.id?.toString(),
            label: rj.label ?: '',
            bizId: rj.businessType?.id ? rj.businessType.id.toString() : '',
            bizLabel: rj.businessType?.label ?: '',
            routingType: (rj.routingType ?: 'INSOURCE').toUpperCase(),
            partnerName: rj.partnerName ?: '',
            serviceRate: svcRate.setScale(2, RoundingMode.HALF_UP),
            partyRate: partyRate.setScale(2, RoundingMode.HALF_UP),
            gstApplied: gstApplied,
            sgstPercent: sgst,
            igstPercent: igst,
            cgstPercent: cgst,
            pmSgst: pmSgst,
            pmIgst: pmIgst,
            pmCgst: pmCgst,
            mappedParties: mappedParties ?: []
        ]
    }

    @Transactional
    def saveRouting() {
        User user = resolveCurrentUser()
        if (!user) return

        Map result = businessTypeService.updateJobRouting(params.long('jobId'), params)
        JobNameConfig jobCfg = result.jobName as JobNameConfig
        if (result.success) {
            new AuditLog(
                user: user,
                action: 'JOB_ROUTING_UPDATED',
                entityName: 'JobNameConfig',
                entityId: jobCfg?.id,
                details: "User [${user.username}] ${result.message}"
            ).save(flush: true)
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        Map redir = [section: params.section ?: 'job', tab: 'master']
        if (jobCfg?.businessType?.id) redir.bizId = jobCfg.businessType.id
        else if (params.long('businessTypeId')) redir.bizId = params.long('businessTypeId')
        if (jobCfg?.id) redir.jobId = jobCfg.id
        redirect(action: 'index', params: redir)
    }

    @Transactional
    def save() {
        User user = resolveCurrentUser()
        if (!user) return

        Long editId = params.long('id')
        String masterType = params.masterType?.toString()?.trim()?.toUpperCase()
        if (editId && masterType == 'JOB_NAME') {
            Map convResult = businessTypeService.convertBusinessTypeToJobName(editId, params)
            if (convResult.success) {
                JobNameConfig jn = convResult.jobName as JobNameConfig
                new AuditLog(
                    user: user,
                    action: 'BUSINESS_TYPE_CONVERTED_TO_JOB',
                    entityName: 'JobNameConfig',
                    entityId: jn?.id,
                    details: "User [${user.username}] ${convResult.message}"
                ).save(flush: true)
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
            new AuditLog(
                user: user,
                action: editId ? 'BUSINESS_TYPE_UPDATED' : 'BUSINESS_TYPE_CONFIGURED',
                entityName: 'BusinessTypeConfig',
                entityId: cfg?.id,
                details: "User [${user.username}] ${editId ? 'updated' : 'added'} business type [${cfg?.code}] (${cfg?.label})."
            ).save(flush: true)
            flash.message = result.message
            redirect(action: 'index', params: [bizId: cfg?.id])
        } else {
            flash.error = result.message
            redirect(action: 'index', params: editId ? [bizId: editId] : [:])
        }
    }

    @Transactional
    def delete(Long id) {
        User user = resolveCurrentUser()
        if (!user) return

        Map result = businessTypeService.removeBusinessType(id)
        if (result.success) {
            new AuditLog(
                user: user,
                action: 'BUSINESS_TYPE_REMOVED',
                entityName: 'BusinessTypeConfig',
                entityId: id,
                details: "User [${user.username}] removed business type id [${id}]. ${result.message}"
            ).save(flush: true)
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        redirect(action: 'index')
    }

    @Transactional
    def saveJobName() {
        User user = resolveCurrentUser()
        if (!user) return

        Long editId = params.long('id')
        Map result = editId ? businessTypeService.updateJobName(editId, params) : businessTypeService.addJobName(params)
        if (result.success) {
            JobNameConfig jn = result.jobName as JobNameConfig
            BusinessTypeConfig bt = result.businessType as BusinessTypeConfig
            new AuditLog(
                user: user,
                action: editId ? 'JOB_NAME_UPDATED' : 'JOB_NAME_CONFIGURED',
                entityName: 'JobNameConfig',
                entityId: jn?.id,
                details: "User [${user.username}] ${editId ? 'updated' : 'added'} job name [${jn?.label}] under [${bt?.label}]."
            ).save(flush: true)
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
        User user = resolveCurrentUser()
        if (!user) return

        Map result = businessTypeService.removeJobName(id)
        if (result.success) {
            new AuditLog(
                user: user,
                action: 'JOB_NAME_REMOVED',
                entityName: 'JobNameConfig',
                entityId: id,
                details: "User [${user.username}] removed job name id [${id}]. ${result.message}"
            ).save(flush: true)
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
        User user = resolveCurrentUser()
        if (!user) return

        Long editId = params.long('id')
        Map result = editId ? businessTypeService.updateJobField(editId, params) : businessTypeService.addJobField(params)
        if (result.success) {
            JobFieldConfig jf = result.field as JobFieldConfig
            new AuditLog(
                user: user,
                action: editId ? 'JOB_FIELD_UPDATED' : 'JOB_FIELD_CONFIGURED',
                entityName: 'JobFieldConfig',
                entityId: jf?.id,
                details: "User [${user.username}] ${editId ? 'updated' : 'added'} input field [${jf?.fieldLabel}] (${jf?.fieldType})."
            ).save(flush: true)
            flash.message = result.message
            redirect(action: 'index', params: [bizId: result.businessTypeId, jobId: result.jobNameId])
        } else {
            flash.error = result.message
            redirect(action: 'index', params: [bizId: params.businessTypeId, jobId: params.jobNameId])
        }
    }

    @Transactional
    def deleteField(Long id) {
        User user = resolveCurrentUser()
        if (!user) return

        Map result = businessTypeService.removeJobField(id)
        if (result.success) {
            new AuditLog(
                user: user,
                action: 'JOB_FIELD_REMOVED',
                entityName: 'JobFieldConfig',
                entityId: id,
                details: "User [${user.username}] removed input field id [${id}]. ${result.message}"
            ).save(flush: true)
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
        User user = resolveCurrentUser()
        if (!user) return

        PartyDetail party = params.id ? PartyDetail.get(params.long('id')) : new PartyDetail()
        if (!party) {
            flash.error = 'Party not found.'
            redirect(action: 'index', params: [tab: 'party'])
            return
        }

        party.partyName = params.partyName?.toString()?.trim()
        party.contactPerson = params.contactPerson?.toString()?.trim() ?: null
        party.mobileNumber = params.mobileNumber?.toString()?.trim()
        party.email = params.email?.toString()?.trim() ?: null
        party.address = params.address?.toString()?.trim() ?: null
        party.gstin = params.gstin?.toString()?.trim()?.toUpperCase() ?: null
        party.notes = params.notes?.toString()?.trim() ?: null
        party.active = params.active == null ? true : params.boolean('active')

        if (party.save(flush: true)) {
            flash.message = "Party '${party.partyName}' saved."
        } else {
            flash.error = party.errors.allErrors.collect { it.defaultMessage ?: it.code }.join(', ')
        }
        redirect(action: 'index', params: [tab: 'party', section: 'party'])
    }

    @Transactional
    def deleteParty(Long id) {
        User user = resolveCurrentUser()
        if (!user) return

        PartyDetail party = id ? PartyDetail.get(id) : null
        if (party) {
            String name = party.partyName
            party.delete(flush: true)
            flash.message = "Party '${name}' deleted."
        } else {
            flash.error = 'Party not found.'
        }
        redirect(action: 'index', params: [tab: 'party', section: 'party'])
    }

    @Transactional
    def savePartyMapping() {
        User user = resolveCurrentUser()
        if (!user) return

        JobNameConfig jobCfg = params.long('jobId') ? JobNameConfig.get(params.long('jobId')) : null
        if (!jobCfg) {
            flash.error = 'Job not found.'
            redirect(action: 'index', params: [section: 'party', tab: 'party'])
            return
        }

        PartyJobMapping.where { jobNameConfig == jobCfg }.deleteAll()
        List<Long> partyIds = params.list('partyIds').findAll { it }.collect { it.toLong() }
        List<String> mappedNames = []
        partyIds.each { Long pid ->
            PartyDetail pt = PartyDetail.get(pid)
            if (pt) {
                new PartyJobMapping(party: pt, jobNameConfig: jobCfg).save(flush: true)
                mappedNames << pt.partyName
            }
        }

        jobCfg.partnerName = mappedNames ? mappedNames.join(', ') : null
        if (mappedNames) {
            jobCfg.routingType = 'OUTSOURCE'
        }
        jobCfg.save(flush: true)
        flash.message = mappedNames ? "Mapped '${jobCfg.label}' to ${mappedNames.join(', ')}." : "Unmapped '${jobCfg.label}'."
        redirect(action: 'index', params: [section: 'party', tab: params.returnTab ?: 'party'])
    }

    @Transactional
    def savePartyMappingBatch() {
        User user = resolveCurrentUser()
        if (!user) return

        PartyDetail pt = params.long('partyId') ? PartyDetail.get(params.long('partyId')) : null
        if (!pt) {
            flash.error = 'Please select a party.'
            redirect(action: 'index', params: [section: 'party', tab: 'party'])
            return
        }

        String mode = params.mode?.toString()?.toLowerCase() ?: 'new'
        List<Long> jobIds = params.list('jobIds').findAll { it }.collect { it.toLong() }
        Set<Long> affectedJobIds = new LinkedHashSet<>(jobIds)

        if (mode == 'exist') {
            PartyJobMapping.findAllByParty(pt).each {
                if (it.jobNameConfig?.id) affectedJobIds.add(it.jobNameConfig.id)
            }
            PartyJobMapping.where { party == pt }.deleteAll()
        }

        jobIds.each { Long jid ->
            JobNameConfig jcfg = JobNameConfig.get(jid)
            if (jcfg && !PartyJobMapping.findByPartyAndJobNameConfig(pt, jcfg)) {
                new PartyJobMapping(party: pt, jobNameConfig: jcfg).save(flush: true)
            }
        }

        affectedJobIds.each { Long jid ->
            JobNameConfig jcfg = JobNameConfig.get(jid)
            if (jcfg) {
                List<String> names = PartyJobMapping.findAllByJobNameConfig(jcfg)*.party*.partyName
                jcfg.partnerName = names ? names.join(', ') : null
                if (names) jcfg.routingType = 'OUTSOURCE'
                jcfg.save(flush: true)
            }
        }

        flash.message = "Saved party mapping for '${pt.partyName}'."
        redirect(action: 'index', params: [section: 'party', tab: 'party'])
    }

    @Transactional
    def savePartyRouter() {
        User user = resolveCurrentUser()
        if (!user) return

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
    def savePriceMaster() {
        User user = resolveCurrentUser()
        if (!user) return

        Long jobId = params.long('jobNameConfigId')
        JobNameConfig jobCfg = jobId ? JobNameConfig.get(jobId) : null
        if (!jobCfg) {
            flash.error = 'Please select a valid Job Name.'
            redirect(action: 'index', params: [tab: 'price'])
            return
        }

        PriceMaster pm = params.id ? PriceMaster.get(params.long('id')) : (PriceMaster.findByJobNameConfig(jobCfg) ?: new PriceMaster())
        pm.jobNameConfig = jobCfg

        BigDecimal fixRate = params.fixRate ? new BigDecimal(params.fixRate.toString()) : 0.00G
        BigDecimal gstPct = params.gstPercent ? new BigDecimal(params.gstPercent.toString()) : 0.00G
        String taxType = params.taxType?.toString()?.toUpperCase() ?: 'CGST_SGST'

        BigDecimal gstVal = (fixRate * gstPct / 100.0G).setScale(2, java.math.RoundingMode.HALF_UP)
        BigDecimal cgstVal = 0.00G
        BigDecimal sgstVal = 0.00G
        BigDecimal igstVal = 0.00G

        if (taxType == 'IGST') {
            igstVal = gstVal
        } else {
            cgstVal = (gstVal / 2.0G).setScale(2, java.math.RoundingMode.HALF_UP)
            sgstVal = gstVal - cgstVal
        }
        BigDecimal grandTotal = (fixRate + gstVal).setScale(2, java.math.RoundingMode.HALF_UP)

        pm.fixRate = fixRate.setScale(2, java.math.RoundingMode.HALF_UP)
        pm.gstPercent = gstPct.setScale(2, java.math.RoundingMode.HALF_UP)
        pm.gstValue = gstVal
        pm.cgst = cgstVal
        pm.sgst = sgstVal
        pm.igst = igstVal
        pm.grandTotal = grandTotal
        pm.active = params.active == null ? true : params.boolean('active')

        if (pm.save(flush: true)) {
            flash.message = "Price Master saved for '${jobCfg.label}'."
        } else {
            flash.error = pm.errors.allErrors.collect { it.defaultMessage ?: it.code }.join(', ')
        }
        redirect(action: 'index', params: [tab: 'price'])
    }

    @Transactional
    def deletePriceMaster(Long id) {
        User user = resolveCurrentUser()
        if (!user) return

        PriceMaster pm = id ? PriceMaster.get(id) : null
        if (pm) {
            pm.delete(flush: true)
            flash.message = 'Price Master entry deleted.'
        } else {
            flash.error = 'Price Master entry not found.'
        }
        redirect(action: 'index', params: [tab: 'price'])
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
}
