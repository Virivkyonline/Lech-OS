#
# Copyright (C) 2026 The LECH OS Project
# SPDX-License-Identifier: Apache-2.0
#
# LECH OS for the Pixel 9 (tokay) – full build with own vendor, boot and vbmeta images (task E2-11b).
#
# The device support comes from GrapheneOS (ADR-0002, manifests/lech-pixel.xml): adevtool generates
# vendor/google_devices/tokay from the stock factory image of Google (vendor files, firmware, overlays and the
# IMS of the Pixel for SMS and VoLTE), the device makefiles are part of adevtool (vendor/adevtool/config/mk)
# and the kernel is the prebuilt one of GrapheneOS (device/google/caimito-kernels/6.1).
# tools/etapa2/12-priprav-pixel.sh prepares all of this, tools/etapa2/12-zostav-pixel.sh builds the product.
#
# Note: do not put comments at the end of assignment lines - make keeps the spaces before "#".

ifeq ($(wildcard vendor/google_devices/tokay/tokay.mk),)
$(error LECH OS: chýba vendor/google_devices/tokay - spustite tools/etapa2/12-priprav-pixel.sh)
endif

# Kernel of the Pixel 9 family. GrapheneOS names the directory with its release flag RELEASE_KERNEL_TOKAY_DIR,
# which AOSP does not have; the adevtool device makefile only sets these when they are still undefined (?=).
# LECH_BARE=true (environment): only the GrapheneOS device product with the LECH OS keys and version, to find
# out whether the base or the LECH OS additions keep the phone from starting (14. 11. 2026).
ifneq ($(LECH_BARE),true)
TARGET_KERNEL_DIR := device/google/caimito-kernels/6.1/grapheneos
# The kernel package has no kernel-headers directory (adevtool would point there) and Soong reports a missing
# source path as an error. All vendor modules are prebuilt from the stock image, so no kernel headers are needed:
# empty, as on Cuttlefish.
TARGET_BOARD_KERNEL_HEADERS :=

# Development build: the generic ARMv8-A target of the LECH OS GSI instead of ARMv9 with memory tagging (MTE),
# so the system already compiled for the GSI is reused (patches/vendor/adevtool/0002). Release builds: false.
LECH_PIXEL_GENERIC_CPU := true
endif


# Verified boot (E2-12): vbmeta - the hashes of boot, init_boot, vendor_boot, vendor_kernel_boot, dtbo, pvmfw and the
# hash trees of system, system_ext, product, vendor, system_dlkm, vendor_dlkm - is signed with the LECH OS AVB key
# instead of the public AOSP test key (external/avb/test/data/testkey_rsa4096.pem, public key sha1 2597c218...).
# Its public part is flashed into the phone as avb_custom_key before the bootloader is locked
# (tools/etapa2/11-pixel.sh zamknut). The key is created and copied by tools/etapa2/06-zostav-lech.sh.
ifeq ($(wildcard vendor/lech-keys/test/avb.pem),)
$(error LECH OS: chýba kľúč AVB vendor/lech-keys/test/avb.pem - spustite tools/etapa2/06-zostav-lech.sh --len-skopirovat)
endif
BOARD_AVB_ALGORITHM := SHA256_RSA4096
BOARD_AVB_KEY_PATH := vendor/lech-keys/test/avb.pem

# Mainline modules from source, so the LECH patches in packages/modules apply (as in lech_gsi_arm64.mk).
# The release configuration is cp2a (tools/etapa2/12-zostav-pixel.sh): vendor API level 202604 of the stock
# vendor files.
ifneq ($(LECH_BARE),true)
MODULE_BUILD_FROM_SOURCE := true

# eSIM. On the plain AOSP line the eSIM apps of Google are left out (patches/vendor/adevtool/0004), so the device
# does not announce the feature either (vendor/lech/config/sysconfig/lech-no-esim.xml). On the GrapheneOS base
# (ADR-0012, recognised by packages/apps/GmsCompat) the eSIM apps are part of the vendor module and stay disabled
# until the user turns on "eSIM support" in Network & internet, so the feature is announced there: with the
# sysconfig file the SIM screen offered no way to add an eSIM (owner, 15. 11. 2026). What these apps contact
# belongs to the privacy audit of the new base.
ifeq ($(wildcard packages/apps/GmsCompat),)
PRODUCT_COPY_FILES += \
    vendor/lech/config/sysconfig/lech-no-esim.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/lech-no-esim.xml
endif

