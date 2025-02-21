# **Overview**

**VirtualHostAdd** is a command-line tool designed to simplify the creation and configuration of virtual hosts on the Apache HTTP Server, for PHP and CGI-based applications. It automates the entire process, handling directory structure, Apache configuration, MPM and Apache modules handling, and file/directory permissions, reducing manual setup time and errors for developers and sysadmins.



## **Types of virtual hosts supported:**

1. **PHP-based virtual hosts:** configured to use `mod_php`, allowing seamless execution of PHP applications.
2. **CGI-based virtual hosts**: configured using the Apache `cgi` module, setting up a Python front controller by default that can be adapted to other scripting languages such as Perl, Ruby, or Bash, among others.



---

# **Features**

- 🔹 **Automatically generates the necessary Apache configuration files** based on the selected application type.
- 🔹 **Creates a structured and organised web directory** with a standardised setup.
- 🔹 **Ensures proper permissions** for web directories and files, avoiding common access issues.
- 🔹 **Simplifies SSL/TLS setup** by allowing easy certificate integration with Let’s Encrypt.
- 🔹 **Supports both PHP and CGI-based applications,** ensuring seamless integration and execution for web applications.
- 🔹 **Flexible CGI configuration**, making it easy to replace Python with any other scripting language.

---
