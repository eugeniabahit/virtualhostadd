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
    if [[ -z "$PHP_PACKAGE" ]]; then
        echo "PHP is not installed and is required. Installing PHP..."
        apt install php
    fi

    PHP_MOD=$(command apachectl -M | grep -i php)
    if [[ ! -z "$PHP_MOD" ]]; then
        PHP_VERSION=$(command php -v | head -c7 | tail -c3)
        echo "mod_php is enabled and is not required."
        a2dismod php$PHP_VERSION
    fi

    check_worker
    check_prefork
    check_event
    check_fcgi $PHP_VERSION
}


# Check whether FastCGI is disabled on the Apache HTTP Server.
# If FastCGI modules are disabled, enable them using a2enmod
function check_fcgi() {
    PHP_VERSION=$1
    PHP_FPM=$(command apachectl -M | grep -i fcgid)
    if [[ -z "$PHP_FPM" ]]; then
        apt install php-fpm
        apt install libapache2-mod-fcgid
        a2enmod fcgid
        a2enconf php$PHP_VERSION-fpm
    fi

    check_proxy_fcgi
    systemctl restart apache2
}


# Check whether FastCGI proxy is disabled on the Apache HTTP Server.
# If the module is disabled, enable it using a2enmod
function check_proxy_fcgi() {
    PROXY=$(command apachectl -M | grep -i proxy_fcgi)
    if [[ -z "$PROXY" ]]; then
        a2enmod proxy_fcgi
    fi
}


# Check whether HTTP2 is disabled on the Apache HTTP Server.
# If the module is disabled, enable it using a2enmod
function check_http2() {
    HTTP2=$(command apachectl -M | grep -i http2)

    if [[ -z "$HTTP2" ]]; then
        echo "HTTP/2 is not enabled and is required."
        a2enmod http2
        systemctl restart apache2
    fi

    check_protocols
}


# Check whether the Protocols directive is in apache2.conf
# If the directive is not present, add it at the end of the file
function check_protocols() {
    H2=$(command grep -e "^Protocols h2 h2c http\/1.1" /etc/apache2/apache2.conf)

    if [[ ! -z "$H2" ]]; then
        sed -i '/^Protocols/d' /etc/apache2/apache2.conf
        echo "Protocols h2 h2c http/1.1" >> /etc/apache2/apache2.conf
        systemctl restart apache2
    fi
}


# Check whether MPM Event is disabled on the Apache HTTP Server.
# If the module is disabled, enable it using a2enmod
function check_event() {
    MPM_EVENT=$(command apachectl -M | grep -i event)

    if [[ -z "$MPM_EVENT" ]]; then
        echo "MPM Event is not enabled and is required."
        a2enmod mpm_event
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


# Check whether MPM Prefork is disabled on the Apache HTTP Server.
# If the module is enabled, disabled it using a2dismod
function check_prefork() {
    MPM_PREFORK=$(command apachectl -M | grep -i prefork)

    if [[ ! -z "$MPM_PREFORK" ]]; then
        echo "MPM Prefork is enabled and will be disabled."
        a2dismod mpm_prefork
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
    check_prefork
    check_worker
    check_cgid

    check_event
    check_cgi
    check_rewrite
}
