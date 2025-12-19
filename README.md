# Gigabyte IT5711 RGB Lighting Controller Manual Firmware Update

This repository documents a reliable workaround for Gigabyte motherboards whose IT5711 RGB controller refuses to update with the official `ITESHFU.exe` utility. 
The bundled executable often aborts with messages such as -"can't find the same IS as FW in multiple BIN files", leaving the CPU debug LED lit after POST, 
ARGB headers dark, and Gigabyte Control Center (GCC) unable to detect lighting hardware. The provided `Flash_modified.bat` script performs the firmware flash 
manually so ARGB lighting—and GCC/other controller apps—work again.

## Symptoms
- CPU POST/debug LED stays on even though system POST successfully and Windows boots normally.
- All ARGB devices connected to the motherboard don't work.
- Gigabyte Control Centre(GCC) or any RGB/ARGB utility no longer lists the motherboard lighting controller.
- Running Gigabyte's "GIGABYTE IT5711 RGB lighting controller firmware upgrade package" completes instantly or fails with the mismatch error noted above, providing no fix.

## What This Fix Does
`Flash_modified.bat` replicates the official process without the buggy wrapper. It:
1. Terminates monitoring apps (CPU-Z, GPU-Z, AIDA64, HWiNFO, GCC, etc.) to free I²C resources.
2. Prints safety warnings and confirms administrator privileges.
3. Validates required tools (`ITERHPGen.exe`, `devcon.exe`, BIN firmware set).
4. Runs the correct sequence of `ITERHPGen.exe` commands to enter flash mode, write the firmware, and read back versions for single- or dual-controller boards.
5. Forces Windows to rescan USB devices so the refreshed controller enumerates immediately.

## Prerequisites
- Windows session with administrative privileges.
- Gigabyte motherboard using the IT5711 RGB controller.
- Gigabyte firmware package (download from **Motherboard Support → Utility → GIGABYTE IT5711 RGB lighting controller firmware upgrade package**).
  - Note: As it just provides a workaround to install teh firmware, it may work for other Gigabyte lightning controller firmwares as well.
- `Flash_modified.bat`, `ITERHPGen.exe`, `devcon.exe`, and the `5711_*.bin` images in the same folder (this repo).

## Preparation
1. Download the official Gigabyte firmware package and extract it.
2. Open the extracted folder, select every file, and copy them.
3. Navigate to `ITESHFU_v4.1.23_5711_FWUPD_fix` (this folder) and paste the files **without** replacing existing items. Keeping the updated BIN files plus the 
custom script is critical.
4. Close every hardware monitoring or RGB control program manually if it is still running.

## Flashing Steps
1. Right-click `Flash_modified.bat` and choose **Run as administrator**.
2. Read the safety prompts, then press any key to continue when ready.
3. Watch the numbered stages:
   - Conflicting processes terminate.
   - I²C bus availability is validated. If you see an I²C conflict warning, close any lingering monitoring apps and rerun the script.
   - Firmware commands execute. Dual-controller boards show two flash/write cycles; single-controller boards show one.
4. Windows will play the familiar USB toggle sound when the refreshed device enumerates.
5. When the script finishes, it instructs Device Manager (via `devcon.exe`) to rescan USB devices.

## Verifying Success
- `LogResult.txt` (in this same directory) should contain `PASS` at the end of the run.
- Reboot the PC. The CPU debug LED should turn off once POST completes, and ARGB lighting should initialize automatically.
- Gigabyte Control Center or any ARGB utility should now detect the motherboard controller and allow normal lighting control.

## RGB Back
These photos confirm the controller works after flashing.

![ARGB lighting restored](rgbs back.jpeg)

## Screenshot showing script execution

![Gigabyte Control Center screenshot](Screenshot 2025-12-18 224957.png)

## Troubleshooting
- **Script complains about missing files**: Confirm you pasted the official package contents into this folder and chose "Skip" when prompted to overwrite modified files.
- **I²C resource conflict**: Close every hardware monitor, RGB app, or system info tool. Reboot if unsure, then rerun the script before opening anything else.
- **No USB toggle sound or devices still missing**: Manually run `devcon.exe rescan` from an elevated prompt, or reboot once more.
- **`LogResult.txt` lacks PASS**: Review the command output in the console for the first error. Capture the log before running again.

## Disclaimer
This script replicates Gigabyte's published flashing flow but bypasses their GUI. Use it only if you understand the risks of firmware updates. Proceed on a stable power source and avoid interruptions. 
You assume responsibility for your hardware. If something goes wrong you can always re-install the BIOS firmware from Gigabyte's website to restore system functionality.
