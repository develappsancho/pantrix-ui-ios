import Foundation
import PantrixFoundation
import Testing

@testable import PantrixAnalytics

/// What the plan makes of the screen's events: a planned one by its name with only the values it keeps, any other the
/// generic one with Pantrix's own values alone, and an app's key only where the plan says it is no personal data.
struct TrackingPlanTests {
    private let plan = TrackingPlan.checkout
    private let now = Date(timeIntervalSince1970: 1_792_832_400)

    @Test func `a planned event goes by the plan's name with only the values it keeps`() {
        let pay = PantrixUIEvent(
            component: "Button",
            action: "click",
            testTag: "Checkout.Button_pay",
            screen: "Checkout",
            props: ["variant": "Solid"]
        )
        let paid = ProductEvent(name: "checkout_pay_tapped", properties: ["variant": "Solid"], at: now)
        #expect(plan.productEvent(of: pay, at: now) == paid)
        let more = PantrixUIEvent(
            component: "IconButton",
            action: "click",
            testTag: "Checkout.IconButton_more",
            screen: "Checkout",
            props: ["variant": "text"]
        )
        let increased = ProductEvent(name: "quantity_increased", properties: [:], at: now)
        #expect(plan.productEvent(of: more, at: now) == increased)
    }

    /// The shipping method goes with its event by its segment's key: the plan says it is no personal data.
    @Test func `an app's key goes only where the plan says it is no personal data`() {
        let chosen = PantrixUIEvent(
            component: "SegmentButton",
            action: "select",
            testTag: "Checkout.SegmentButton_shipping",
            screen: "Checkout",
            props: ["segment": "express"]
        )
        #expect(plan.productEvent(of: chosen, at: now).properties == ["segment": "express"])
        let row = PantrixUIEvent(
            component: "DataTable",
            action: "open",
            testTag: "Orders.DataTable_people",
            screen: "Orders",
            props: ["row": "ada"]
        )
        #expect(
            plan.productEvent(of: row, at: now).properties == [
                "ui_component": "DataTable",
                "ui_action": "open",
                "ui_screen": "Orders",
                "ui_tag": "Orders.DataTable_people"
            ],
            "a table's row went out with no word of the plan's"
        )
    }

    @Test func `any other event is the generic one with Pantrix's own values alone`() {
        let toggle = PantrixUIEvent(
            component: "MultiSelect",
            action: "toggle",
            testTag: "Checkout.MultiSelect_extras",
            screen: "Checkout",
            props: ["option": "gift_wrap", "selected": "true"]
        )
        let properties = [
            "ui_component": "MultiSelect",
            "ui_action": "toggle",
            "ui_screen": "Checkout",
            "ui_tag": "Checkout.MultiSelect_extras",
            "selected": "true"
        ]
        #expect(
            plan.productEvent(of: toggle, at: now)
                == ProductEvent(name: TrackingPlan.genericName, properties: properties, at: now)
        )
    }

    /// A component without a `tagKey` has no tag: it is no planned event, and the generic one tells of no tag.
    @Test func `a component without a key is told by no plan and by no tag`() {
        let unkeyed = PantrixUIEvent(
            component: "Button",
            action: "click",
            screen: "Checkout",
            props: ["variant": "Solid"]
        )
        let properties = [
            "ui_component": "Button", "ui_action": "click", "ui_screen": "Checkout", "variant": "Solid"
        ]
        #expect(
            plan.productEvent(of: unkeyed, at: now)
                == ProductEvent(name: TrackingPlan.genericName, properties: properties, at: now)
        )
    }

    @Test func `a plan refuses an app's key kept as Pantrix's own, and two events told by one tag and action`() {
        let row = PlannedEvent(tag: "Orders.DataTable_people", action: "open", name: "row_opened", keep: ["row"])
        #expect(TrackingPlan.flaws(in: [row]).count == 1)
        let twice = ["pay", "pay_again"].map { PlannedEvent(tag: "Checkout.Button_pay", action: "click", name: $0) }
        #expect(TrackingPlan.flaws(in: twice) == ["pay and pay_again are told by one tag and action"])
        let apart = [
            PlannedEvent(tag: "Orders.DataTable_people", action: "open", name: "opened", notPersonal: ["row"]),
            PlannedEvent(tag: "Orders.DataTable_people", action: "sort", name: "sorted", keep: ["direction"])
        ]
        #expect(TrackingPlan.flaws(in: apart).isEmpty)
    }
}
