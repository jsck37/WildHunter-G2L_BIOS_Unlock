@echo -off
cls
echo "============================================"
echo " SREP INSTALLER to the ESP ROOT"
echo " After this the unlock works WITHOUT the USB-stick."
echo "============================================"
echo " "

set -v PKGFS no
for %i run (0 5)
  if exist fs%i:\install_to_esp.nsh then
    set -v PKGFS fs%i
  endif
endfor
if exist %PKGFS%:\install_to_esp.nsh then
  goto PKGOK
endif
echo "ERROR: run this script from the USB-stick package ROOT."
goto END

:PKGOK
set -v ESPFS no
for %j run (0 5)
  if exist fs%j:\EFI\Boot\bootx64.efi then
    if not exist fs%j:\install_to_esp.nsh then
      if not exist fs%j:\startup.nsh then
        set -v ESPFS fs%j
      endif
    endif
  endif
endfor
if exist %ESPFS%:\EFI\Boot\bootx64.efi then
  goto ESPOK
endif

echo "ESP NOT FOUND. Check 'map', then do it manually:"
echo "     cp fs0:\srep(019d).efi fs1:\"
echo "     cp fs0:\Oniguruma.efi fs1:\"
echo "     cp fs0:\SREP_Config.cfg fs1:\"
echo "     bcfg driver add 0 fs1:\Oniguruma.efi 'oniguruma'"
echo "     bcfg driver add 1 fs1:\srep(019d).efi 'srep(019d)'"
echo "     reset"
echo "(replace fs0: and fs1: with the USB-stick and ESP numbers)"
goto END

:ESPOK
echo "USB-stick: %PKGFS%, ESP/EFISYS: %ESPFS%"
echo "Copying the 3 mod files to the ESP ROOT..."
cp %PKGFS%:\srep(019d).efi %ESPFS%:\
cp %PKGFS%:\Oniguruma.efi %ESPFS%:\
cp %PKGFS%:\SREP_Config.cfg %ESPFS%:\
if not exist %ESPFS%:\srep(019d).efi then
  echo "COPY FAILED. NVRAM NOT touched."
  goto END
endif
if not exist %ESPFS%:\Oniguruma.efi then
  echo "COPY FAILED. NVRAM NOT touched."
  goto END
endif
if not exist %ESPFS%:\SREP_Config.cfg then
  echo "COPY FAILED. NVRAM NOT touched."
  goto END
endif
echo "All 3 files verified on the ESP ROOT."
if exist %ESPFS%:\EFI\SREP\srep(019d).efi then
  echo "Removing the obsolete \EFI\SREP copy..."
  rm %ESPFS%:\EFI\SREP\srep(019d).efi
  rm %ESPFS%:\EFI\SREP\Oniguruma.efi
  rm %ESPFS%:\EFI\SREP\SREP_Config.cfg
endif
if exist %ESPFS%:\EFI\SREP then
  rm %ESPFS%:\EFI\SREP
endif

echo "(rm errors just below are harmless)"
echo " "
bcfg driver rm 1
bcfg driver rm 0
bcfg driver add 0 %ESPFS%:\Oniguruma.efi "oniguruma"
bcfg driver add 1 %ESPFS%:\srep(019d).efi "srep(019d)"
echo " "
echo "NVRAM after:"
echo " "
bcfg driver dump
echo " "
echo "============================================"
echo " DONE!"
echo " Check: 00 oniguruma and 01 srep(019d) listed above,"
echo " DevPaths end with the file name, no USB."
echo " Pull the USB-stick and type:  reset"
echo "============================================"
:END
