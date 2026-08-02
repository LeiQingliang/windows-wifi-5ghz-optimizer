# Compatibility

## Design target

- Windows 10 and Windows 11 desktop editions.
- Windows PowerShell 5.1 with the built-in NetAdapter and CIM modules.
- A connected physical WiFi adapter that is the current Windows Internet path.
- A driver that exposes a uniquely recognizable preferred-band enum.

## Expected behavior by capability

| Environment | Behavior |
| --- | --- |
| Recognized 5 GHz preference | Set, restart and verify |
| Already prefers 5 GHz | Report success without rewriting |
| Ambiguous or unknown OEM enum | Skip the band setting |
| Traditional sleep and one exact power WMI instance | Disable “computer may turn off this device,” then verify |
| Modern Standby or uncertain power capability | Skip the power setting |
| Ethernet/VPN is the default Internet path | Refuse to select a WiFi adapter |
| Metered, roaming or limited connection | Skip download samples |
| No change is needed or safe | Report only; do not create a recovery snapshot |

## Not currently verified

- Windows S mode.
- Systems restricted by WDAC, AppLocker, constrained language or enterprise policy.
- End-of-life Windows 10 builds.
- ARM64 Windows, LTSC-specific configurations and unusual USB/virtual adapters.
- Every vendor localization and every OEM driver version.

GitHub-hosted CI uses Windows Server runner images. It validates Windows PowerShell 5.1 parsing, native bootstrap behavior and simulations, but it cannot represent physical Windows 10/11 WiFi hardware.

## Reporting compatibility

Use the compatibility issue form and provide the Release version, Windows build, display language, adapter model and driver version. Do not publish SSIDs, MAC addresses, IP addresses or full PnP instance IDs.
