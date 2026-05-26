# 6ure Extension Base

After Effects icin CEP panel + ExtendScript bridge tabani. Bu yapi dock edilebilir bir AE paneli acar; arayuz `src/` icinde, After Effects komutlari `host/index.jsx` icindedir.

## Yapisi

- `CSXS/manifest.xml`: After Effects panel kaydi.
- `index.html`: Panel giris dosyasi.
- `src/css/styles.css`: Panel stilleri.
- `src/js/cep.js`: CEP runtime ile konusma katmani.
- `src/js/bridge.js`: UI -> ExtendScript komut koprusu.
- `src/js/app.js`: Panel davranislari.
- `host/index.jsx`: After Effects icinde calisan ExtendScript komutlari.
- `scripts/`: Windows gelistirme, kurulum ve zip paket scriptleri.

## Windows gelistirme kurulumu

1. After Effects'i kapat.
2. Debug modunu ac:

```powershell
npm run debug:win
```

3. Uzantiyi kullanici CEP klasorune kopyala:

```powershell
npm run install:win
```

4. After Effects'i ac ve `Window > Extensions > 6ure Extension Base` yolundan paneli ac.
5. Panel debug sayfasi: `http://localhost:8099/`

## Kullanici kurulumu

Paket kullaniciya verildiginde iki kolay kurulum secenegi var:

- Windows: `install-win.bat`
- macOS: `install-mac.sh`

Iki script de extension'i kullanicinin CEP klasorune kopyalar, CSXS debug modunu acar ve After Effects'i yeniden baslatmani ister. Sonra panel `Window > Extensions > 6ure Extension Base` altinda gorunur.

Release zipleri olusturmak icin:

```powershell
npm run package:release
```

Bu komut `dist/sixure-extension-base-windows.zip` ve `dist/sixure-extension-base-mac.zip` dosyalarini uretir.

## Sonraki plugin fikri geldiginde

- UI icin genelde `index.html`, `src/css/styles.css`, `src/js/app.js` degisir.
- AE islemleri icin `host/index.jsx` icindeki `handlers` nesnesine yeni komut eklenir.
- UI'dan yeni komut cagirmak icin `AEBridge.invoke("komutAdi", payload)` kullanilir.

## Notlar

Bu taban bir CEP panelidir. Eger istedigin plugin direkt Effects & Presets panelinde gorunen native bir efekt olacaksa, o taraf After Effects C++ SDK ile ayri bir iskelet ister. Bu taban otomasyon, panel, proje/layer islemleri, asset yonetimi ve workflow araclari icin daha hizli baslangictir.

## Referanslar

- Adobe After Effects developer sayfasi: https://developer.adobe.com/apis/creativecloud/aftereffects.html
- Adobe CEP Samples - AfterEffectsPanel: https://github.com/Adobe-CEP/Samples
- CEP 12 HTML Extension Cookbook: https://github.com/Adobe-CEP/CEP-Resources/blob/master/CEP_12.x/Documentation/CEP%2012%20HTML%20Extension%20Cookbook.md
- After Effects C++ SDK Guide - Skeleton sample: https://ae-plugins.docsforadobe.dev/intro/sample-projects/
