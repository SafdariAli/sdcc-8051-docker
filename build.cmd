
@echo off

set VERSION=4.6.2
set SNAPSHOT=20260715-16701

docker build ^
    -t safdariali/sdcc-8051:%VERSION% ^
    -t safdariali/sdcc-8051:%VERSION%-%SNAPSHOT% .

docker push safdariali/sdcc-8051:%VERSION%
docker push safdariali/sdcc-8051:%VERSION%-%SNAPSHOT%

docker run --rm safdariali/sdcc-8051:%VERSION%-%SNAPSHOT% sdcc --version
docker run --rm safdariali/sdcc-8051:%VERSION%-%SNAPSHOT% packihx
docker run --rm safdariali/sdcc-8051:%VERSION%-%SNAPSHOT% sdobjcopy --help | head -20

pause