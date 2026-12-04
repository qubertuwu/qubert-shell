pragma Singleton
pragma ComponentBehavior: Bound

// Took many bits from https://github.com/caelestia-dots/shell (GPLv3)

import Quickshell
import Quickshell.Io
import QtQuick
import qs.services.network

/**
 * Network service with nmcli.
 */
Singleton {
    id: root

    property bool wifi: true
    property bool ethernet: false

    property bool wifiEnabled: false
    property bool wifiScanning: false
    property bool wifiConnecting: connectProc.running
    property WifiAccessPoint wifiConnectTarget
    readonly property list<WifiAccessPoint> wifiNetworks: []
    readonly property WifiAccessPoint active: wifiNetworks.find(n => n.active) ?? null
    readonly property list<var> friendlyWifiNetworks: [...wifiNetworks].sort((a, b) => {
        if (a.active && !b.active)
            return -1;
        if (!a.active && b.active)
            return 1;
        return b.strength - a.strength;
    })
    property string wifiStatus: "disconnected"

    property string networkName: ""
    property int networkStrength
    property string networkInterface: ""
    property string ipAddress: ""
    property string publicIpAddress: ""
    property string gateway: ""
    property string macAddress: ""
    property string pcDns: ""
    property string routerDns: ""
    property list<string> pcDnsServers: []
    property list<string> routerDnsServers: []
    property string materialSymbol: root.ethernet
        ? "lan"
        : (root.wifiEnabled && root.wifiStatus === "connected")
            ? (
                (root.active?.strength ?? 0) > 83 ? "signal_wifi_4_bar" :
                (root.active?.strength ?? 0) > 67 ? "network_wifi" :
                (root.active?.strength ?? 0) > 50 ? "network_wifi_3_bar" :
                (root.active?.strength ?? 0) > 33 ? "network_wifi_2_bar" :
                (root.active?.strength ?? 0) > 17 ? "network_wifi_1_bar" :
                "signal_wifi_0_bar"
            )
            : (root.wifiStatus === "connecting")
                ? "signal_wifi_statusbar_not_connected"
                : (root.wifiStatus === "disconnected")
                    ? "wifi_find"
                    : (root.wifiStatus === "disabled")
                        ? "signal_wifi_off"
                        : "signal_wifi_bad"

    // Control
    function enableWifi(enabled = true): void {
        const cmd = enabled ? "on" : "off";
        enableWifiProc.exec(["nmcli", "radio", "wifi", cmd]);
    }

    function toggleWifi(): void {
        enableWifi(!wifiEnabled);
    }

    function rescanWifi(): void {
        wifiScanning = true;
        rescanProcess.running = true;
    }

    function connectToWifiNetwork(accessPoint: WifiAccessPoint): void {
        accessPoint.askingPassword = false;
        root.wifiConnectTarget = accessPoint;
        // We use this instead of `nmcli connection up SSID` because this also creates a connection profile
        connectProc.exec(["nmcli", "dev", "wifi", "connect", accessPoint.ssid])

    }

    function disconnectWifiNetwork(): void {
        if (active) disconnectProc.exec(["nmcli", "connection", "down", active.ssid]);
    }

    function openPublicWifiPortal() {
        Quickshell.execDetached(["xdg-open", "https://nmcheck.gnome.org/"]) // From some StackExchange thread, seems to work
    }

    function changePassword(network: WifiAccessPoint, password: string, username = ""): void {
        // TODO: enterprise wifi with username
        network.askingPassword = false;
        changePasswordProc.exec({
            "environment": {
                "PASSWORD": password,
                "SSID": network.ssid
            },
            "command": ["bash", "-c", 'nmcli connection modify "$SSID" wifi-sec.psk "$PASSWORD"']
        })
    }

    Process {
        id: enableWifiProc
    }

    Process {
        id: connectProc
        environment: ({
            LANG: "C",
            LC_ALL: "C"
        })
        stdout: SplitParser {
            onRead: line => {
                // print(line)
                getNetworks.running = true
            }
        }
        stderr: SplitParser {
            onRead: line => {
                // print("err:", line)
                if (line.includes("Secrets were required")) {
                    root.wifiConnectTarget.askingPassword = true
                }
            }
        }
        onExited: (exitCode, exitStatus) => {
            root.wifiConnectTarget.askingPassword = (exitCode !== 0)
            root.wifiConnectTarget = null
        }
    }

    Process {
        id: disconnectProc
        stdout: SplitParser {
            onRead: getNetworks.running = true
        }
    }

    Process {
        id: changePasswordProc
        onExited: { // Re-attempt connection after changing password
            connectProc.running = false
            connectProc.running = true
        }
    }

    Process {
        id: rescanProcess
        command: ["nmcli", "dev", "wifi", "list", "--rescan", "yes"]
        stdout: SplitParser {
            onRead: {
                wifiScanning = false;
                getNetworks.running = true;
            }
        }
    }

    // Status update
    function update() {
        updateConnectionType.startCheck();
        wifiStatusProcess.running = true
        updateNetworkName.running = true;
        updateNetworkStrength.running = true;
        updateNetworkDetails.running = true;
        updatePublicIp.running = true;
    }

    Process {
        id: subscriber
        running: true
        command: ["nmcli", "monitor"]
        stdout: SplitParser {
            onRead: root.update()
        }
    }

    Process {
        id: updateConnectionType
        property string buffer
        command: ["sh", "-c", "nmcli -t -f TYPE,STATE d status && nmcli -t -f CONNECTIVITY g"]
        running: true
        function startCheck() {
            buffer = "";
            updateConnectionType.running = true;
        }
        stdout: SplitParser {
            onRead: data => {
                updateConnectionType.buffer += data + "\n";
            }
        }
        onExited: (exitCode, exitStatus) => {
            const lines = updateConnectionType.buffer.trim().split('\n');
            const connectivity = lines.pop() // none, limited, full
            let hasEthernet = false;
            let hasWifi = false;
            let wifiStatus = "disconnected";
            lines.forEach(line => {
                if (line.includes("ethernet") && line.includes("connected"))
                    hasEthernet = true;
                else if (line.includes("wifi:")) {
                    if (line.includes("disconnected")) {
                        wifiStatus = "disconnected"
                    }
                    else if (line.includes("connected")) {
                        hasWifi = true;
                        wifiStatus = "connected"

                        if (connectivity === "limited") {
                            hasWifi = false;
                            wifiStatus = "limited"
                        }
                    }
                    else if (line.includes("connecting")) {
                        wifiStatus = "connecting"
                    }
                    else if (line.includes("unavailable")) {
                        wifiStatus = "disabled"
                    }
                }
            });
            root.wifiStatus = wifiStatus;
            root.ethernet = hasEthernet;
            root.wifi = hasWifi;
        }
    }

    Process {
        id: updateNetworkName
        command: ["sh", "-c", "nmcli -t -f NAME c show --active | head -1"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                root.networkName = data;
            }
        }
    }

    Process {
        id: updateNetworkStrength
        running: true
        command: ["sh", "-c", "nmcli -f IN-USE,SIGNAL,SSID device wifi | awk '/^\\*/{if (NR!=1) {print $2}}'"]
        stdout: SplitParser {
            onRead: data => {
                root.networkStrength = parseInt(data);
            }
        }
    }

    function cleanDnsIp(ip): string {
        if (!ip) return "";
        let s = String(ip).trim();
        s = s.replace(/#.*$/, "");
        s = s.replace(/%.*$/, "");
        s = s.replace(/^(\d+\.\d+\.\d+\.\d+):\d+$/, "$1");
        s = s.replace(/^\[([0-9a-fA-F:]+)\]:\d+$/, "$1");
        s = s.replace(/^\[([0-9a-fA-F:]+)\]$/, "$1");
        return s.toLowerCase();
    }

    function getDnsProvider(ip, gatewayIp = "", domain = "", ptr = "", routerUpstreamProvider = "", asName = ""): string {
        if (!ip) return "";
        const raw = String(ip).toLowerCase();
        const cleanIp = cleanDnsIp(ip);
        if (!cleanIp && !raw) return "";

        // Check explicit names in string, ptr, or AS name
        const searchPool = [raw, (ptr || "").toLowerCase(), (asName || "").toLowerCase()];
        for (const str of searchPool) {
            if (str.includes("comss") || str.includes("edgecenter")) return "Comss.one";
            if (str.includes("xbox") || str.includes("shecan") || str.includes("electro")) return "Xbox DNS";
            if (str.includes("malw") || str.includes("malwk") || str.includes("senko digital")) return "malw.link";
            if (str.includes("cloudflare") || str.includes("one.one")) return "Cloudflare";
            if (str.includes("dns.google") || str.includes("google")) return "Google";
            if (str.includes("quad9") || str.includes("pch.net")) return "Quad9";
            if (str.includes("adguard")) return "AdGuard";
            if (str.includes("opendns") || str.includes("umbrella")) return "OpenDNS";
            if (str.includes("mullvad")) return "Mullvad";
            if (str.includes("nextdns")) return "NextDNS";
            if (str.includes("controld") || str.includes("control d")) return "Control D";
            if (str.includes("yandex")) return "Yandex";
            if (str.includes("cleanbrowsing")) return "CleanBrowsing";
        }

        // Local loopback
        if (cleanIp.startsWith("127.") || cleanIp === "::1") {
            if (cleanIp === "127.22.122.100") return "Xbox DNS";
            return "Local Resolver";
        }

        // Proxy / Tun interfaces (e.g. Sing-box, NekoBox, Clash RFC 2544 benchmark / fake-ip)
        if (cleanIp.startsWith("198.18.") || cleanIp.startsWith("198.19.") || cleanIp.startsWith("172.19.")) {
            return "Proxy / Tun";
        }

        // Comss.one DNS
        if (cleanIp === "83.220.169.155" || cleanIp === "212.109.195.93" ||
            cleanIp === "92.223.109.31" || cleanIp === "91.239.100.100" ||
            cleanIp === "193.32.248.65" || cleanIp === "212.109.221.20" ||
            cleanIp === "109.73.193.146" || cleanIp === "92.38.152.163" ||
            cleanIp === "93.115.24.204" || cleanIp === "91.230.211.67" ||
            cleanIp === "94.176.233.93" || cleanIp.startsWith("141.133.") ||
            cleanIp.startsWith("2a03:90c0:") || cleanIp.startsWith("2a02:7b40:") ||
            cleanIp.startsWith("2a04:2fc0:") || cleanIp.startsWith("2a03:6f00:") ||
            cleanIp.startsWith("2a01:230:")) {
            return "Comss.one";
        }

        // Xbox DNS (Xbox Live unblock DNS / Shecan / Electro / xbox-dns.ru)
        if (cleanIp.startsWith("111.88.96.") ||
            cleanIp === "178.22.122.100" || cleanIp === "185.51.200.2" ||
            cleanIp === "78.157.42.100" || cleanIp === "78.157.42.101" ||
            cleanIp === "37.220.84.124" || cleanIp === "85.234.106.202" ||
            cleanIp === "45.90.33.120" || cleanIp === "50.7.85.221" ||
            cleanIp === "127.22.122.100" ||
            cleanIp.startsWith("178.22.120.") || cleanIp.startsWith("178.22.122.") ||
            cleanIp.startsWith("2a00:ab00:1233:26:")) {
            return "Xbox DNS";
        }

        // malw.link (Malw DNS / malwk)
        if (cleanIp === "179.254.166.171" || cleanIp === "164.5.224.81" ||
            cleanIp.startsWith("179.254.166.") || cleanIp.startsWith("164.5.224.") ||
            cleanIp.startsWith("2a12:bec4:1bb0:") || cleanIp.startsWith("2a13:82c0:0:d:")) {
            return "malw.link";
        }

        // Cloudflare
        if (cleanIp === "1.1.1.1" || cleanIp === "1.0.0.1" ||
            cleanIp === "1.1.1.2" || cleanIp === "1.0.0.2" ||
            cleanIp === "1.1.1.3" || cleanIp === "1.0.0.3" ||
            cleanIp === "172.64.36.1" || cleanIp === "172.64.36.2" ||
            cleanIp.startsWith("2606:4700:") || cleanIp.startsWith("2400:cb00:") ||
            cleanIp.startsWith("162.158.") || cleanIp.startsWith("172.68.") ||
            cleanIp.startsWith("172.69.") || cleanIp.startsWith("172.70.") ||
            cleanIp.startsWith("172.71.")) {
            return "Cloudflare";
        }

        // Google
        if (cleanIp === "8.8.8.8" || cleanIp === "8.8.4.4" ||
            cleanIp === "2001:4860:4860::8888" || cleanIp === "2001:4860:4860::8844" ||
            cleanIp.startsWith("172.253.") || cleanIp.startsWith("192.178.") ||
            cleanIp.startsWith("74.125.") || cleanIp.startsWith("2001:4860:")) {
            return "Google";
        }

        // Quad9
        if (cleanIp === "9.9.9.9" || cleanIp === "149.112.112.112" ||
            cleanIp === "9.9.9.10" || cleanIp === "149.112.112.10" ||
            cleanIp === "9.9.9.11" || cleanIp === "149.112.112.11" ||
            cleanIp.startsWith("2620:fe::") || cleanIp.startsWith("2620:171:") ||
            cleanIp.startsWith("149.112.")) {
            return "Quad9";
        }

        // AdGuard
        if (cleanIp.startsWith("94.140.14.") || cleanIp.startsWith("94.140.15.") ||
            cleanIp.startsWith("156.146.") || cleanIp.startsWith("2a10:50c0::")) {
            return "AdGuard";
        }

        // OpenDNS / Cisco Umbrella
        if (cleanIp === "208.67.222.222" || cleanIp === "208.67.220.220" ||
            cleanIp === "208.67.222.123" || cleanIp === "208.67.220.123" ||
            cleanIp.startsWith("146.112.") ||
            cleanIp.startsWith("2620:119:35::") || cleanIp.startsWith("2620:119:53::")) {
            return "OpenDNS";
        }

        // Yandex
        if (cleanIp === "77.88.8.8" || cleanIp === "77.88.8.1" ||
            cleanIp === "77.88.8.88" || cleanIp === "77.88.8.2" ||
            cleanIp === "77.88.8.7" || cleanIp === "77.88.8.3" ||
            cleanIp.startsWith("2a02:6b8::") || cleanIp.startsWith("2a02:6b8:0:1::")) {
            return "Yandex";
        }

        // Mullvad
        if (cleanIp.startsWith("194.242.2.") || cleanIp.startsWith("2a07:e340::")) {
            return "Mullvad";
        }

        // NextDNS
        if (cleanIp.startsWith("45.90.28.") || cleanIp.startsWith("45.90.30.") ||
            cleanIp.startsWith("2a07:a8c0::") || cleanIp.startsWith("2a07:a8c1::")) {
            return "NextDNS";
        }

        // Control D
        if (cleanIp.startsWith("76.76.2.") || cleanIp.startsWith("76.76.10.") ||
            cleanIp.startsWith("2606:1a40::")) {
            return "Control D";
        }

        // CleanBrowsing
        if (cleanIp.startsWith("185.228.168.") || cleanIp.startsWith("185.228.169.")) {
            return "CleanBrowsing";
        }

        // Comodo
        if (cleanIp === "8.26.56.26" || cleanIp === "8.20.247.20") {
            return "Comodo";
        }

        // Level3
        if (cleanIp.startsWith("4.2.2.")) {
            return "Level3";
        }

        // DNS.WATCH
        if (cleanIp === "84.200.69.80" || cleanIp === "84.200.70.40") {
            return "DNS.WATCH";
        }

        // Check for router / gateway / private local IP
        const isPrivate = cleanIp.startsWith("192.168.") ||
                          cleanIp.startsWith("10.") ||
                          /^172\.(1[6-9]|2[0-9]|3[0-1])\./.test(cleanIp) ||
                          cleanIp.startsWith("fc00:") ||
                          cleanIp.startsWith("fd") ||
                          cleanIp.startsWith("fe80:");

        if ((gatewayIp && cleanIp === gatewayIp.toLowerCase()) || isPrivate) {
            // If the router forwards to a real known DNS provider, display that provider
            if (routerUpstreamProvider && routerUpstreamProvider !== "DHCP" && routerUpstreamProvider !== "Провайдер" && routerUpstreamProvider !== "ISP" && routerUpstreamProvider !== "Router") {
                return routerUpstreamProvider;
            }

            const dom = (domain || "").toLowerCase();
            if (dom.includes("keenetic")) return "Keenetic Router";
            if (dom.includes("mikrotik") || dom.includes("routeros")) return "MikroTik Router";
            if (dom.includes("asus")) return "ASUS Router";
            if (dom.includes("openwrt")) return "OpenWrt";
            return "DHCP";
        }

        // Check if the IP or AS belongs to an ISP / telecom operator
        const asLower = (asName || "").toLowerCase();
        if (asLower.includes("vimpelcom") || asLower.includes("sovam") ||
            asLower.includes("rostelecom") || asLower.includes("mts") ||
            asLower.includes("megafon") || asLower.includes("er-telecom") ||
            asLower.includes("telecom") || asLower.includes("broadband") ||
            asLower.includes("tele2") || asLower.includes("mgts")) {
            return Translation.tr("ISP");
        }

        if (cleanIp && !isPrivate && !cleanIp.startsWith("127.")) {
            return Translation.tr("ISP");
        }

        return "";
    }

    function formatDnsList(servers, gatewayIp = "", domain = "", ptrMap = {}, routerUpstreamProvider = "", asName = ""): string {
        if (!servers || servers.length === 0) return "";
        const unique = [];
        const cleanList = [];
        for (const s of servers) {
            const trimmed = (s || "").trim();
            const cleaned = cleanDnsIp(trimmed);
            if (cleaned && !cleanList.includes(cleaned)) {
                cleanList.push(cleaned);
                unique.push(trimmed);
            }
        }
        if (unique.length === 0) return "";

        const clean0 = cleanDnsIp(unique[0]);
        const p0 = getDnsProvider(unique[0], gatewayIp, domain, ptrMap[clean0] || "", routerUpstreamProvider, asName);

        if (unique.length === 1) {
            return p0 ? `${clean0} (${p0})` : clean0;
        }

        const clean1 = cleanDnsIp(unique[1]);
        const p1 = getDnsProvider(unique[1], gatewayIp, domain, ptrMap[clean1] || "", routerUpstreamProvider, asName);

        let prefix = "";
        if (p0 && p0 === p1) {
            prefix = `${clean0}, ${clean1} (${p0})`;
        } else {
            const part0 = p0 ? `${clean0} (${p0})` : clean0;
            const part1 = p1 ? `${clean1} (${p1})` : clean1;
            prefix = `${part0}, ${part1}`;
        }

        if (unique.length > 2) {
            const remaining = unique.length - 2;
            return `${prefix} (+${remaining})`;
        }
        return prefix;
    }

    Process {
        id: updateNetworkDetails
        running: true
        command: ["sh", "-c", "device=$(nmcli -t -f DEVICE,TYPE,STATE device status | awk -F: '$3 == \"connected\" && $2 ~ /^(wifi|ethernet)$/ { print $1; exit }'); if [ -n \"$device\" ]; then nmcli -t -f GENERAL.DEVICE,GENERAL.HWADDR,IP4.ADDRESS,IP4.GATEWAY,IP6.GATEWAY,IP4.DNS,IP6.DNS,DHCP4.OPTION,DHCP6.OPTION device show \"$device\"; if command -v resolvectl >/dev/null 2>&1; then res_dns=$(resolvectl dns \"$device\" 2>/dev/null | sed -E 's/^[^:]+://'); if [ -n \"$res_dns\" ]; then echo \"RESOLVECTL.DNS:$res_dns\"; fi; res_global=$(resolvectl dns 2>/dev/null | awk -F: '$1 ~ /^Global/ {print $2}'); if [ -n \"$res_global\" ]; then echo \"RESOLVECTL.DNS:$res_global\"; fi; fi; if [ -f /run/systemd/resolve/resolv.conf ]; then sys_dns=$(awk '$1 == \"nameserver\" && $2 != \"127.0.0.53\" {print $2}' /run/systemd/resolve/resolv.conf | tr '\\n' ' '); if [ -n \"$sys_dns\" ]; then echo \"RESOLV.DNS:$sys_dns\"; fi; fi; if [ -f /etc/resolv.conf ]; then sys_dns=$(awk '$1 == \"nameserver\" && $2 != \"127.0.0.53\" {print $2}' /etc/resolv.conf | tr '\\n' ' '); if [ -n \"$sys_dns\" ]; then echo \"RESOLV.DNS:$sys_dns\"; fi; fi; gw=$(ip route show default 2>/dev/null | awk '/default via/{print $3; exit}'); if [ -n \"$gw\" ] && [ \"$gw\" != \"0.0.0.0\" ] && command -v dig >/dev/null 2>&1; then router_up=$(dig +short +time=1 +tries=1 \"@$gw\" TXT whoami.ds.akahelp.net 2>/dev/null | awk -F'\"' '/\"ns\"/{for (i=1; i<=NF; i++) if ($i ~ /^[0-9a-fA-F:.]+$/ && $i !~ /^[.]+$/) {print $i; exit}}'); if [ -z \"$router_up\" ]; then router_up=$(dig +short +time=1 +tries=1 \"@$gw\" TXT o-o.myaddr.l.google.com 2>/dev/null | tr -d '\"' | awk '/^[0-9a-fA-F:.]+$/ {print $1; exit}'); fi; if [ -z \"$router_up\" ]; then router_up=$(dig +short +time=1 +tries=1 \"@$gw\" A whoami.akamai.net 2>/dev/null | awk '/^[0-9.]+$/ {print $1; exit}'); fi; if [ -n \"$router_up\" ]; then echo \"ROUTER.UPSTREAM:$router_up\"; ptr=$(dig +short +time=1 +tries=1 -x \"$router_up\" 2>/dev/null | head -n 1); if [ -n \"$ptr\" ]; then echo \"ROUTER.UPSTREAM_PTR:$ptr\"; fi; rev=$(echo \"$router_up\" | awk -F. '{print $4\".\"$3\".\"$2\".\"$1}'); as_raw=$(dig +short +time=1 +tries=1 TXT \"${rev}.origin.asn.cymru.com\" 2>/dev/null | tr -d '\"' | head -n 1); asn=$(echo \"$as_raw\" | awk -F'|' '{gsub(/ /, \"\", $1); print $1}'); if [ -n \"$asn\" ]; then as_name=$(dig +short +time=1 +tries=1 TXT \"AS${asn}.asn.cymru.com\" 2>/dev/null | tr -d '\"' | head -n 1 | awk -F'|' '{print $NF}' | sed 's/^[ ]*//'); if [ -n \"$as_name\" ]; then echo \"ROUTER.UPSTREAM_AS:$as_name\"; fi; fi; fi; pc_up=$(dig +short +time=1 +tries=1 TXT whoami.ds.akahelp.net 2>/dev/null | awk -F'\"' '/\"ns\"/{for (i=1; i<=NF; i++) if ($i ~ /^[0-9a-fA-F:.]+$/ && $i !~ /^[.]+$/) {print $i; exit}}'); if [ -z \"$pc_up\" ]; then pc_up=$(dig +short +time=1 +tries=1 TXT o-o.myaddr.l.google.com 2>/dev/null | tr -d '\"' | awk '/^[0-9a-fA-F:.]+$/ {print $1; exit}'); fi; if [ -n \"$pc_up\" ]; then echo \"PC.UPSTREAM:$pc_up\"; pc_ptr=$(dig +short +time=1 +tries=1 -x \"$pc_up\" 2>/dev/null | head -n 1); if [ -n \"$pc_ptr\" ]; then echo \"PC.UPSTREAM_PTR:$pc_ptr\"; fi; fi; fi; fi"]
        stdout: StdioCollector {
            onStreamFinished: {
                let networkInterface = "";
                let ipAddress = "";
                let gateway = "";
                let macAddress = "";
                let pcDnsList = [];
                let resolvedDnsList = [];
                let routerDnsList = [];
                let dhcpDomain = "";
                let routerUpstreamIp = "";
                let routerUpstreamPtr = "";
                let routerUpstreamAs = "";
                let pcUpstreamIp = "";
                let pcUpstreamPtr = "";

                if (text && text.trim().length > 0) {
                    for (const line of text.trim().split("\n")) {
                        const separator = line.indexOf(":");
                        if (separator < 0) continue;

                        const key = line.slice(0, separator).trim();
                        const value = line.slice(separator + 1).trim();

                        if (key === "GENERAL.DEVICE") {
                            networkInterface = value;
                        } else if (key === "GENERAL.HWADDR") {
                            macAddress = value;
                        } else if (key.startsWith("IP4.ADDRESS") && ipAddress === "") {
                            ipAddress = value.split("/")[0];
                        } else if (key === "IP4.GATEWAY" && value && value !== "0.0.0.0") {
                            gateway = value;
                        } else if (key === "IP6.GATEWAY" && !gateway && value) {
                            gateway = value;
                        } else if (key.startsWith("IP4.DNS") || key.startsWith("IP6.DNS")) {
                            const cleaned = root.cleanDnsIp(value);
                            if (cleaned && cleaned !== "127.0.0.53" && !pcDnsList.includes(value)) {
                                pcDnsList.push(value);
                            }
                        } else if (key === "RESOLVECTL.DNS" || key === "RESOLV.DNS") {
                            for (const s of value.split(/\s+/)) {
                                const cleaned = root.cleanDnsIp(s);
                                if (cleaned && cleaned !== "127.0.0.53" && !resolvedDnsList.includes(s)) {
                                    resolvedDnsList.push(s);
                                }
                            }
                        } else if (key === "ROUTER.UPSTREAM") {
                            routerUpstreamIp = value;
                        } else if (key === "ROUTER.UPSTREAM_PTR") {
                            routerUpstreamPtr = value;
                        } else if (key === "ROUTER.UPSTREAM_AS") {
                            routerUpstreamAs = value;
                        } else if (key === "PC.UPSTREAM") {
                            pcUpstreamIp = value;
                        } else if (key === "PC.UPSTREAM_PTR") {
                            pcUpstreamPtr = value;
                        } else if (key.startsWith("DHCP4.OPTION") || key.startsWith("DHCP6.OPTION")) {
                            const eq = value.indexOf("=");
                            if (eq >= 0) {
                                const optKey = value.slice(0, eq).trim();
                                const optVal = value.slice(eq + 1).trim();
                                if (optKey === "domain_name_servers" || optKey === "dhcp6_name_servers") {
                                    for (const s of optVal.split(/\s+/)) {
                                        if (s && !routerDnsList.includes(s)) {
                                            routerDnsList.push(s);
                                        }
                                    }
                                } else if (optKey === "domain_name") {
                                    dhcpDomain = optVal;
                                }
                            }
                        }
                    }

                    const isLocalOrGateway = (ipStr) => {
                        const c = root.cleanDnsIp(ipStr);
                        if (!c || c === "127.0.0.53") return true;
                        if (gateway && c === gateway.toLowerCase()) return true;
                        return false;
                    };

                    const candidatePool = [...resolvedDnsList, ...pcDnsList];
                    const customCandidates = candidatePool.filter(s => !isLocalOrGateway(s));

                    let finalPcDnsList = [];
                    if (customCandidates.length > 0) {
                        for (const s of customCandidates) {
                            if (!finalPcDnsList.includes(s)) finalPcDnsList.push(s);
                        }
                    } else if (resolvedDnsList.length > 0) {
                        finalPcDnsList = [...resolvedDnsList];
                    } else if (pcDnsList.length > 0) {
                        finalPcDnsList = [...pcDnsList];
                    } else if (gateway) {
                        finalPcDnsList = [gateway];
                    }

                    pcDnsList = finalPcDnsList;

                    let finalRouterDnsList = [];
                    if (routerUpstreamIp) {
                        finalRouterDnsList.push(routerUpstreamIp);
                    } else {
                        const customRouterDhcp = routerDnsList.filter(s => !isLocalOrGateway(s));
                        if (customRouterDhcp.length > 0) {
                            finalRouterDnsList = customRouterDhcp;
                        } else if (gateway && gateway !== "0.0.0.0") {
                            finalRouterDnsList.push(gateway);
                        }
                    }
                    routerDnsList = finalRouterDnsList;
                }

                const routerUpstreamProvider = routerUpstreamIp ? root.getDnsProvider(routerUpstreamIp, "", "", routerUpstreamPtr, "", routerUpstreamAs) : "";
                const pcUpstreamProvider = pcUpstreamIp ? root.getDnsProvider(pcUpstreamIp, "", "", pcUpstreamPtr, routerUpstreamProvider) : routerUpstreamProvider;

                root.networkInterface = networkInterface;
                root.ipAddress = ipAddress;
                root.gateway = gateway;
                root.macAddress = macAddress;
                root.pcDnsServers = pcDnsList;
                root.routerDnsServers = routerDnsList;
                root.pcDns = root.formatDnsList(pcDnsList, gateway, dhcpDomain, {}, pcUpstreamProvider);
                root.routerDns = root.formatDnsList(routerDnsList, gateway, dhcpDomain, {}, routerUpstreamProvider, routerUpstreamAs);
                print("[Network] Details updated -> PC DNS:", root.pcDns, "| Router DNS:", root.routerDns);
            }
        }
    }

    Process {
        id: updatePublicIp
        running: true
        command: ["curl", "-fsS", "--max-time", "5", "https://api.ipify.org"]
        stdout: StdioCollector {
            onStreamFinished: {
                const candidate = text.trim();
                root.publicIpAddress = /^[0-9a-fA-F:.]+$/.test(candidate)
                    ? candidate
                    : "";
            }
        }
    }

    Process {
        id: wifiStatusProcess
        command: ["nmcli", "radio", "wifi"]
        Component.onCompleted: running = true
        environment: ({
            LANG: "C",
            LC_ALL: "C"
        })
        stdout: StdioCollector {
            onStreamFinished: {
                root.wifiEnabled = text.trim() === "enabled";
            }
        }
    }

    Process {
        id: getNetworks
        running: true
        command: ["nmcli", "-g", "ACTIVE,SIGNAL,FREQ,SSID,BSSID,SECURITY", "d", "w"]
        environment: ({
            LANG: "C",
            LC_ALL: "C"
        })
        stdout: StdioCollector {
            onStreamFinished: {
                const PLACEHOLDER = "STRINGWHICHHOPEFULLYWONTBEUSED";
                const rep = new RegExp("\\\\:", "g");
                const rep2 = new RegExp(PLACEHOLDER, "g");

                const allNetworks = text.trim().split("\n").map(n => {
                    const net = n.replace(rep, PLACEHOLDER).split(":");
                    return {
                        active: net[0] === "yes",
                        strength: parseInt(net[1]),
                        frequency: parseInt(net[2]),
                        ssid: net[3],
                        bssid: net[4]?.replace(rep2, ":") ?? "",
                        security: net[5] || ""
                    };
                }).filter(n => n.ssid && n.ssid.length > 0);

                // Group networks by SSID and prioritize connected ones
                const networkMap = new Map();
                for (const network of allNetworks) {
                    const existing = networkMap.get(network.ssid);
                    if (!existing) {
                        networkMap.set(network.ssid, network);
                    } else {
                        // Prioritize active/connected networks
                        if (network.active && !existing.active) {
                            networkMap.set(network.ssid, network);
                        } else if (!network.active && !existing.active) {
                            // If both are inactive, keep the one with better signal
                            if (network.strength > existing.strength) {
                                networkMap.set(network.ssid, network);
                            }
                        }
                        // If existing is active and new is not, keep existing
                    }
                }

                const wifiNetworks = Array.from(networkMap.values());

                const rNetworks = root.wifiNetworks;

                const destroyed = rNetworks.filter(rn => !wifiNetworks.find(n => n.frequency === rn.frequency && n.ssid === rn.ssid && n.bssid === rn.bssid));
                for (const network of destroyed)
                    rNetworks.splice(rNetworks.indexOf(network), 1).forEach(n => n.destroy());

                for (const network of wifiNetworks) {
                    const match = rNetworks.find(n => n.frequency === network.frequency && n.ssid === network.ssid && n.bssid === network.bssid);
                    if (match) {
                        match.lastIpcObject = network;
                    } else {
                        rNetworks.push(apComp.createObject(root, {
                            lastIpcObject: network
                        }));
                    }
                }
            }
        }
    }

    Component {
        id: apComp

        WifiAccessPoint {}
    }
}
