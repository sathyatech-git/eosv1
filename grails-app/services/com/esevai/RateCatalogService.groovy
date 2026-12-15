package com.esevai

import grails.gorm.transactions.Transactional

import java.math.RoundingMode

@Transactional
class RateCatalogService {

    void ensureCatalogSeeded() {
        syncApprovedShopsToThirdParties()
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

        Map<String, Map> businessTypesMeta = BusinessTypeConfig.findAllByActive(true, [sort: 'displayOrder', order: 'asc']).collectEntries { BusinessTypeConfig cfg ->
            [(cfg.code): [
                label: cfg.label,
                icon: cfg.icon ?: 'bi-briefcase-fill',
                requiresCustomer: cfg.requiresCustomer == true,
                usesQuantity: cfg.usesQuantity == true
            ]]
        }

        return [
            businessTypes: businessTypesMeta,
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

}
}
