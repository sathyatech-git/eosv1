package com.esevai

import grails.gorm.transactions.Transactional

import java.math.RoundingMode

@Transactional
class RateCatalogService {

    static final Map<String, Map> BUSINESS_META = [
        E_SEVAI: [
            label: 'E-Sevai Service',
            icon: 'bi-building-check',
            requiresCustomer: true,
            usesQuantity: false
        ],
        XEROX_PRINT: [
            label: 'Xerox & Print',
            icon: 'bi-printer-fill',
            requiresCustomer: false,
            usesQuantity: true
        ],
        SCAN_DTP: [
            label: 'Scan, DTP & Lamination',
            icon: 'bi-upc-scan',
            requiresCustomer: false,
            usesQuantity: true
        ],
        ONLINE_APPLICATION: [
            label: 'Online Form & Billing',
            icon: 'bi-globe2',
            requiresCustomer: false,
            usesQuantity: false
        ]
    ]

    void ensureCatalogSeeded() {
        GstMapping gst0 = upsertGst('GST_0', 'Exempt / Govt Fee (0% GST)', '9991', 0.00)
        GstMapping gst5 = upsertGst('GST_5', 'Essential Service (5% GST)', '9983', 5.00)
        GstMapping gst12 = upsertGst('GST_12', 'Print & Copy (12% GST)', '4911', 12.00)
        GstMapping gst18 = upsertGst('GST_18', 'Service Standard (18% GST)', '998399', 18.00)

        ThirdParty tpOwnerCenter = upsertThirdParty('TP_ESEVAI_CENTER', 'Authorized E-Sevai Owner Center', 'ESEVAI_OWNER', null, 1, true)
        ThirdParty tpTnega = upsertThirdParty('TP_TNEGA', 'TNeGA E-Sevai Portal', 'GOVT_PORTAL', null, 2, true)
        ThirdParty tpCsc = upsertThirdParty('TP_CSC', 'CSC Digital Seva', 'AGENCY', null, 3, true)
        ThirdParty tpNsdl = upsertThirdParty('TP_NSDL', 'NSDL / Protean Agency', 'AGENCY', null, 4, true)
        ThirdParty tpUidai = upsertThirdParty('TP_UIDAI', 'UIDAI Aadhaar Seva', 'GOVT_PORTAL', null, 5, true)
        ThirdParty tpXerox = upsertThirdParty('TP_XEROX_DESK', 'In-House Print & Xerox Counter', 'PRINT_VENDOR', null, 6, true)

        syncApprovedShopsToThirdParties()

        // Default rate mappings per (businessType, serviceName) when thirdParty == null
        List<Map> defaultRates = [
            // E_SEVAI
            [biz: 'E_SEVAI', name: 'Community Certificate', price: 60.00, sc: 30.00, gst: gst18, qty: false],
            [biz: 'E_SEVAI', name: 'Income Certificate', price: 60.00, sc: 30.00, gst: gst18, qty: false],
            [biz: 'E_SEVAI', name: 'Nativity Certificate', price: 60.00, sc: 30.00, gst: gst18, qty: false],
            [biz: 'E_SEVAI', name: 'First Graduate Certificate', price: 60.00, sc: 40.00, gst: gst18, qty: false],
            [biz: 'E_SEVAI', name: 'Residence Certificate', price: 60.00, sc: 30.00, gst: gst18, qty: false],
            [biz: 'E_SEVAI', name: 'OBC / Caste Certificate', price: 60.00, sc: 35.00, gst: gst18, qty: false],
            [biz: 'E_SEVAI', name: 'Patta / Chitta Extract', price: 60.00, sc: 40.00, gst: gst18, qty: false],
            [biz: 'E_SEVAI', name: 'Aadhaar Address Update', price: 50.00, sc: 30.00, gst: gst18, qty: false],
            [biz: 'E_SEVAI', name: 'PAN Card Application', price: 107.00, sc: 45.00, gst: gst18, qty: false],
            [biz: 'E_SEVAI', name: 'Smart Ration Card Service', price: 60.00, sc: 35.00, gst: gst18, qty: false],
            [biz: 'E_SEVAI', name: 'Voter ID Registration', price: 50.00, sc: 25.00, gst: gst5, qty: false],
            [biz: 'E_SEVAI', name: 'Birth / Death Certificate', price: 60.00, sc: 30.00, gst: gst0, qty: false],
            [biz: 'E_SEVAI', name: 'Other E-Sevai Service', price: 60.00, sc: 30.00, gst: gst18, qty: false],

            // XEROX_PRINT
            [biz: 'XEROX_PRINT', name: 'Black & White Xerox', price: 2.00, sc: 0.00, gst: gst12, qty: true],
            [biz: 'XEROX_PRINT', name: 'Color Xerox', price: 10.00, sc: 2.00, gst: gst12, qty: true],
            [biz: 'XEROX_PRINT', name: 'Laser Printout (B&W)', price: 5.00, sc: 1.00, gst: gst12, qty: true],
            [biz: 'XEROX_PRINT', name: 'Color Printout', price: 15.00, sc: 3.00, gst: gst12, qty: true],
            [biz: 'XEROX_PRINT', name: 'Passport Photo Print', price: 40.00, sc: 10.00, gst: gst12, qty: true],
            [biz: 'XEROX_PRINT', name: 'Other Print / Copy', price: 5.00, sc: 1.00, gst: gst12, qty: true],

            // SCAN_DTP
            [biz: 'SCAN_DTP', name: 'Document Scanning (PDF)', price: 15.00, sc: 5.00, gst: gst18, qty: true],
            [biz: 'SCAN_DTP', name: 'Resume / DTP Typing', price: 40.00, sc: 15.00, gst: gst18, qty: true],
            [biz: 'SCAN_DTP', name: 'Lamination (A4 / ID Card)', price: 30.00, sc: 5.00, gst: gst12, qty: true],
            [biz: 'SCAN_DTP', name: 'Spiral Binding', price: 40.00, sc: 10.00, gst: gst12, qty: true],
            [biz: 'SCAN_DTP', name: 'Other DTP / Scan Work', price: 20.00, sc: 5.00, gst: gst18, qty: true],

            // ONLINE_APPLICATION
            [biz: 'ONLINE_APPLICATION', name: 'EB / Utility Bill Payment', price: 0.00, sc: 20.00, gst: gst18, qty: false],
            [biz: 'ONLINE_APPLICATION', name: 'Exam / College Application', price: 100.00, sc: 50.00, gst: gst18, qty: false],
            [biz: 'ONLINE_APPLICATION', name: 'Ticket Booking (Train / Bus)', price: 50.00, sc: 30.00, gst: gst18, qty: false],
            [biz: 'ONLINE_APPLICATION', name: 'Scholarship Online Apply', price: 60.00, sc: 40.00, gst: gst5, qty: false],
            [biz: 'ONLINE_APPLICATION', name: 'FASTag / Recharge Service', price: 0.00, sc: 15.00, gst: gst18, qty: false],
            [biz: 'ONLINE_APPLICATION', name: 'Other Online Portal Work', price: 50.00, sc: 30.00, gst: gst18, qty: false]
        ]

        defaultRates.each { Map r ->
            upsertRate(r.biz as String, r.name as String, null, r.price as BigDecimal, r.sc as BigDecimal, r.gst as GstMapping, r.qty as Boolean)
        }

        // 3rd-party specific mapped price / service charge / GST overrides
        upsertRate('E_SEVAI', 'Community Certificate', tpTnega, 60.00, 20.00, gst0, false)
        upsertRate('E_SEVAI', 'Community Certificate', tpCsc, 60.00, 35.00, gst18, false)
        upsertRate('E_SEVAI', 'Income Certificate', tpTnega, 60.00, 20.00, gst0, false)
        upsertRate('E_SEVAI', 'Income Certificate', tpCsc, 60.00, 35.00, gst18, false)
        upsertRate('E_SEVAI', 'PAN Card Application', tpNsdl, 107.00, 50.00, gst18, false)
        upsertRate('E_SEVAI', 'PAN Card Application', tpCsc, 107.00, 40.00, gst18, false)
        upsertRate('E_SEVAI', 'PAN Card Application', tpOwnerCenter, 107.00, 45.00, gst18, false)
        upsertRate('E_SEVAI', 'Aadhaar Address Update', tpUidai, 50.00, 25.00, gst0, false)
        upsertRate('XEROX_PRINT', 'Black & White Xerox', tpXerox, 2.00, 0.00, gst12, true)
        upsertRate('XEROX_PRINT', 'Black & White Xerox', tpOwnerCenter, 2.50, 2.00, gst12, true)
        upsertRate('XEROX_PRINT', 'Color Xerox', tpXerox, 10.00, 0.00, gst12, true)
        upsertRate('ONLINE_APPLICATION', 'EB / Utility Bill Payment', tpCsc, 0.00, 15.00, gst18, false)
    }

