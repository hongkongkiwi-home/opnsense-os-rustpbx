PLUGIN_NAME=		rustpbx
PLUGIN_VERSION=		0.2.0
PLUGIN_COMMENT=		RustPBX - lightweight SIP PBX and registrar written in Rust
PLUGIN_MAINTAINER=	hongkongkiwi

# The rustpbx binary itself is not yet a FreeBSD port. Install it to
# /usr/local/bin/rustpbx (see README.md); the plugin then manages
# configuration, service control and updates via the OPNsense GUI.

.include "../../Mk/plugins.mk"
