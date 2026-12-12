package com.esevai

import grails.gorm.transactions.Transactional
import org.hibernate.FetchMode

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

    def index(Long bizId, Long jobId, String tab) {
        User user = resolveCurrentUser()
        if (!user) return

        businessTypeService.ensureSeeded()
        boolean isAdmin = user.isAdmin()
        List<BusinessTypeConfig> businessTypes = businessTypeService.listActiveConfigs()
        BusinessTypeConfig selectedBiz = (bizId ? businessTypes.find { it.id == bizId } : null) ?: (businessTypes ? businessTypes[0] : null)
        List<JobNameConfig> jobNames = selectedBiz ? businessTypeService.listJobNamesForBusinessType(selectedBiz.id) : []
        JobNameConfig selectedJob = (jobId ? jobNames.find { it.id == jobId } : null) ?: (jobNames ? jobNames[0] : null)
        List<JobFieldConfig> jobFields = selectedJob ? businessTypeService.listFieldsForJobName(selectedJob.id) : []
        List<JobNameConfig> unmappedJobs = businessTypeService.listUnmappedJobNames()
        List<JobNameConfig> mappedJobs = businessTypeService.listMappedJobNames()
        List<JobNameConfig> routingJobs = businessTypeService.listAllActiveJobNames()
        String activeTab = ['master', 'mapping', 'routing'].contains(tab) ? tab : 'master'

        render(view: 'index', model: [
            user: user,
            shop: user.shop,
            isAdmin: isAdmin,
            roleTitle: isAdmin ? 'Administrator' : (user.isShopOwner() ? 'Agent / E-Sevai Shop Owner' : (user.shop ? 'Shop Staff / Employee' : 'Customer')),
            activeTab: activeTab,
            businessTypes: businessTypes,
            selectedBiz: selectedBiz,
            jobNames: jobNames,
            selectedJob: selectedJob,
            jobFields: jobFields,
            unmappedJobs: unmappedJobs,
            mappedJobs: mappedJobs,
            routingJobs: routingJobs,
            jobNameCounts: businessTypeService.getJobNameCountsByBusinessType(),
            fieldCounts: selectedBiz ? businessTypeService.getFieldCountsByJobName(selectedBiz.id) : [:],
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
            Map redir = [tab: result.suggestTab ?: 'master']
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
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        redirect(action: 'index', params: [tab: 'mapping', mapFilter: 'existing'])
    }

    @Transactional
    def saveRouting() {
        User user = resolveCurrentUser()
        if (!user) return

        Map result = businessTypeService.updateJobRouting(params.long('jobId'), params)
        if (result.success) {
            flash.message = result.message
        } else {
            flash.error = result.message
        }
        redirect(action: 'index', params: [tab: 'routing', routeFilter: params.routeFilter ?: 'all'])
    }

    @Transactional
    def save() {
        User user = resolveCurrentUser()
        if (!user) return

        Long editId = params.long('id')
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
