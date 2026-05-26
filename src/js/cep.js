(function (global) {
  "use strict";

  function isReady() {
    return Boolean(global.__adobe_cep__ && typeof global.__adobe_cep__.evalScript === "function");
  }

  function evalScript(script) {
    return new Promise(function (resolve, reject) {
      if (!isReady()) {
        reject(new Error("CEP runtime is not available. Open the panel inside After Effects."));
        return;
      }

      global.__adobe_cep__.evalScript(script, function (result) {
        resolve(result);
      });
    });
  }

  global.CEPBridge = {
    evalScript: evalScript,
    isReady: isReady
  };
}(window));
