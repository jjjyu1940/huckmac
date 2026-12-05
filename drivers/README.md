# Drivers / kexts

Do not place random kext bundles here. K42J variants can use different GPUs,
wireless cards, and Ethernet controllers.

Before adding a driver, identify the exact PCI vendor/device IDs from the
machine's firmware/hardware inventory. Keep third-party kernel extensions
separate from Apple's installer payload and document the source and license
for every component.

This starter project deliberately does not inject graphics patches or
third-party bootloaders into the Apple installer image.