    void syncApprovedShopsToThirdParties() {
        List<ESevaiShop> shops = ESevaiShop.list()
        shops.each { ESevaiShop shop ->
            String code = "SHOP_${shop.shopCode}".take(60)
            boolean isActive = (shop.approvalStatus == 'APPROVED')
            upsertThirdParty(code, "${shop.shopName} (${shop.ownerName})", 'ESEVAI_OWNER', shop, 1, isActive)
        }
    }

    void unlinkShop(ESevaiShop shop) {
        if (!shop) return
        List<ThirdParty> linked = ThirdParty.findAllByLinkedShop(shop)
        linked.each { ThirdParty tp ->
            tp.linkedShop = null
            tp.active = false
            tp.save(flush: true)
        }
    }

    List<ThirdParty> listPrioritizedThirdParties() {
        ensureCatalogSeeded()
        return ThirdParty.findAllByActive(true, [sort: 'priorityOrder', order: 'asc'])
    }

    ServiceRateMapping resolveRateMapping(String businessType, String serviceName, ThirdParty thirdParty) {
        ensureCatalogSeeded()
        if (thirdParty) {
            ServiceRateMapping exact = ServiceRateMapping.findByBusinessTypeAndServiceNameAndThirdPartyAndActive(
                businessType, serviceName, thirdParty, true
            )
            if (exact) return exact
        }
        return ServiceRateMapping.findByBusinessTypeAndServiceNameAndThirdPartyIsNullAndActive(
            businessType, serviceName, true
        )
    }

