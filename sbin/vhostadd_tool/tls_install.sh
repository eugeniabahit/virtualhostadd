#!/usr/bin/env bash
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
host=$1

if ! [ -d "/opt/certbot/bin/certbot" ]; then
    echo "It looks like Certbot is not installed and is required."
    echo "Installing and configuring Certbot for Apache..."
    # Installing Certbot dependencies
    apt update
    apt install python3-venv libaugeas0 python3-pip

    # Removing previous versions
    apt remove certbot --purge

    # Setting up a virtual environment
    python3 -m venv /opt/certbot/
    /opt/certbot/bin/pip install --upgrade pip

    # Installing certbot
    /opt/certbot/bin/pip install certbot certbot-apache
    ln -s /opt/certbot/bin/certbot /usr/bin/certbot

    # Configuring automatic renewal
    echo "0 0,12 * * * root /opt/certbot/bin/python -c 'import random; import time; time.sleep(random.random() * 3600)' && certbot renew -q" | tee -a /etc/crontab > /dev/null

    echo "Done. Certbot has been installed."
fi

# Installing TLS Certificate
/opt/certbot/bin/pip install --upgrade certbot certbot-apache
certbot --apache -d $host
