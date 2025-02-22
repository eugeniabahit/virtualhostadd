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
from os import environ, system
from subprocess import Popen, PIPE


from settings import APACHE_PATH, APACHE_RESTART_COMMAND

def _set_permissions(path):
    """Set file and folder permissions.

    Sets folder permissions recursively to 755.
    If the language parameter is set to ‘php’ when calling the ‘vhostadd’
    command, the permissions of the index.php file are set to 644.
    If the language parameter is set to ‘python’ or ‘cgi’, the permissions of
    the Python front controller are set to 755, allowing the controller.py to be
    executed as a CGI script.

    Keyword arguments:
        path -- (string) the directory name for the new host.

    Returns:
        None
    """
    path = f"{environ['MAIN_FOLDER']}/{path}/"
    system(f"find {path} -type d -exec chmod 755 {{}} +")
    system(f"find {path} -type f -name \"controller.py\" -exec chmod 755 {{}} +")
    system(f"find {path} -type f -name \"index.php\" -exec chmod 644 {{}} +")


def _set_folder_tree(path, apptype):
    """Create the folder structure for the new host.

    Rely on tree_generator.sh to create the entire folder structure, and call
    _create_ini_file() to create an index.php file (if the language has been set
    to ‘php’) or a controller.py when the language has been set to ‘python’ or
    ‘cgi’.

    Finally, call _set_permissions() to ensure proper permissions for web
    directories and files.

    Keyword arguments:

        path    -- (string) the directory name for the new host.

        apptype -- (string) either 'py' or 'php'.
                   Use 'py' if you want to create a CGI application in Python.
                   Use 'php' for a traditional web application in PHP.

    Returns:
        None
    """
    extra = "public" if apptype == 'py' else ""

    command = f"/bin/bash {_get_origin()}/tree_generator.sh {path} {extra}"
    system(command)
    with open("/tmp/main_folder", "r") as pointer:
        environ['MAIN_FOLDER'] = pointer.readline().replace('\n', '')

    _create_ini_file(path, apptype)
    _set_permissions(path)

    print("·" * 60)
    print("File directory structure:")
    system(f"tree {environ['MAIN_FOLDER']}/{path}/")
    print("·" * 60)


def _create_ini_file(path, apptype):
    """Create the main file for the document root directory.

    If the language has been set to ‘python’ or ‘cgi’, create a controller.py
    file. If the language has been set to ‘php’ create an index.php file.

    Keyword arguments:

        path    -- (string) the directory name for the new host.

        apptype -- (string) either 'py' or 'php'.
                   Use 'py' if you want to create a CGI application in Python.
                   Use 'php' for a traditional web application in PHP.

    Returns:
        None
    """
    tmpl = 'controller.py' if apptype == 'py' else 'index.php'
    origin = _get_origin()
    target = f"{environ['MAIN_FOLDER']}/{path}/application/"
    command = f"cp {origin}/templates/{tmpl} {target}"
    system(command)


def _render_vhost(host, apptype='py'):
    """Create the virtual host file.

    If ‘apptype’ is ‘py’, the virtual host file sets a CGI handler for the
    website. If the value is ‘php’, the virtual host file sets the PHP module as
    the handler.

    Keyword arguments:

        host    -- (string) the new hostname.

        apptype -- (string) either 'py' or 'php'.
                   Use 'py' if you want to create a CGI application in Python.
                   Use 'php' for a traditional web application in PHP.

    Returns:
        None
    """
    origin = _get_origin()
    folder = f"{origin}/templates"
    vhost_file = f"{folder}/vhost_{apptype}"
    with open(vhost_file, 'r') as base:
        return base.read().replace('SERVERNAME', host).replace('MAIN_FOLDER',
            environ['MAIN_FOLDER'])


def _get_origin():
    """Get the current path.

    Keyword arguments:
        None

    Returns:
        origin
    """
    dirs = __file__.split('/')
    origin = "/".join(dirs[0:len(dirs)-1])
    return origin


def _install_tls(host):
    """Install a TLS certificate signed by Let's Encrypt.

    Install a TLS certificate on the given host by calling VirtualHostAdd’s TLS
    installer.

    Keyword arguments:
        host -- (string) the hostname where the certificate must be installed.

    Returns:
        None
    """
    command = f"/bin/bash {_get_origin()}/tls_installer.sh {host}"
    system(command)


def create_vhost(host, apptype='py', tls=False):
    """Create and configure a new virtual host.

    Set up a new virtual host for the specific apptype and create the directory
    structure, installing a TLS certificate signed by Let’s Encrypt when the tls
    parameter is True.

    Keyword arguments:

        host    -- (string) the new hostname.

        apptype -- (string) either 'py' or 'php'.
                   Use 'py' if you want to create a CGI application in Python.
                   Use 'php' for a traditional web application in PHP.
                   Default: 'py'

        tls    -- (bool) Use True to install a TLS certificate in 'host'.
                  Default: False.

    Returns:
        None
    """
    _set_folder_tree(host, apptype)
    content = _render_vhost(host, apptype)

    vhost_file = f"{host}.conf"
    vhost_file_path = f"{APACHE_PATH}/{vhost_file}"
    with open(vhost_file_path, 'w') as newvhost:
        newvhost.write(content)

    print("Enabling the new VirtualHost:")
    command = f"a2ensite {vhost_file} && {APACHE_RESTART_COMMAND}"
    system(command)

    if tls: _install_tls(host)
