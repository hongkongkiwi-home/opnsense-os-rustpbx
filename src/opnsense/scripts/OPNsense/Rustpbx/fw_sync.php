#!/usr/local/bin/php
<?php

/*
 * Copyright (C) 2026 hongkongkiwi <andy@hongkongkiwi.com>
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are met:
 *
 * 1. Redistributions of source code must retain the above copyright notice,
 *    this list of conditions and the following disclaimer.
 *
 * 2. Redistributions in binary form must reproduce the above copyright
 *    notice, this list of conditions and the following disclaimer in the
 *    documentation and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED ``AS IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES,
 * INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY
 * AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
 * AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY,
 * OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 * POSSIBILITY OF SUCH DAMAGE.
 */

// Legacy console script: manage the plugin-generated firewall rules in
// config.xml. Rules are tagged with a "os-rustpbx: " description prefix so
// they stay visible and editable in Firewall -> Rules, and stale entries are
// pruned on every sync.

require_once('config.inc');

global $config;

$general = isset($config['OPNsense']['rustpbx']['general'])
    ? $config['OPNsense']['rustpbx']['general']
    : array();

$prefix = 'os-rustpbx: ';
$manage = isset($general['manage_firewall']) && (string)$general['manage_firewall'] === '1';
$interface = !empty($general['fw_interface']) ? (string)$general['fw_interface'] : 'lan';

// desired rules: [protocol, port-or-range, description]
$wanted = array();
$transports = array(
    'udp_port' => array('udp', 'SIP UDP'),
    'tcp_port' => array('tcp', 'SIP TCP'),
    'tls_port' => array('tcp', 'SIP TLS'),
    'ws_port'  => array('tcp', 'WebRTC WebSocket'),
);
foreach ($transports as $field => $meta) {
    if (!empty($general[$field]) && (string)$general[$field] !== '0') {
        $wanted[] = array($meta[0], (string)$general[$field], $prefix . $meta[1]);
    }
}
$media_ranges = array(
    array('rtp_start_port', 'rtp_end_port', 'SIP RTP media'),
    array('webrtc_start_port', 'webrtc_end_port', 'WebRTC media'),
);
foreach ($media_ranges as $range) {
    if (!empty($general[$range[0]]) && !empty($general[$range[1]])) {
        $wanted[] = array(
            'udp',
            $general[$range[0]] . '-' . $general[$range[1]],
            $prefix . $range[2],
        );
    }
}

if (!isset($config['firewall']['rule']) || !is_array($config['firewall']['rule'])) {
    $config['firewall']['rule'] = array();
}

// drop every previously synced rule
$kept = array();
foreach ($config['firewall']['rule'] as $rule) {
    if (empty($rule['descr']) || strpos((string)$rule['descr'], $prefix) !== 0) {
        $kept[] = $rule;
    }
}
$config['firewall']['rule'] = $kept;

// re-add the current set when management is enabled
if ($manage) {
    foreach ($wanted as $w) {
        $config['firewall']['rule'][] = array(
            'type' => 'pass',
            'interface' => $interface,
            'ipprotocol' => 'inet',
            'protocol' => $w[0],
            'source' => array('any' => '1'),
            'destination' => array('any' => '1', 'port' => $w[1]),
            'descr' => $w[2],
        );
    }
}

write_config('os-rustpbx firewall rule sync');
exec('/usr/local/bin/configctl filter reload', $out, $rc);
echo "os-rustpbx firewall rules synced (" . count($wanted) . " active), filter reload rc=$rc\n";
