# Recovery Guide

## Normal restore

1. Keep `WiFi_5GHz_Emergency_Restore.bat` beside the unchanged `WiFi_5GHz_OneClick_Optimizer.bat` from the same Release.
2. Double-click the emergency restore file and approve UAC.
3. Wait for the result dialog. The WiFi adapter may briefly disconnect while original values are restored and verified.

The restore file is bound to the exact SHA-256 of its paired optimizer. A renamed, edited, missing or different-version optimizer causes a safe refusal before administrator payload execution.

## Interrupted operation

If the computer loses power or the process closes mid-operation, run the same Release again. Pending transactions are resolved before any new optimization. If the dialog asks for another recovery attempt, restart Windows and run the emergency restore again.

Do not delete `%ProgramData%\WiFi5GOptimizerSafeV41` while a transaction is pending. Do not replace the scripts with another version until recovery has completed.

## Third-party changes

Recovery refuses to overwrite a setting that no longer equals either the recorded old value or this transaction's new value. This protects a later manual or vendor-tool change; it may require the user to inspect that setting manually.

## No recovery record

The emergency script reports “no recovery record” and makes no device change when there was no successful change to restore or the previous recovery record was already consumed.
