# ASUS K42J — Snow Leopard 10.6 ISO Auto-Build

This repository automates validation and conversion of a **user-supplied,
legally obtained, complete Mac OS X 10.6 installer DVD image** into an ISO
artifact using a GitHub-hosted macOS runner and Apple's `hdiutil`.

## Important limitations

- "K42J" identifies a laptop family, not one guaranteed hardware configuration.
- This workflow creates a clean installer-disc ISO. It does **not** make the
  ISO PC-bootable by itself and does not install Chameleon/Clover/OpenCore.
- It does not patch Apple files, remove installer packages, or inject AMD/ATI
  graphics drivers.
- "Slim" here means a clean build with no extra payloads. Removing components
  from the original installer can break installation and is intentionally not
  attempted.
- A successful ISO build does not guarantee that Snow Leopard will boot or
  have graphics acceleration on the target laptop.

## 1. Configure the repository

1. Create a GitHub repository and upload these project files.
2. Open **Settings → Secrets and variables → Actions → New repository secret**.
3. Add `MACOS_INSTALLER_URL`: a direct HTTPS URL to your own legally obtained
   full DVD image (`.dmg`, `.cdr`, or `.iso`). The URL must be accessible to
   GitHub Actions without an interactive login.
4. Optional: add `INSTALLER_SHA256` containing the expected SHA-256 checksum
   of the downloaded source image.
5. Do not commit the installer image or access tokens to the repository.

## 2. Start the build

Open **Actions → Build Snow Leopard ISO → Run workflow**.
Keep the default filename `SnowLeopard.dmg`, or enter the exact filename and
extension expected for the download. The workflow downloads the source,
validates it, converts DMG/CDR to an optical-disc ISO, verifies the result,
and uploads the ISO as an Actions artifact.

The artifact is retained for 7 days. Download it from the completed workflow
run's **Artifacts** section.

## 3. What "minimal" means in this starter

The original Apple installer contents are preserved. The output is not
stripped of frameworks, packages, language resources, or drivers. That kind
of removal can make the installer fail and cannot be selected safely without
testing the exact installer build and target hardware.

## 4. Hardware information needed before Hackintosh-specific work

Collect the exact submodel (for example, the suffix printed on the underside),
CPU model, GPU model and PCI ID, Wi-Fi chipset, Ethernet chipset, and BIOS
mode/settings. "AMD" alone is not enough to choose an ATI/AMD driver. Some
K42J reviews document an NVIDIA/Intel Optimus configuration, while K42-series
machines also appear with ATI Mobility Radeon graphics; do not assume the
same driver applies to every K42J.

The included `config/hardware.env.example` is a place to record verified
hardware information.

## 5. Troubleshooting

- **Secret missing:** add `MACOS_INSTALLER_URL` in repository Actions secrets.
- **404/403 from curl:** the URL is not a direct downloadable file or requires
  an interactive session.
- **SHA-256 mismatch:** verify the source file and the checksum; do not disable
  the check just to force an unknown image through.
- **hdiutil verification failure:** obtain a complete, intact DVD image.
- **ISO builds but laptop will not boot:** expected for this starter; a
  separate, legally sourced and compatible legacy PC bootloader/configuration
  is required. The workflow does not claim PC bootability.

## License and provenance

The scripts in this repository are provided as a small automation example.
You are responsible for ensuring that the installer image and any added
third-party components are used in accordance with their licenses and
applicable terms.


## ASUS K42J / ATI Mobility Radeon HD 5470 profile

The project includes a *profile only* for ATI Mobility Radeon HD 5470:
- Candidate PCI ID: `1002:68E0` (verify on the actual laptop).
- Historical community reports describe some HD 5470 systems working with
  Snow Leopard 10.6.8-era ATI drivers, but connector layout and subsystem IDs
  differ. A reported framebuffer name is not a universal setting.
- This workflow intentionally does not patch `ATI5000Controller.kext`,
  inject device IDs, or force a framebuffer. First build and boot-test the
  clean installer; then collect the exact PCI subsystem ID and video BIOS /
  connector information before considering a separate reversible driver test.

The workflow also emits `BUILD-REPORT.txt` with the target profile and ISO hash.


## Launch from Windows

The Windows PC is the control device; the actual ISO conversion runs on a
GitHub-hosted macOS Intel runner because the script uses Apple's `hdiutil`.
This is not a local Windows compile.

1. Install GitHub CLI on Windows and sign in using `gh auth login`.
2. In the GitHub repository, add the Actions secret `MACOS_INSTALLER_URL`
   pointing to your own lawful, complete installer image. Optionally add
   `INSTALLER_SHA256`.
3. Keep this workflow on the repository's default branch.
4. Open PowerShell in the project folder and run:
   `.\windows-build.ps1`
5. Enter the repository as `owner/name`. The script dispatches the workflow.
6. Open the repository's Actions tab, open the completed run, and download
   the `ASUS-K42J-Snow-Leopard-ISO` artifact.

The build report labels the target as ASUS K42J / ATI Mobility Radeon HD 5470.
That label is metadata only. The workflow converts and verifies the supplied
installer image; it does not create a PC bootloader or inject AMD graphics
drivers, and it does not claim a bootable Hackintosh installer.
