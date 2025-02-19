#!/usr/bin/env python3
#===============================================================================
#    VirtualHostAdd v2.0
#    Adding a Virtual Host to the Apache HTTP Server including the file
#    directory structure.

#    Developed by Eugenia Bahit <contact@eugeniabahit.co.uk>
#
#    Copyright © 2013-2025 Eugenia Bahit <contact@eugeniabahit.co.uk>
#    License: GNU GPL version 3  <http://gnu.org/licenses/gpl.html>.
#    This is free software: you are free to change and redistribute it.
#    There is NO WARRANTY, to the extent permitted by law.
#===============================================================================

APACHE_PATH = "/etc/apache2/sites-available"
APACHE_RESTART_COMMAND = "systemctl restart apache2"
