@echo -off
cls
echo "============================================================"
echo " SREP UNLOCK FULL ROLLBACK"
echo "============================================================"
echo " "
echo "Current driver entries in NVRAM:"
echo " "
bcfg driver dump
echo " "

echo "STEP 1: remove ALL mod entries from NVRAM. The mod installs"
echo "TWO of them: 'oniguruma' and 'srep(019d)'."
echo "Remove from the HIGHEST index first (indices shift after"
echo "each rm). For example, if the list shows 00 oniguruma and"
echo "01 srep(019d), type:"
echo "     bcfg driver rm 1"
echo "     bcfg driver rm 0"
echo "(if an entry is missing, its rm just errors harmlessly)"
echo " "
echo "STEP 2: scanning all filesystems for SREP files to delete..."
echo " "

for %i run (0 5)
  if exist fs%i:\EFI\SREP\srep(019d).efi then
    echo "Found SREP on fs%i:, deleting fs%i:\EFI\SREP ..."
    rm fs%i:\EFI\SREP\srep(019d).efi
    rm fs%i:\EFI\SREP\Oniguruma.efi
    rm fs%i:\EFI\SREP\SREP_Config.cfg
    echo "Deleted."
  endif
  if exist fs%i:\EFI\SREP then
    rm fs%i:\EFI\SREP
  endif
  if exist fs%i:\SREP_Config.cfg then
    if not exist fs%i:\startup.nsh then
      echo "Found mod files in ROOT of fs%i:, deleting ..."
      rm fs%i:\srep(019d).efi
      rm fs%i:\Oniguruma.efi
      rm fs%i:\SREP_Config.cfg
      echo "Deleted."
    endif
  endif
endfor

echo " "
echo "After removing the NVRAM entry the BIOS is fully stock again."
echo "(The unlock was never flashed to the BIOS chip: the driver"
echo " only patched modules in RAM at each boot.)"
echo " "
echo "Reboot now:   reset"
