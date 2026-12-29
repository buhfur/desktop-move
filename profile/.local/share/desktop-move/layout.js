// Plasma desktop scripting API (5/6). Match the logical panel, not host screen IDs.
var wanted = ["org.kde.plasma.appmenu", "org.kde.plasma.kicker",
              "org.kde.plasma.systemtray", "org.kde.plasma.digitalclock"];
var active = desktops().filter(function(d){return d.screen >= 0;});
if (!active.length) throw Error("No desktops available");
var old = panels();
function matches(p) {
    return p.location == "top" && p.widgets().map(function(w){return w.type;}).join(",") == wanted.join(",");
}
var panel = old.filter(matches)[0];
if (!panel) {
    panel = new Panel;
    panel.location = "top";
    wanted.forEach(function(id) { if (!panel.addWidget(id)) throw Error("Missing applet: " + id); });
}
panel.height = 27;
panel.alignment = "left";
panel.hiding = "none";
if ("floating" in panel) panel.floating = false;
if (!matches(panel)) throw Error("Could not restore the Sage panel");
old.forEach(function(p){ if (p.id != panel.id) p.remove(); });

function widget(d, type, g, x, y, w, h) {
    var item = d.widgets().filter(function(a){return a.type == type;})[0] || d.addWidget(type);
    if (item) item.geometry = new QRectF(Math.max(0,Math.min(g.width-w,Math.round(g.width*x))),
                                         Math.max(0,Math.min(g.height-h,Math.round(g.height*y))),w,h);
}
active.forEach(function(d) {
    var g = screenGeometry(d.screen), portrait = g.height > g.width;
    var size = portrait ? "1080x1920" : (g.width > 1920 ? "3840x2160" : "1920x1080");
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", WALL_ROOT + size + ".jpg");
    if (d.screen == 0) {
        widget(d,"org.kde.plasma.digitalclock",g,.933,.129,64,64);
        widget(d,"org.kde.plasma.weather",g,.832,.068,260,244);
    } else if (portrait) widget(d,"org.kde.plasma.analogclock",g,.726,.85,272,272);
});
print("SAGE_LAYOUT_OK");
