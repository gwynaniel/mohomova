package ua.astrodwarf.mohomova;

import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

@CapacitorPlugin(name = "WidgetBridge")
public class WidgetBridgePlugin extends Plugin {
    @PluginMethod
    public void reload(PluginCall call) {
        StreakWidget.updateAll(getContext());
        call.resolve();
    }
}