    Map calculateBilling(ServiceRateMapping rate, Integer rawQuantity, BigDecimal rawDiscount) {
        boolean usesQty = rate?.usesQuantity ?: false
        int qty = usesQty ? Math.max(1, rawQuantity ?: 1) : 1
        BigDecimal unitPrice = (rate?.basePrice ?: 0.00).setScale(2, RoundingMode.HALF_UP)
        BigDecimal price = (unitPrice * qty).setScale(2, RoundingMode.HALF_UP)
        BigDecimal serviceCharge = (rate?.serviceCharge ?: 0.00).setScale(2, RoundingMode.HALF_UP)
        BigDecimal totalAmount = (price + serviceCharge).setScale(2, RoundingMode.HALF_UP)

        BigDecimal discount = rawDiscount != null ? rawDiscount.setScale(2, RoundingMode.HALF_UP) : 0.00
        if (discount < 0.00) discount = 0.00
        if (discount > totalAmount) discount = totalAmount

        BigDecimal taxableAmount = (totalAmount - discount).setScale(2, RoundingMode.HALF_UP)
        BigDecimal gstPercent = (rate?.gstMapping?.gstPercent ?: 0.00).setScale(2, RoundingMode.HALF_UP)
        String gstLabel = rate?.gstMapping?.name ?: '0% GST'
        BigDecimal gstAmount = ((taxableAmount * gstPercent) / new BigDecimal('100.00')).setScale(2, RoundingMode.HALF_UP)
        BigDecimal grandTotal = (taxableAmount + gstAmount).setScale(2, RoundingMode.HALF_UP)

        return [
            quantity: qty,
            unitPrice: unitPrice,
            price: price,
            serviceCharge: serviceCharge,
            totalAmount: totalAmount,
            discountAmount: discount,
            taxableAmount: taxableAmount,
            gstRate: gstPercent,
            gstLabel: gstLabel,
            gstAmount: gstAmount,
            grandTotal: grandTotal
        ]
    }

