import Foundation
import Capacitor
import WidgetKit

/// Передає дані стріку віджету через спільне сховище App Group.
@objc(WidgetBridgePlugin)
public class WidgetBridgePlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "WidgetBridgePlugin"
    public let jsName = "WidgetBridge"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "reload", returnType: CAPPluginReturnPromise)
    ]

    static let group = "group.ua.astrodwarf.mohomova"

    @objc func reload(_ call: CAPPluginCall) {
        if let data = call.getString("data"), let defaults = UserDefaults(suiteName: WidgetBridgePlugin.group) {
            defaults.set(data, forKey: "widget")
        }
        WidgetCenter.shared.reloadAllTimelines()
        call.resolve()
    }
}
