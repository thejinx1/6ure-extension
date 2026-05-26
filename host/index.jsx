#target aftereffects

(function (root) {
    var namespace = "AEPluginBase";
    var api = root[namespace] = root[namespace] || {};

    function escapeString(value) {
        return "\"" + String(value)
            .replace(/\\/g, "\\\\")
            .replace(/"/g, "\\\"")
            .replace(/\r/g, "\\r")
            .replace(/\n/g, "\\n")
            .replace(/\t/g, "\\t") + "\"";
    }

    function stringify(value) {
        var valueType = typeof value;
        var parts;
        var key;
        var index;

        if (value === null || value === undefined) {
            return "null";
        }

        if (valueType === "number" || valueType === "boolean") {
            return String(value);
        }

        if (valueType === "string") {
            return escapeString(value);
        }

        if (value instanceof Array) {
            parts = [];
            for (index = 0; index < value.length; index += 1) {
                parts.push(stringify(value[index]));
            }
            return "[" + parts.join(",") + "]";
        }

        if (valueType === "object") {
            parts = [];
            for (key in value) {
                if (value.hasOwnProperty(key) && typeof value[key] !== "function" && typeof value[key] !== "undefined") {
                    parts.push(escapeString(key) + ":" + stringify(value[key]));
                }
            }
            return "{" + parts.join(",") + "}";
        }

        return "null";
    }

    function parsePayload(payloadText) {
        if (!payloadText || payloadText === "{}") {
            return {};
        }

        if (typeof JSON !== "undefined" && JSON.parse) {
            return JSON.parse(payloadText);
        }

        throw new Error("JSON.parse is not available in this After Effects scripting engine.");
    }

    function ok(data) {
        return stringify({
            ok: true,
            data: data || {}
        });
    }

    function fail(command, error) {
        return stringify({
            ok: false,
            error: {
                command: command,
                message: error && error.message ? error.message : String(error),
                line: error && error.line ? error.line : null
            }
        });
    }

    function round(value) {
        return Math.round(value * 100) / 100;
    }

    function getProjectName() {
        if (!app.project) {
            return "No project";
        }

        if (!app.project.file) {
            return "Untitled";
        }

        return app.project.file.name;
    }

    function getActiveComp() {
        if (!app.project || !(app.project.activeItem instanceof CompItem)) {
            return null;
        }

        return app.project.activeItem;
    }

    var handlers = {};

    handlers.ping = function () {
        return {
            appName: app.name,
            appVersion: app.version,
            projectName: getProjectName(),
            itemCount: app.project ? app.project.numItems : 0
        };
    };

    handlers.getActiveComp = function () {
        var comp = getActiveComp();

        if (!comp) {
            return {
                hasComp: false,
                message: "Active item is not a comp"
            };
        }

        return {
            hasComp: true,
            name: comp.name,
            width: comp.width,
            height: comp.height,
            duration: round(comp.duration),
            frameRate: round(comp.frameRate),
            layerCount: comp.numLayers
        };
    };

    handlers.createPlaceholderComp = function () {
        var comp;
        var textLayer;
        var textDocument;

        app.beginUndoGroup("6ure Extension Base Placeholder");

        try {
            comp = app.project.items.addComp("6ure Extension Base", 1920, 1080, 1, 5, 30);
            comp.layers.addSolid([0.11, 0.13, 0.17], "Background", comp.width, comp.height, 1, comp.duration);

            textLayer = comp.layers.addText("6ure Extension Base");
            textDocument = textLayer.property("Source Text").value;
            textDocument.fontSize = 86;
            textDocument.fillColor = [0.83, 0.94, 0.89];
            textDocument.justification = ParagraphJustification.CENTER_JUSTIFY;
            textLayer.property("Source Text").setValue(textDocument);
            textLayer.property("Position").setValue([comp.width / 2, comp.height / 2]);

            comp.openInViewer();

            return {
                compName: comp.name,
                width: comp.width,
                height: comp.height,
                duration: comp.duration,
                layerCount: comp.numLayers
            };
        } finally {
            app.endUndoGroup();
        }
    };

    api.invoke = function (command, payloadText) {
        var payload;

        try {
            payload = parsePayload(payloadText);

            if (!handlers[command]) {
                throw new Error("Unknown command: " + command);
            }

            return ok(handlers[command](payload));
        } catch (error) {
            return fail(command, error);
        }
    };
}(this));
