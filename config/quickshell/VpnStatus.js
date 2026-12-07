.pragma library

function parse(text, exitCode) {
    const empty = { state: "unknown", server: "", load: "", protocol: "" };
    if (exitCode !== 0) return empty;
    const fields = {};
    String(text).replace(/\x1b\[[0-?]*[ -/]*[@-~]/g, "").split(/\r?\n/).forEach(function(line) {
        const match = line.match(/^\s*(Status|Server|Load|Protocol):\s*(.*?)\s*$/i);
        if (match) fields[match[1].toLowerCase()] = match[2];
    });
    const state = (fields.status || "").toLowerCase();
    if (state === "disconnected") return { state: "disconnected", server: "", load: "", protocol: "" };
    if (state !== "connected") return empty;
    return {
        state: "connected",
        server: fields.server || "",
        load: fields.load || "",
        protocol: fields.protocol || ""
    };
}
