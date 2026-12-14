{% if helpers.exists('OPNsense.rustpbx.general.enabled') and OPNsense.rustpbx.general.enabled == '1' %}
rustpbx_enable="YES"
{% else %}
rustpbx_enable="NO"
{% endif %}
{% if helpers.exists('OPNsense.rustpbx.general.console_admin_user') and OPNsense.rustpbx.general.console_admin_user != '' and helpers.exists('OPNsense.rustpbx.general.console_admin_password') and OPNsense.rustpbx.general.console_admin_password != '' %}
# console super user is created/updated by rustpbx on each start
rustpbx_flags="--super-username '{{ OPNsense.rustpbx.general.console_admin_user }}' --super-password '{{ OPNsense.rustpbx.general.console_admin_password }}'"
{% endif %}
