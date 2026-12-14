{% if helpers.exists('OPNsense.rustpbx.general.enabled') and OPNsense.rustpbx.general.enabled == '1' %}
rustpbx_enable="YES"
{% else %}
rustpbx_enable="NO"
{% endif %}
