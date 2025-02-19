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
from os import system

from settings import APACHE_PATH, APACHE_RESTART_COMMAND


def _set_folder_tree(p, apptype):
    extra = "public" if apptype == 'py' else ""
    command = f"/bin/bash {_get_origen()}/tree_generator.sh {p} {extra}"
    system(command)
    _create_ini_file(p, apptype)
    print("File directory structure:")
    system(f"tree /srv/websites/{p}/")
    system(f"chmod -R 755 /srv/websites/{p}/")
    print("·" * 60)


def _create_ini_file(p, apptype):
    tmpl = 'controller.py' if apptype == 'py' else 'index.php'
    origen = _get_origen()
    target = f"/srv/websites/{p}/application/"
    command = f"cp {origen}/templates/{tmpl} {target}"
    system(command)


def _render_vhost(p, apptype='py'):
    origen = _get_origen()
    folder = f"{origen}/templates"
    file = f"{folder}/vhost_{apptype}"
    with open(file, 'r') as base:
        return base.read().replace('SERVERNAME', p)


def _get_origen():
    dirs = __file__.split('/')
    return "/".join(dirs[0:len(dirs)-1])


def _install_tls(host):
    command = f"/bin/bash {_get_origen()}/tls_install.sh {host}"
    system(command)


def create_vhost(p, apptype='py', tls=False):
    _set_folder_tree(p, apptype)
    content = _render_vhost(p, apptype)

    file = f"{p}.conf"
    vhost_file = f"{APACHE_PATH}/{file}"
    with open(vhost_file, 'w') as newvhost:
        newvhost.write(content)

    print("Enabling the new VirtualHost:")
    command = f"a2ensite {file}; {APACHE_RESTART_COMMAND}"
    system(command)

    if tls: _install_tls(p)
