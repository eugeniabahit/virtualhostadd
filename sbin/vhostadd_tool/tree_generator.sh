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

main_folder="/srv/websites/$1"
echo "Please note that the main folder should be enabled in the
/etc/apache2/apache2.conf file"
read -p "Main folder to host websites (Default: /srv/websites): " preferred_folder

if [ "$preferred_folder" != "" ]; then
    main_folder="$preferred_folder/$1"
fi
echo "The directory $main_folder will be created."
read -p "Do you want to initialise a Bazaar repository on it? (y/n) " bazaar

echo "Current directory owner is root."
read -p "Do you want to change the directory owner? (y/n) " change_owner

owner="root"
if [[ "${change_owner,,}" == "y" ]]; then
    owner=$(get_new_owner)
fi

mkdir -p $main_folder/{application,logs,$2}
chown -R $owner:$owner $main_folder

if [[ "${bazaar,,}" == "y" ]]; then
    if ! command -v bzr >/dev/null 2>&1; then
        echo "Bazaar (bzr) is not installed. Installing Bazaar..."
        apt install bzr -y
    fi
    bzr init-repo "$main_folder/"
    bzr init "$main_folder/application"
fi
