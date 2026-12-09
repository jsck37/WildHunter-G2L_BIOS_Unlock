@echo -off
echo ============================================================
echo  BIOS BACKUP from the EFI Shell terminal (USB)
echo ============================================================
echo " "
echo "Read-only operation: nothing is flashed, nothing is changed."
echo " "

set -v USBFS no
set -v FPTCMD no
set -v FPTSUB no
for %i run (0 5)
  if exist fs%i:\Tools\FPTW64\Fpt.efi then
    set -v USBFS fs%i
    set -v FPTCMD fs%i:\Tools\FPTW64\Fpt.efi
    set -v FPTSUB \Tools\FPTW64
  endif
  if exist fs%i:\Fpt.efi then
    set -v USBFS fs%i
    set -v FPTCMD fs%i:\Fpt.efi
    set -v FPTSUB \
  endif
endfor
if exist %FPTCMD% then
  goto FOUND
endif

echo "Fpt.efi NOT FOUND on this USB-stick."
echo "The package must have Tools\FPTW64\Fpt.efi"
echo "Unpack the archive to the USB-stick ROOT and retry,"
echo "or do the one-time backup from Windows: MAKE_BACKUP.bat"
goto END

:FOUND
mkdir %USBFS%:\BACKUPS
if exist %USBFS%:\BACKUPS\BIOS_efi_dump.bin then
  echo "%USBFS%:\BACKUPS\BIOS_efi_dump.bin already exists."
  echo "Backup is made ONCE: rename/delete the old file first."
  goto END
endif

%USBFS%:
cd %FPTSUB%
echo "Dumping SPI flash to BACKUPS on this USB-stick ..."
echo " "
%FPTCMD% -D %USBFS%:\BACKUPS\BIOS_efi_dump.bin
if exist %USBFS%:\BACKUPS\BIOS_efi_dump.bin then
  echo " "
  echo "============================================================"
  echo " DONE: %USBFS%:\BACKUPS\BIOS_efi_dump.bin"
  echo " Copy it to a safe place. This backup is made once."
  echo " Restore from Windows: rescue\RESTORE_BIOS.bat"
  echo " Restore from UEFI: %FPTCMD% -F %USBFS%:\BACKUPS\BIOS_efi_dump.bin"
  echo " "
  echo " Reboot now:   reset"
  echo "============================================================"
else
  echo " "
  echo "DUMP FAILED (Fpt.efi too old for this platform, no access)."
  echo "Use MAKE_BACKUP.bat from Windows instead."
endif
:END
