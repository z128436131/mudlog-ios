// iOS 蓝牙热敏打印（在 Capacitor App 内用 @capacitor-community/bluetooth-le 原生插件）
// 依赖 index.html 里的全局：gFields、gRecords、gDetailId、fmtDate、getCalcValueFromRecord、toast、gbkEncode
(function () {
  function plugin() {
    return window.Capacitor && window.Capacitor.Plugins && window.Capacitor.Plugins.BluetoothLe;
  }
  function isNative() {
    return !!(window.Capacitor && window.Capacitor.isNativePlatform && window.Capacitor.isNativePlatform());
  }
  function sleep(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }
  function say(m) { try { toast(m); } catch (e) {} }

  function buildReceiptBytes(recs) {
    var out = [];
    function pushArr(a) { for (var i = 0; i < a.length; i++) out.push(a[i] & 0xFF); }
    function text(s) { pushArr(gbkEncode(String(s))); out.push(0x0A); }
    function sep() { text("--------------------------------"); }

    pushArr([0x1B, 0x40]); // init
    recs.forEach(function (rec) {
      pushArr([0x1B, 0x61, 0x01, 0x1B, 0x45, 0x01]); // center + bold
      text("试验记录本");
      pushArr([0x1B, 0x45, 0x00, 0x1B, 0x61, 0x00]); // bold off + left
      sep();
      text("记录：" + (rec.name || "-"));
      text("日期：" + (typeof fmtDate === "function" ? fmtDate(rec.testDate || Date.now()) : ""));
      var vis = gFields.filter(function (f) { return f.visible; }).sort(function (a, b) { return a.order - b.order; });
      vis.forEach(function (f) {
        var v = (f.type === "CALC")
          ? getCalcValueFromRecord(rec, f.key)
          : ((rec.values && rec.values[f.key]) || "");
        if (v === "" || v == null) v = "-";
        var u = f.unit ? (" " + f.unit) : "";
        text(f.label + "：" + v + u);
      });
      sep();
    });
    pushArr([0x1B, 0x64, 0x03]); // feed 3
    pushArr([0x1D, 0x56, 0x00]); // cut
    return out;
  }

  async function connectPrinter() {
    var P = plugin();
    await P.initialize({ androidNeverForLocation: true });
    var found = {};
    var listener = await P.addListener("onScanResult", function (res) {
      var d = res && (res.device || res);
      if (!d || !d.deviceId) return;
      var name = d.name || d.localName || "";
      found[d.deviceId] = { id: d.deviceId, name: name };
    });
    await P.requestLEScan({});
    var t0 = Date.now();
    while (Date.now() - t0 < 8000) {
      await sleep(300);
      var hasMpt = Object.keys(found).some(function (k) { return /MPT/i.test(found[k].name); });
      if (hasMpt) break;
    }
    try { await P.stopLEScan(); } catch (e) {}
    try { if (listener && listener.remove) listener.remove(); } catch (e) {}

    var list = Object.keys(found).map(function (k) { return found[k]; });
    var target = list.filter(function (d) { return /MPT/i.test(d.name); })[0] || list[0];
    if (!target) { say("未发现打印机，请开机并靠近手机"); return null; }

    say("连接 " + (target.name || target.id) + " …");
    await P.connect({ deviceId: target.id });

    var svcRes = await P.getServices({ deviceId: target.id });
    var services = (svcRes && svcRes.services) ? svcRes.services : (svcRes || []);
    var tgt = null;
    for (var i = 0; i < services.length && !tgt; i++) {
      var svc = services[i];
      var chars = svc.characteristics || [];
      for (var j = 0; j < chars.length; j++) {
        var ch = chars[j];
        var pr = ch.properties || {};
        if (pr.write || pr.writeWithoutResponse) {
          tgt = { service: svc.uuid, characteristic: ch.uuid, wo: !!pr.writeWithoutResponse };
          break;
        }
      }
    }
    if (!tgt) {
      say("该打印机没有可写特征");
      try { await P.disconnect({ deviceId: target.id }); } catch (e) {}
      return null;
    }
    return { deviceId: target.id, service: tgt.service, characteristic: tgt.characteristic, wo: tgt.wo };
  }

  async function writeBytes(conn, bytes) {
    var P = plugin();
    var chunk = 180;
    for (var o = 0; o < bytes.length; o += chunk) {
      var part = bytes.slice(o, o + chunk);
      var view = new DataView(Uint8Array.from(part).buffer);
      var opts = { deviceId: conn.deviceId, service: conn.service, characteristic: conn.characteristic, value: view };
      if (conn.wo) { await P.writeWithoutResponse(opts); } else { await P.write(opts); }
      await sleep(20);
    }
  }

  async function runPrint(one) {
    if (!window.Capacitor) {
      say("未检测到 App 环境：请在安装的 iOS App 内使用（网页不支持蓝牙）");
      return;
    }
    if (!isNative()) {
      say("当前不是原生 App 环境，无法使用蓝牙打印");
      return;
    }
    if (!plugin()) {
      say("蓝牙插件未加载：该安装包可能未包含 bluetooth-le 插件，请重装最新打包的 App");
      return;
    }
    try {
      say("正在搜索打印机…");
      var conn = await connectPrinter();
      if (!conn) return;

      var recs;
      if (one) {
        var cur = gRecords.find(function (r) { return r.id === gDetailId; });
        recs = cur ? [cur] : [];
      } else {
        recs = gRecords.slice().sort(function (a, b) { return (b.testDate || 0) - (a.testDate || 0); });
      }
      if (!recs.length) { say("没有可打印的记录"); try { await plugin().disconnect({ deviceId: conn.deviceId }); } catch (e) {} return; }

      say("已连接，打印中…");
      await writeBytes(conn, buildReceiptBytes(recs));
      say("已发送到打印机（" + recs.length + " 条）");
      try { await plugin().disconnect({ deviceId: conn.deviceId }); } catch (e) {}
    } catch (e) {
      say("打印失败：" + (e && e.message ? e.message : e));
    }
  }

  window.iosPrintAll = function () { runPrint(false); };
  window.iosPrintOne = function () { runPrint(true); };
})();
