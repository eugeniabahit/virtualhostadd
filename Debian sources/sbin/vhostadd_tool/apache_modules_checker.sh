#!/usr/bin/env bash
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

# Check whether the headers module is enabled on the Apache HTTP Server.
# If the module is not enabled, enable it using a2enmod.
function check_headers() {
    HEADERS=$(command apachectl -M | grep -i headers)

    if [[ -z "$HEADERS" ]]; then
        echo "Headers is not enabled and is required."
        a2enmod headers
        systemctl restart apache2
    fi
}


# Check whether the PHP module is already installed and enabled on the
# Apache HTTP Server.
# If PHP is not installed, install it using apt.
# If PHP is not enabled, enable it using a2enmod
function check_php_module() {
    PHP_PACKAGE=$(command dpkg -l | grep "^ii  php")
    PHP_MOD=$(command apachectl -M | grep -i php)

    if [[ -z "$PHP_PACKAGE" ]]; then
        echo "PHP is not installed and is required. Installing PHP..."
        apt install php
    fi

    if [[ -z "$PHP_MOD" ]]; then
        echo "PHP is not enabled and is required."
        check_worker
        check_event
        check_prefork
        a2enmod php*
        systemctl restart apache2
    fi
}


# Check whether MPM Event is enabled on the Apache HTTP Server.
# If the module is enabled, disable it using a2dismod.
function check_event() {
    MPM_EVENT=$(command apachectl -M | grep -i event)

    if [[ ! -z "$MPM_EVENT" ]]; then
        echo "MPM Event is enabled and will be disabled."
        a2dismod mpm_event
        systemctl restart apache2
    fi
}


# Check whether MPM Worker is enabled on the Apache HTTP Server.
# If the module is enabled, disable it using a2dismod.
function check_worker() {
    MPM_WORKER=$(command apachectl -M | grep -i worker)

    if [[ ! -z "$MPM_WORKER" ]]; then
        echo "MPM Worker is enabled and will be disabled."
        a2dismod mpm_worker
        systemctl restart apache2
    fi
}


# Check whether MPM Prefork is enabled on the Apache HTTP Server.
# If the module is not enabled, enable it using a2enmod.
function check_prefork() {
    MPM_PREFORK=$(command apachectl -M | grep -i prefork)

    if [[ -z "$MPM_PREFORK" ]]; then
        echo "MPM Prefork is not enabled and is required."
        a2enmod mpm_prefork
        systemctl restart apache2
    fi
}


# Check whether the cgid module is enabled on the Apache HTTP Server.
# If the module is enabled, disable it using a2dismod.
function check_cgid() {
    CGID=$(command apachectl -M | grep -i cgid)

    if [[ ! -z "$CGID" ]]; then
        echo "cgid module is enabled and will be disabled."
        a2dismod cgid
        systemctl restart apache2
    fi
}


# Check whether the cgi module is enabled on the Apache HTTP Server.
# If the module is not enabled, enable it using a2enmod.
function check_cgi() {
    CGI=$(command apachectl -M | grep -i cgi)

    if [[ -z "$CGI" ]]; then
        echo "CGI is not enabled and is required."
        a2enmod cgi
        systemctl restart apache2
    fi
}


# Check whether the rewrite module is enabled on the Apache HTTP Server.
# If the module is not enabled, enable it using a2enmod.
function check_rewrite() {
    REWRITE=$(command apachectl -M | grep -i rewrite)

    if [[ -z "$REWRITE" ]]; then
        echo "Rewrite is not enabled and is required."
        a2enmod rewrite
        systemctl restart apache2
    fi
}


# Enable and disable the required Apache modules as needed to configure a new
# virtual host.
function set_apache_modules_for_cgi() {
    check_event
    check_worker
    check_cgid

    check_prefork
    check_cgi
    check_rewrite
}
