.pragma library
var basic = ["os/kernel/prettyName","os/plasma/plasmaVersion","os/plasma/windowsystem","cpu/all/averageTemperature","cpu/all/maximumTemperature","lmsensors/acpi_fan-isa-0000/fan1"]
var names = ["kernel","plasma","windows","cpuAvg","cpuMax","fan"]
var palette = ["#2682db","#4d38ed","#9325e6","#d91edb","#ec268d","#e43d35","#f39a26","#e4dd24","#82df24","#27cf43","#2bd6a0","#23bdd6"]

function parse(raw) {
    var arr
    try { arr = typeof raw === "string" ? JSON.parse(raw) : raw } catch (_) { return [] }
    if (!Array.isArray(arr)) return []
    var out = [], seen = {}
    for (var i=0;i<arr.length;i++) {
        var a=arr[i], id=typeof a==="string" ? a : a && a.id
        if (typeof id !== "string" || !id || seen[id]) continue
        seen[id]=true
        out.push({id:id,label:typeof a==="object" && typeof a.label==="string" ? a.label : ""})
    }
    return out
}
function color(i) { return palette[Math.max(0,i)%palette.length] || palette[0] }
function percent(value) {
    var v=Number(value)
    return value!==null && value!==undefined && value!=="" && isFinite(v) ? Math.max(0, Math.min(100,v)) : -1
}
function pctText(v) { return v<0 ? "—" : Number(v).toLocaleString(Qt.locale(),"f",1)+"%" }
function coreIndex(id) { var m=/^cpu\/cpu(\d+)\/usage$/.exec(id); return m ? Number(m[1]) : -1 }
function graphRows(auto, count, raw) {
    if (!auto) return parse(raw)
    var n=Math.max(0,Math.min(512,Math.floor(Number(count)||0))), out=[]
    for (var i=0;i<n;i++) out.push({id:"cpu/cpu"+i+"/usage",label:""})
    return out
}
function sensorText(s) {
    if (!s || !s.received || s.status!==2 || s.value===undefined || s.value===null || s.value==="") return "—"
    if (typeof s.value === "number" && !isFinite(s.value)) return "—"
    if (typeof s.value === "string") return s.value
    return s.formattedValue!==undefined && s.formattedValue!==null && String(s.formattedValue)!=="" ? String(s.formattedValue) : String(s.value)
}
function flatten(model) {
    var out=[], seen={}
    function walk(parent, path, depth) {
        if (depth>12 || out.length>12000) return
        var n=parent===null ? model.rowCount() : model.rowCount(parent)
        for (var i=0;i<n;i++) {
            var idx=parent===null ? model.index(i,0) : model.index(i,0,parent)
            var label=String(model.data(idx,0)||"")
            var raw=model.data(idx,257)
            var id=raw===undefined || raw===null ? "" : String(raw)
            // Exclude virtual regular-expression groups; only subscribe to concrete IDs.
            if (id && id.indexOf("/")>=0 && !/[\\*?()\[\]{}+]/.test(id) && !seen[id]) {
                seen[id]=true
                out.push({id:id,label:label, path:path.concat([label]).join(" / ")})
            }
            if (model.rowCount(idx)>0) walk(idx,path.concat([label]),depth+1)
        }
    }
    walk(null,[],0)
    return out
}
function advanced(catalog) {
    var result=basic.concat(["cpu/all/usage","cpu/all/averageFrequency","memory/physical/usedPercent","memory/swap/usedPercent","network/all/download","network/all/upload"])
    var patterns=[/^gpu\/gpu\d+\/(usage|temperature|power|usedVram)$/, /^disk\/nvme[^/]+\/(read|write)$/, /^lmsensors\/nvme[^/]+\/temp1$/, /^power\/[^/]+\/(chargePercentage|chargeRate)$/]
    for (var i=0;i<catalog.length;i++) for(var j=0;j<patterns.length;j++) if(patterns[j].test(catalog[i].id)) result.push(catalog[i].id)
    return parse(result)
}
