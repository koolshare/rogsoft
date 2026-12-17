(function () {
    "use strict";
    var active = false, saving = false, timer, request, lastID = "", bound = false;
    var peer, mode, pendingMode;

    function el(id) { return document.getElementById("tsmon-" + id); }
    function text(id, s) { el(id).textContent = s; }
    function api(args, success, error, complete) {
        return $.ajax({
            type: "POST", url: "/_api/", dataType: "json", timeout: 8000,
            data: JSON.stringify({id: Math.floor(Math.random()*99999999)+1,
                method: "tailscale_config.sh", params: args, fields: {}}),
            success: success, error: error, complete: complete
        });
    }
    function size(n) {
        if (typeof n !== "number") return "—";
        var units = ["B","KiB","MiB","GiB","TiB"], i = 0;
        while (n >= 1024 && i < units.length-1) { n /= 1024; i++; }
        return (i ? n.toFixed(1) : Math.round(n))+" "+units[i];
    }
    function showNote(message) {
        text("note", message);
        el("note").hidden = !message;
    }
    function showLoss(id, count) {
        var valid = count && count.Sent > 0 && count.Lost >= 0 && count.Lost <= count.Sent;
        text(id, valid ? (100 * count.Lost / count.Sent).toFixed(1)+"%" : "—");
        text(id+"-count", valid ? "丢 "+count.Lost+" / "+count.Sent+" 包" : "等待样本");
        el(id).setAttribute("data-loss", valid && count.Lost > 0 ? "yes" : "no");
    }
    function axisMax(peak) {
        if (!peak) return 1024;
        var power = Math.pow(1024, Math.min(4, Math.max(0, Math.floor(Math.log(peak)/Math.log(1024)))));
        var scaled = peak / power, step = Math.pow(10, Math.floor(Math.log(scaled)/Math.LN10));
        return Math.ceil(scaled / step) * step * power;
    }
    // Use the router's sample times. A suspended browser must not invent samples.
    function drawTrend(points) {
        var end = points.length ? points[points.length-1].At : 0;
        var peak = 0, measured = false;
        points.forEach(function(p) {
            if (p.Tx != null || p.Rx != null) measured = true;
            peak = Math.max(peak, p.Tx || 0, p.Rx || 0);
        });
        var scale = axisMax(peak);
        text("scale", measured ? size(scale)+"/s" : "—");
        ["Tx","Rx"].forEach(function(dir) {
            var path = "", prev = null;
            points.forEach(function(p) {
                if (p[dir] == null) { prev = null; return; }
                var x = 600 - (end-p.At)/100, y = 86 - 84*p[dir]/scale;
                var connected = prev !== null && p.At-prev < 6000;
                path += (connected ? "L" : "M")+x.toFixed(1)+" "+y.toFixed(1);
                if (!connected) path += "l0.01 0";
                prev = p.At;
            });
            el(dir.toLowerCase()+"line").setAttribute("d", path);
        });
    }
    function ms(v) { return typeof v === "number" ? v.toFixed(1)+" ms" : "—"; }
    function render(v) {
        var opts = v.Peers || [], id = v.ID || "", ready = v.Ready;
        if (id && !opts.some(function(p){ return p.ID === id; })) {
            opts.push({ID:id, Name:"此前选择的设备（暂不可用）"});
        }
        var sig = JSON.stringify(opts);
        if (peer.getAttribute("data-options") !== sig) {
            peer.options.length = 1;
            opts.forEach(function(p) { peer.add(new Option(p.Name || p.ID, p.ID)); });
            peer.setAttribute("data-options", sig);
        }
        peer.options[0].text = id ? "关闭观测" : "请选择设备";
        peer.value = id;
        lastID = id;
        mode.value = v.Mode || "passive";
        peer.disabled = !opts.length || (!ready && !id);
        mode.disabled = !id || !ready;
        el("empty").hidden = ready && !!id && !!v.Since;
        el("readings").hidden = !el("empty").hidden;
        text("state", !ready ? "等待连接" : !id ? "未开启" : v.Since ? "每 2 秒采样" : "等待采样");
        if (!el("empty").hidden) {
            text("prompt", !ready ? "Tailscale 尚未连接" : id ? "等待设备数据" :
                opts.length ? "选择一台设备，查看两端的连接情况" : "暂无可选设备");
            text("hint", !ready ? "启用 Tailscale 并连接 Tailnet 后即可查看设备。" :
                id ? "正在等待首次采样。" : opts.length ? "默认只看路径和流量，不发送探测包。" : "请确认同一 Tailnet 内有其他可见设备。");
            showNote(ready ? v.Note || "" : "");
            return;
        }
        var self = v.Self || "本机", remote = v.Peer || "对端";
        el("quality").hidden = mode.value === "passive";
        el("direction").hidden = mode.value !== "dual";
        var paths = {direct:"直连","peer-relay":"Peer Relay",derp:"DERP",idle:"空闲",offline:"对端离线",unknown:"待确认"};
        text("self", self);
        text("remote", remote);
        text("path", paths[v.Path] || "待确认");
        el("path").setAttribute("data-path", v.Path || "unknown");
        text("endpoint", v.Endpoint || "");
        text("txrate", v.TxRate == null ? "—" : size(v.TxRate)+"/s");
        text("rxrate", v.RxRate == null ? "—" : size(v.RxRate)+"/s");
        text("txtotal", size(v.Tx));
        text("rxtotal", size(v.Rx));
        text("since", "自 "+new Date(v.Since*1000).toLocaleString()+" 起累计两台设备之间的全部流量");
        drawTrend(v.History || []);
        text("rtt", ms(v.RTT));
        text("p95", ms(v.P95));
        showLoss("round", v.Round);
        text("up-label", self+" → "+remote);
        text("down-label", remote+" → "+self);
        showLoss("up", v.Up);
        showLoss("down", v.Down);
        text("pairnote", v.DirectionNote || "每个方向最近最多 60 个探测包。");
        showNote(v.Note || "");
    }

    function visible() { return active && !document.hidden; }
    function cancel() {
        if (request) { request.abort(); request = null; }
        clearTimeout(timer);
    }
    function failed() {
        text("state", "读取失败");
        showNote("本轮数据未更新，正在重试。");
        el("readings").hidden = el("empty").hidden = true;
    }
    function poll() {
        if (!visible() || saving || request) return;
        clearTimeout(timer);
        request = api(["monitor_view"], function(r) {
            try {
                var data = JSON.parse(Base64.decode(r.result));
                if (!data || !data.Mode || typeof data.Ready !== "boolean") throw new Error("Missing monitor snapshot");
                // A change of mode reaches the sampler on its next two-second tick.
                if (pendingMode && data.ID === lastID && data.Mode !== pendingMode.value &&
                        Date.now() < pendingMode.until) return;
                pendingMode = null;
                render(data);
            } catch (err) { failed(); }
        }, function(_, reason) {
            if (reason !== "abort") failed();
        }, function() {
            request = null;
            if (visible() && !saving) timer = setTimeout(poll, lastID ? 2000 : 8000);
        });
    }
    function change() {
        var id = peer.value, next = id === lastID ? mode.value : "passive";
        saving = true;
        cancel();
        peer.disabled = mode.disabled = true;
        text("state", "正在保存…");
        api(["monitor_set",id || "-",next], function(r) {
            if (r.result === "ok" && id && id === lastID) {
                pendingMode = {value:next, until:Date.now()+4500};
            } else if (r.result !== "ok") showToast(r.result === "busy" ? "正在应用其他设置，请稍后重试" : "观测设置未保存");
        }, function() {
            showToast("请求超时，正在核对观测设置");
        }, function() {
            saving = false;
            poll();
        });
    }
    function refresh() {
        if (visible()) poll();
        else cancel();
    }
    window.tsMonitor = function(open) {
        if (active === open) return;
        active = open;
        if (active && !saving) {
            text("state", "正在读取…");
            el("readings").hidden = el("empty").hidden = true;
            peer = el("peer");
            mode = el("mode");
            peer.disabled = mode.disabled = true;
        }
        if (!bound && active) {
            peer.onchange = mode.onchange = change;
            document.addEventListener("visibilitychange", refresh);
            window.addEventListener("pagehide", cancel);
            window.addEventListener("pageshow", refresh);
            bound = true;
        }
        refresh();
    };
})();