    Map buildCatalogPayload(List<ThirdParty> parties) {
        List<ServiceRateMapping> activeMappings = ServiceRateMapping.findAllByActive(true)
        Map<String, List<Map>> servicesByBiz = [:].withDefault { [] }
        Map<String, Map> rateLookup = [:]

        activeMappings.each { ServiceRateMapping m ->
            if (!m.thirdParty) {
                servicesByBiz[m.businessType] << [
                    name: m.serviceName,
                    usesQuantity: m.usesQuantity
                ]
            }
            String key = "${m.businessType}|${m.serviceName}|${m.thirdParty?.id ?: 'DEFAULT'}"
            rateLookup[key] = [
                basePrice: (m.basePrice ?: 0.00).setScale(2, RoundingMode.HALF_UP),
                serviceCharge: (m.serviceCharge ?: 0.00).setScale(2, RoundingMode.HALF_UP),
                gstPercent: (m.gstMapping?.gstPercent ?: 0.00).setScale(2, RoundingMode.HALF_UP),
                gstName: m.gstMapping?.name ?: '0% GST',
                sacHsn: m.gstMapping?.sacHsnCode ?: '',
                usesQuantity: m.usesQuantity
            ]
        }

        List<Map> thirdPartyList = parties.collect { ThirdParty tp ->
            [
                id: tp.id,
                name: tp.name,
                partyType: tp.partyType,
                partyLabel: formatPartyType(tp.partyType),
                linkedShopId: tp.linkedShop?.id,
                priorityOrder: tp.priorityOrder
            ]
        }

        return [
            businessTypes: BUSINESS_META,
            thirdParties: thirdPartyList,
            servicesByBusiness: servicesByBiz,
            rates: rateLookup
        ]
    }

    static String formatPartyType(String partyType) {
        switch (partyType) {
            case 'ESEVAI_OWNER': return 'E-Sevai Owner'
            case 'GOVT_PORTAL': return 'Govt Portal'
            case 'AGENCY': return '3rd Party Agency'
            case 'PRINT_VENDOR': return 'Print / Counter'
            default: return 'Partner'
        }
    }

    private GstMapping upsertGst(String code, String name, String sacHsnCode, BigDecimal pct) {
        GstMapping gst = GstMapping.findByCode(code)
        if (!gst) {
            BigDecimal half = (pct / 2.00).setScale(2, RoundingMode.HALF_UP)
            gst = new GstMapping(
                code: code,
                name: name,
                sacHsnCode: sacHsnCode,
                gstPercent: pct,
                cgstPercent: half,
                sgstPercent: half,
                active: true
            ).save(flush: true, failOnError: true)
        }
        return gst
    }

    private ThirdParty upsertThirdParty(String code, String name, String partyType, ESevaiShop shop, int priority, boolean active) {
        ThirdParty tp = shop ? ThirdParty.findByLinkedShop(shop) : ThirdParty.findByCode(code)
        if (!tp) tp = ThirdParty.findByCode(code)
        if (!tp) {
            tp = new ThirdParty(
                code: code,
                name: name,
                partyType: partyType,
                linkedShop: shop,
                priorityOrder: priority,
                active: active
            ).save(flush: true, failOnError: true)
        } else {
            boolean dirty = false
            if (tp.name != name) { tp.name = name; dirty = true }
            if (tp.active != active) { tp.active = active; dirty = true }
            if (tp.priorityOrder != priority) { tp.priorityOrder = priority; dirty = true }
            if (dirty) tp.save(flush: true, failOnError: true)
        }
        return tp
    }

    private void upsertRate(String bizType, String serviceName, ThirdParty tp, BigDecimal basePrice, BigDecimal serviceCharge, GstMapping gst, Boolean usesQty) {
        ServiceRateMapping existing = tp
            ? ServiceRateMapping.findByBusinessTypeAndServiceNameAndThirdParty(bizType, serviceName, tp)
            : ServiceRateMapping.findByBusinessTypeAndServiceNameAndThirdPartyIsNull(bizType, serviceName)
        if (!existing) {
            new ServiceRateMapping(
                businessType: bizType,
                serviceName: serviceName,
                thirdParty: tp,
                basePrice: basePrice,
                serviceCharge: serviceCharge,
                gstMapping: gst,
                usesQuantity: usesQty,
                active: true
            ).save(flush: true, failOnError: true)
        }
    }
}
