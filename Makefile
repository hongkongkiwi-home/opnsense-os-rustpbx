PLUGIN_NAME=		rustpbx
PLUGIN_VERSION=		0.3.0
PLUGIN_COMMENT=		RustPBX - lightweight SIP PBX and registrar written in Rust
PLUGIN_MAINTAINER=	hongkongkiwi

# The rustpbx binary itself is not yet a FreeBSD port. Install it to
# /usr/local/bin/rustpbx (see README.md); the plugin then manages
# configuration, service control and updates via the OPNsense GUI.
PLUGIN_TIER=		3
PLUGIN_WWW=		https://github.com/hongkongkiwi-selfhosted/opnsense-os-rustpbx
.include "../../Mk/plugins.mk"
