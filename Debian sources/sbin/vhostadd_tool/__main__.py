#===============================================================================
#    VirtualHostAdd v2
#    Adding a Virtual Host to the Apache HTTP Server including the file
#    directory structure.

#    Developed by Eugenia Bahit <contact@eugeniabahit.co.uk>
#
#    Copyright © 2013-2025 Eugenia Bahit <contact@eugeniabahit.co.uk>
#    License: GNU GPL version 3  <http://gnu.org/licenses/gpl.html>.
#    This is free software: you are free to change and redistribute it.
#    There is NO WARRANTY, to the extent permitted by law.
#===============================================================================
from sys import path
path.append(__file__.replace('/__main__.py', ''))
from argparse import ArgumentParser

from funcs import create_vhost


argp = ArgumentParser(
    prog='vhostadd',
    description='Add a new VirtualHost to the Apache HTTP Server',
    epilog='(C) Copyright 2014-2025 Eugenia Bahit - GPL v3.0'
)

argp.add_argument('--version', '-v', action='version', version='%(prog)s 2.3.0-beta')

# ServerName argument
argp.add_argument(
        '-s', '--server-name',
        dest='host',
        type=str,
        required=True,
        default=None,
        help='Hostname (e.g.: eugeniabahit.co.uk)'
)

# Language argument
help_language = """Apache module to be used to process the web application.
“php” will use mod_php on mpm_prefork while “python” or “cgi” will use the “cgi”
module."""
argp.add_argument(
    '-l', '--language',
    dest='lang',
    choices=['php', 'python', 'cgi'],
    default='php',
    type=str,
    required=False,
    help=help_language
)

# TLS argument
argp.add_argument(
    '-tls',
    dest='tls',
    action='store_true',
    required=False,
    help="If present, install a TLS certificate signed by Let's Encrypt"
)


# HTTP/2 argument
argp.add_argument(
    '--h2',
    dest='h2',
    choices=['true', 'false'],
    default='true',
    type=str,
    required=False,
    help='Enable (true) or disable (false) HTTP/2 compatibility. Default: true.'
)

args = argp.parse_args()

apptype = 'py' if args.lang in ('python', 'cgi') else 'php'
create_vhost(args.host, apptype, args.tls)
