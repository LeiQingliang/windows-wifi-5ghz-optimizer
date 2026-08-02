@echo off
exit /b
:__WIFI5G_SAFE_PS_6D4C2A91__
[IO.File]::WriteAllText([IO.Path]::Combine([IO.Path]::GetTempPath(), 'wifi5g-runner-fixture.ok'), 'RUNNER_OK')
