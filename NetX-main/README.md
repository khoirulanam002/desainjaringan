# NetX - Premium Network Diagnostics & Analysis

[![Flutter Version](https://img.shields.io/badge/Flutter-^3.9.0-blue.svg)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![GitHub Repository](https://img.shields.io/badge/GitHub-Repository-blue?logo=github)](https://github.com/antoniorenaldy24/NetX)

**NetX** is a premium, high-performance network diagnostics and analysis application built with Flutter. Inspired by the Swiss International Typographic Style, it features a clean layout, a responsive dotted grid background, and real-time interactive geometric animations.

---

## 🚀 Key Features

*   **Network Analyzer**: Displays current Wi-Fi status in real-time, including SSID, BSSID, local Gateway IP, frequency, signal strength, and connection status.
*   **Subnet Device Scanner**: Automatically discovers active devices connected to the local Wi-Fi subnet using a highly concurrent background scanner.
*   **High-Speed Test Engine**: Benchmarks network latency (Ping & Jitter), download speed, and upload speed using Singapore CDN servers for maximum reliability in Southeast Asia.
*   **Interactive Dotted Grid**: Features a reactive Swiss dot-grid background that magnetically warps around user touches and spawns flowing blue data packet pulses traversing the grid lines.
*   **On-Launch Location Rationale**: Checks for required permissions on startup and provides a beautifully designed editorial explanation before requesting system location dialogs.

---

## ⚙️ Logic Flow & Architecture

### 1. State Management (Riverpod)
The application leverages **Riverpod** for reactive state updates. Side effects, network status streams, and scanner processes are divided into isolated, testable providers, ensuring clean separation between the presentation layer and data services.

### 2. Subnet Device Scanner Flow
1.  **IP Range Identification**: Reads the device's gateway IP (e.g., `192.168.1.1`) and generates the `/24` subnet IP range (`192.168.1.1` to `192.168.1.254`).
2.  **Isolate Swarm Probing**: Spawns a background Dart `Isolate` (worker thread) to probe all 254 host addresses in parallel using 25 concurrent connections. It tests common TCP ports (e.g., `80`, `443`, `22`, `8080`).
3.  **Reverse DNS Lookup**: For every responding IP, the worker isolate triggers a best-effort reverse DNS query (`InternetAddress.reverse()`) with a 600ms timeout to retrieve hostname labels (e.g., `iPad-Reno.local`).
4.  **UI Streaming**: Discovered hosts are immediately streamed back to the UI in real-time.

```mermaid
graph TD;
    A[Start Scan] --> B[Get Gateway IP];
    B --> C[Spawn Isolate Worker];
    C --> D[Scan 254 Hosts in Parallel];
    D --> E{Port Responding?};
    E -- Yes --> F[Trigger Reverse DNS lookup];
    E -- No --> G[Mark offline];
    F --> H[Stream IP & Hostname to UI];
```

### 3. Speed Test Engine Flow
*   **Latency Phase**: Establishes 10 sequential TCP socket connections to `speed.cloudflare.com:443` to determine average Ping and Jitter values.
*   **Download Phase**: 
    - Downloads a 100MB payload from **Vultr Singapore** (`https://sgp-ping.vultr.com/vultr.com.100MB.bin`) using a **single-connection stream** (`ResponseType.stream` via Dio). Single-connection prevents triggering server-side WAF rate limits (HTTP 429).
    - Measures throughput over a fixed **6-second window**.
    - Discards the first 1.5 seconds (warmup) to ignore initial TCP slow-start and transient spikes.
    - Applies a smoothed exponential moving average (alpha = 0.20) for consistent graphs.
    - Gracefully aborts socket connections immediately when the timer finishes using cancellation tokens, releasing system sockets.
*   **Upload Phase**:
    - Generates a 1MB dummy byte buffer and uploads it repeatedly to `https://speed.cloudflare.com/__up` using 3 parallel upload workers.
    - Measures upload speed over a fixed **5-second window**, ignoring the first 1.0 second of slow-start.
    - Cancels active HTTP POST streams instantly on completion to free up bandwidth.

---

## ⚠️ Known Limitations & Hardware Constraints

Due to mobile operating system security models, the application operates under the following constraints:

1.  **No MAC Address / Manufacturer Detection**:
    *   *Constraint*: Starting with Android 10, Google restricted access to `/proc/net/arp` and blocked non-system applications from reading the MAC address table to prevent unique device tracking.
    *   *Behavior*: All scanned devices will display a placeholder MAC address (`00:00:00:00:00:00` or blank), and OUI manufacturer lookup databases cannot be queried.
    *   *Mitigation*: NetX uses best-effort **reverse DNS resolution** to lookup device hostnames (e.g., `DESKTOP-MAIN.local`), helping users identify their devices.
2.  **Mandatory Location Permission for Wi-Fi SSID**:
    *   *Constraint*: Google classifies Wi-Fi SSID and BSSID access as location-identifying data because they can be matched against public beacon databases to track physical locations.
    *   *Behavior*: If location permission (`ACCESS_FINE_LOCATION`) is denied, the Android OS will report the network SSID as `<unknown ssid>` or empty.
    *   *Mitigation*: NetX implements a clear startup rationale screen to explain this behavior before triggering the system prompt.

---

## 📦 Core Libraries Used

*   [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod): Reactive state container. Fully upgraded to Riverpod v3 lifecycle assert compliance (avoids provider invalidation crashes).
*   [`connectivity_plus`](https://pub.dev/packages/connectivity_plus): Checks for connection changes (cellular vs Wi-Fi).
*   [`network_info_plus`](https://pub.dev/packages/network_info_plus): Retrieves gateway IP, SSID, and subnets.
*   [`dio`](https://pub.dev/packages/dio): Advanced HTTP client supporting streams, cancel tokens, progress tracking, and robust connection timeouts.
*   [`permission_handler`](https://pub.dev/packages/permission_handler): Handles requesting and validating location access.
*   [`fl_chart`](https://pub.dev/packages/fl_chart): Renders high-fidelity, real-time download and upload throughput curves.

---

## 🛠️ Build and Setup Instructions

### Prerequisites
*   Flutter SDK: `^3.9.0`
*   Android SDK / Gradle wrapper configured

### Installation
1.  Clone the repository:
    ```bash
    git clone https://github.com/antoniorenaldy24/NetX.git
    cd NetX
    ```
2.  Install dependencies:
    ```bash
    flutter pub get
    ```
3.  Generate Android Launcher Icons:
    ```bash
    dart run flutter_launcher_icons
    ```
4.  Run the application on a connected device:
    ```bash
    flutter run
    ```

---

## 📜 License
This project is licensed under the MIT License - see the LICENSE file for details.
