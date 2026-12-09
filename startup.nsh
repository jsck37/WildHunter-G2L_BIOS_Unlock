@echo -off
cls
echo "================================================"
echo "    SREP BIOS UNLOCK (NLXB)"
echo "================================================"
echo " "

set -v PKGFS no
for %i run (0 5)
  if exist fs%i:\startup.nsh then
    if exist fs%i:\srep(019d).efi then
      set -v PKGFS fs%i
    endif
  endif
endfor

if exist %PKGFS%:\startup.nsh then
  goto PKGOK
endif

echo "ERROR: package not found (fs0..fs5)."
echo "Unpack the archive to the USB-stick ROOT and reboot."
goto END

:PKGOK
set -v ESPFS no
for %j run (0 5)
  if exist fs%j:\srep(019d).efi then
    if exist fs%j:\Oniguruma.efi then
      if exist fs%j:\SREP_Config.cfg then
        if not exist fs%j:\startup.nsh then
          set -v ESPFS fs%j
        endif
      endif
    endif
  endif
endfor

echo "USB-stick: %PKGFS%, ESP/EFISYS: %ESPFS%"
echo "(rm errors just below are harmless)"
echo " "
bcfg driver rm 1
bcfg driver rm 0

if exist %ESPFS%:\SREP_Config.cfg then
  bcfg driver add 0 %ESPFS%:\Oniguruma.efi "oniguruma"
  bcfg driver add 1 %ESPFS%:\srep(019d).efi "srep(019d)"
  goto SHOWNVRAM
endif
bcfg driver add 0 %PKGFS%:\Oniguruma.efi "oniguruma"
bcfg driver add 1 %PKGFS%:\srep(019d).efi "srep(019d)"

echo " "
bcfg driver dump
echo " "
echo "USB-stick MODE: unlock only while the USB-stick is inserted."
goto MENU

:SHOWNVRAM
echo " "
bcfg driver dump
echo " "
echo "ESP MODE (%ESPFS%): unlock works without the USB-stick."

:MENU
echo "================================================"
echo " Commands (type and press Enter):"
echo " install_to_esp   copy unlock to internal ESP,"
echo "                  after that the USB-stick is NOT needed"
echo " backup_efi       BIOS dump to BACKUPS\ on the USB-stick"
echo " remove_srep      full rollback, BIOS fully stock"
echo " reset            reboot"
echo "================================================"

if not exist %PKGFS%:\BACKUPS\BIOS_efi_dump.bin then
  echo " "
  echo "BIOS backup not found on the USB-stick"
  echo "running automatic dump"
  echo " "
  backup_efi
endif
:END
