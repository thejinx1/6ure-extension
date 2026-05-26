(function () {
  "use strict";

  var elements = {};
  var buttons = [];

  function getElement(id) {
    return document.getElementById(id);
  }

  function setBadge(text, state) {
    elements.connectionBadge.textContent = text;
    elements.connectionBadge.className = "badge";

    if (state) {
      elements.connectionBadge.classList.add("is-" + state);
    }
  }

  function setBusy(isBusy) {
    buttons.forEach(function (button) {
      button.disabled = isBusy;
    });
  }

  function writeLog(message, data) {
    var timestamp = new Date().toLocaleTimeString();
    var output = "[" + timestamp + "] " + message;

    if (data) {
      output += "\n" + JSON.stringify(data, null, 2);
    }

    elements.logOutput.textContent += "\n\n" + output;
    elements.logOutput.scrollTop = elements.logOutput.scrollHeight;
  }

  function showError(error) {
    setBadge("Hata", "error");
    writeLog(error.message || "Unknown error");
  }

  function renderAppInfo(data) {
    elements.appVersion.textContent = data.appVersion || "-";
    elements.projectName.textContent = data.projectName || "-";
  }

  function renderCompInfo(data) {
    if (!data.hasComp) {
      elements.activeComp.textContent = "Yok";
      elements.layerCount.textContent = "-";
      writeLog(data.message || "Active comp yok.");
      return;
    }

    elements.activeComp.textContent = data.name + " (" + data.width + "x" + data.height + ")";
    elements.layerCount.textContent = String(data.layerCount);
    writeLog("Aktif comp alindi.", data);
  }

  function renderCreatedComp(data) {
    elements.activeComp.textContent = data.compName + " (" + data.width + "x" + data.height + ")";
    elements.layerCount.textContent = String(data.layerCount);
    writeLog("Ornek comp olusturuldu.", data);
  }

  function run(command, onSuccess) {
    setBusy(true);
    setBadge("Calisiyor", "waiting");

    AEBridge.invoke(command)
      .then(function (data) {
        setBadge("Baglandi");
        onSuccess(data);
      })
      .catch(showError)
      .then(function () {
        setBusy(false);
      });
  }

  function init() {
    elements.connectionBadge = getElement("connectionBadge");
    elements.appVersion = getElement("appVersion");
    elements.projectName = getElement("projectName");
    elements.activeComp = getElement("activeComp");
    elements.layerCount = getElement("layerCount");
    elements.logOutput = getElement("logOutput");

    buttons = [
      getElement("pingButton"),
      getElement("compButton"),
      getElement("placeholderButton")
    ];

    getElement("pingButton").addEventListener("click", function () {
      run("ping", function (data) {
        renderAppInfo(data);
        writeLog("After Effects yanit verdi.", data);
      });
    });

    getElement("compButton").addEventListener("click", function () {
      run("getActiveComp", renderCompInfo);
    });

    getElement("placeholderButton").addEventListener("click", function () {
      run("createPlaceholderComp", renderCreatedComp);
    });

    getElement("clearLogButton").addEventListener("click", function () {
      elements.logOutput.textContent = "Log temizlendi.";
    });

    if (!CEPBridge.isReady()) {
      setBadge("Browser", "waiting");
      writeLog("Panel CEP disinda acildi. After Effects icinde acildiginda host komutlari calisir.");
      return;
    }

    run("ping", function (data) {
      renderAppInfo(data);
      writeLog("Panel hazir.", data);
    });
  }

  document.addEventListener("DOMContentLoaded", init);
}());