# Browser and WebView Vanadium of GrapheneOS (E3-01, ADR-0011; external/vanadium from manifests/lech-pixel.xml)
# instead of the AOSP WebView of June 2026 and its test shell Browser2: LechVanadium overrides both, and
# LechVanadiumOverlay makes Vanadium the WebView provider and the default browser (vendor/lech/vanadium).
# Pixel 9 has no 32-bit apps: the arm64 variants.
PRODUCT_PACKAGES += \
    TrichromeWebView \
    TrichromeChrome \
    LechVanadium \
    LechVanadiumOverlay \

# PDF viewer of GrapheneOS (PdfViewerGOS, MIT, prebuilt signed by GrapheneOS, manifests/lech-pixel.xml): renders the
# PDF files LECH PDF opens (docs/17-chyba-oproti-androidu.md). The calculator is LechKalkulacka (own app).
PRODUCT_PACKAGES += \
    PdfViewerGOS \

# System updater of the base (app.seamlessupdate.client; in the base only with OFFICIAL_BUILD=true, media_system.mk):
# asks the update server of LECH OS (https://aktualizacie.lechstav.sk/, patches-gos/packages/apps/Updater 0001,
# tools/server/aktualizacie). Since 0.6.23-dev.
PRODUCT_PACKAGES += \
    Updater \

# App store F-Droid (owner, 12. 11. 2026): downloaded and verified (publisher's certificate) before every build by
# tools/etapa2/tretie_aplikacie.py into vendor/lech/tretie; absent when no verified copy exists.
-include vendor/lech/tretie/tretie.mk

# Own apps of LECH OS in the LECH OS design (stage 3, vendor/lech/aplikacie): LechKontakty replaces the AOSP
# Contacts, LechGaleria the AOSP Gallery2 (both by overrides in their Android.bp). LechSubory and LechNastavenia
# sit beside DocumentsUI and Settings, which stay as the system file picker and the settings screens; their
# launcher entries are hidden (patches/packages/apps/Launcher3 0002). LechDialerOverlay: Slovak texts the Dialer lacks.
# LechSpravy replaces the AOSP Messaging and is the default SMS app (LechSmsOverlay); LechHodiny the DeskClock,
# LechKalendar the AOSP Calendar, LechFotoaparat the AOSP Camera2. LechKalkulacka replaces the AOSP calculator (ExactCalculator). LechPdf is the PDF library; PDF files open in the
# PDF viewer of GrapheneOS (PdfViewerGOS, sandboxed WebView), whose launcher entry is hidden (Launcher3 0002).
PRODUCT_PACKAGES += \
    LechKontakty \
    LechGaleria \
    LechSubory \
    LechNastavenia \
    LechSpravy \
    LechHodiny \
    LechKalendar \
    LechFotoaparat \
    LechPdf \
    LechKalkulacka \
    LechSmsOverlay \
    LechDialerOverlay \

endif

# Gate 1 test only: an update that does not start, to check the automatic return to the previous slot
# (tools/etapa2/12-zostav-pixel.sh --chybna sets LECH_TEST_BROKEN_UPDATE; vendor/lech/config/init/init.lech-test-chybna.rc).
ifeq ($(LECH_TEST_BROKEN_UPDATE),true)
PRODUCT_COPY_FILES += \
    vendor/lech/config/init/init.lech-test-chybna.rc:$(TARGET_COPY_OUT_PRODUCT)/etc/init/init.lech-test-chybna.rc \

endif

# Three navigation buttons by default (owner, 14. 11. 2026). The GrapheneOS base (ADR-0012) starts with gestures:
# OverlayManagerService enables the overlays named in this property for a new user ("Default overlays:
# com.android.internal.systemui.navbar.gestural" in dumpsys overlay on the Pixel 9). Set before the products are
# inherited. The base sets the gesture overlay in build/make/target/product/aosp_product.mk; there it is made an
# optional default (patches-gos/build/make 0001), else the build fails with "found duplicate sysprop assignments".
# The user can still choose gestures in Settings.
PRODUCT_PRODUCT_PROPERTIES += \
    ro.boot.vendor.overlay.theme=com.android.internal.systemui.navbar.threebutton

$(call inherit-product, vendor/google_devices/tokay/tokay.mk)
$(call inherit-product, vendor/lech/config/common.mk)

PRODUCT_NAME := lech_tokay
PRODUCT_DEVICE := tokay
PRODUCT_BRAND := LECH
PRODUCT_MANUFACTURER := LECH
PRODUCT_MODEL := LECH-PHONE
