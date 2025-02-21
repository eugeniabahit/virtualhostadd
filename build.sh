#!/usr/bin/env bash
gzip -c vhostadd.8 > Debian\ sources/usr/share/man/man8/vhostadd.8.gz
rm *.deb
VERSION_NUMBER=$(head -2 Debian\ sources/DEBIAN/control | grep -i 'version' | awk -F': ' '{print $2}')
fakeroot dpkg -b Debian\ sources/ vhostadd_${VERSION_NUMBER}_all.deb
