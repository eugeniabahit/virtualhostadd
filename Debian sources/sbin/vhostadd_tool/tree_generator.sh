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


# Set the username of the owner for the root web directory.
function get_new_owner()  {
    read -p "Enter an existing username that will own the new directory: " owner

    if ! id "$owner" &> /dev/null; then
        echo "User not found. The owner will remain root." >&2
        read -p "Do you want to proceed? (y/n) " proceed
        if [[ "${proceed,,}" == "n" ]]; then get_new_owner; return; fi
        owner='root'
    fi
    echo $owner
}


# Set the root web directory
MAIN_FOLDER="/srv/websites"
echo "Please note that the main folder to host websites will be enabled in the
/etc/apache2/apache2.conf file. If you want to keep the default value, leave
this field blank."
read -p "Main folder to host websites (default: $MAIN_FOLDER): " preferred_folder

if [ "$preferred_folder" != "" ]; then
    MAIN_FOLDER="$preferred_folder"
fi
echo "The directory $MAIN_FOLDER will be created."


# Add the main folder directory to the apache2.conf
folder_enabled=$(grep -i "<Directory $MAIN_FOLDER" /etc/apache2/apache2.conf)
if [[ ! "$folder_enabled" ]]; then
    echo "
    <Directory $MAIN_FOLDER>
        Options -Indexes +FollowSymLinks
        AllowOverride None
        Require all granted
    </Directory>
    " >> /etc/apache2/apache2.conf
fi


# Set whether the root web directory should be converted into a Bazaar repository
read -p "Do you want to initialise a Bazaar repository on it? (y/n) " bazaar


# Check whether the owner of the root web directory should be changed
echo "Current directory owner is root."
read -p "Do you want to change the directory owner? (y/n) " change_owner

owner="root"
if [[ "${change_owner,,}" == "y" ]]; then
    owner=$(get_new_owner)
fi


# Create the full directory structure
mkdir -p $MAIN_FOLDER/$1/{application,logs,$2}
chown -R $owner:$owner $MAIN_FOLDER


# Determine whether the root web directory should be converted into a Bazaar
# repository. If so, check if it's already installed and install it if needed.
if [[ "${bazaar,,}" == "y" ]]; then
    if ! command -v bzr >/dev/null 2>&1; then
        echo "Bazaar (bzr) is not installed. Installing Bazaar..."
        apt install bzr -y
    fi
    bzr init-repo "$MAIN_FOLDER/$1"
    bzr init "$MAIN_FOLDER/$1/application"
fi


# Add the MAIN_FOLDER to a temporal file
echo "$MAIN_FOLDER" > /tmp/main_folder
