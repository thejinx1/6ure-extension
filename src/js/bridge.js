(function (global) {
  "use strict";

  var HOST_NAMESPACE = "AEPluginBase";

  function quote(value) {
    return "\"" + String(value)
      .replace(/\\/g, "\\\\")
      .replace(/"/g, "\\\"")
      .replace(/\r/g, "\\r")
      .replace(/\n/g, "\\n")
      .replace(/\u2028/g, "\\u2028")
      .replace(/\u2029/g, "\\u2029") + "\"";
  }

  function parseHostResult(raw) {
    var parsed;
    var error;

    if (raw === "EvalScript error.") {
      throw new Error("ExtendScript evalScript error.");
    }

    try {
      parsed = JSON.parse(raw);
    } catch (parseError) {
      throw new Error("Host response could not be parsed: " + raw);
    }

    if (!parsed.ok) {
      error = new Error(parsed.error && parsed.error.message ? parsed.error.message : "Host command failed.");
      error.details = parsed.error;
      throw error;
    }

    return parsed.data || {};
  }

  function invoke(command, payload) {
    var payloadText = JSON.stringify(payload || {});
    var script = HOST_NAMESPACE + ".invoke(" + quote(command) + ", " + quote(payloadText) + ")";

    return global.CEPBridge.evalScript(script).then(parseHostResult);
  }

  global.AEBridge = {
    invoke: invoke
  };
}(window));
