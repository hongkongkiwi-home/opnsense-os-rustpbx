{#
 # Copyright (C) 2026 hongkongkiwi <andy@hongkongkiwi.com>
 # All rights reserved.
 #
 # Redistribution and use in source and binary forms, with or without modification,
 # are permitted provided that the following conditions are met:
 #
 # 1.  Redistributions of source code must retain the above copyright notice,
 #     this list of conditions and the following disclaimer.
 #
 # 2.  Redistributions in binary form must reproduce the above copyright notice,
 #     this list of conditions and the following disclaimer in the documentation
 #     and/or other materials provided with the distribution.
 #
 # THIS SOFTWARE IS PROVIDED "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES,
 # INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY
 # AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
 # AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY,
 # OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 # SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 # INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 # CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 # ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 # POSSIBILITY OF SUCH DAMAGE.
 #}

<div class="alert alert-danger hidden" id="warnBanner" role="alert"></div>

<div class="alert alert-info hidden" id="connInfo" role="alert" style="margin-bottom: 10px;">
    <strong>{{ lang._('Connect a client') }}</strong>
    <span id="connSip" style="margin-left: 8px;"></span>
    <span style="margin-left: 8px;">{{ lang._('Console:') }} <code id="connConsole"></code></span>
    <span class="help-block" style="margin-bottom: 0;">{{ lang._('Use these details in Linphone or any SIP client (username/password from the Extensions tab).') }}</span>
</div>

<ul class="nav nav-tabs" data-tabs="tabs" id="maintabs">
    <li class="active"><a data-toggle="tab" href="#general">{{ lang._('General') }}</a></li>
    <li><a data-toggle="tab" href="#extensions">{{ lang._('Extensions') }}</a></li>
    <li><a data-toggle="tab" href="#trunks">{{ lang._('Trunks') }}</a></li>
    <li><a data-toggle="tab" href="#routes">{{ lang._('Routes') }}</a></li>
    <li><a data-toggle="tab" href="#calls">{{ lang._('Active calls') }}</a></li>
    <li><a data-toggle="tab" href="#logs">{{ lang._('Log') }}</a></li>
</ul>

<div class="tab-content content-box tab-content">
    <div id="general" class="tab-pane fade in active">
        <div class="content-box" style="padding-bottom: 1.5em;">
            {{ partial("layout_partials/base_form",['fields':generalForm,'id':'frm_general_settings'])}}
            <div class="col-md-12">
                <hr />
                <button class="btn btn-primary" id="applyAct" type="button"><b>{{ lang._('Apply') }}</b><i id="applyAct_progress"></i></button>
                <button class="btn btn-default" id="startAct" type="button"><b><i class="fa fa-play fa-fw"></i> {{ lang._('Start') }}</b></button>
                <button class="btn btn-default" id="stopAct" type="button"><b><i class="fa fa-stop fa-fw"></i> {{ lang._('Stop') }}</b></button>
                <button class="btn btn-default" id="restartAct" type="button"><b><i class="fa fa-refresh fa-fw"></i> {{ lang._('Restart') }}</b></button>
                <span class="label label-default pull-right" id="statusLabel" style="margin-top: 6px;">{{ lang._('Unknown') }}</span>
                <span class="pull-right" id="versionLabel" style="margin-right: 12px; margin-top: 8px; color: #777;"></span>
            </div>
        </div>
    </div>

    <div id="extensions" class="tab-pane fade in">
        <div class="col-md-12">
            <table id="grid-extensions" class="table table-condensed" data-editDialog="dialogEditExtension">
                <thead>
                    <tr>
                        <th data-column-id="enabled" data-formatter="rowtoggle" data-sortable="false">{{ lang._('Enabled') }}</th>
                        <th data-column-id="username" data-type="string">{{ lang._('Username') }}</th>
                        <th data-column-id="display_name" data-type="string">{{ lang._('Display name') }}</th>
                        <th data-column-id="uuid" data-type="string" data-identifier="true" data-visible="false">{{ lang._('ID') }}</th>
                        <th data-column-id="commands" data-formatter="commands" data-sortable="false">{{ lang._('Commands') }}</th>
                    </tr>
                </thead>
                <tbody></tbody>
            </table>
            <div class="col-md-12">
                <hr />
                {{ lang._('After adding or changing extensions, press Apply on the General tab to reload the service.') }}
            </div>
        </div>
    </div>

    <div id="trunks" class="tab-pane fade in">
        <div class="col-md-12">
            <table id="grid-trunks" class="table table-condensed" data-editDialog="dialogEditTrunk">
                <thead>
                    <tr>
                        <th data-column-id="enabled" data-formatter="rowtoggle" data-sortable="false">{{ lang._('Enabled') }}</th>
                        <th data-column-id="name" data-type="string">{{ lang._('Name') }}</th>
                        <th data-column-id="dest" data-type="string">{{ lang._('Destination') }}</th>
                        <th data-column-id="direction" data-type="string">{{ lang._('Direction') }}</th>
                        <th data-column-id="uuid" data-type="string" data-identifier="true" data-visible="false">{{ lang._('ID') }}</th>
                        <th data-column-id="commands" data-formatter="commands" data-sortable="false">{{ lang._('Commands') }}</th>
                    </tr>
                </thead>
                <tbody></tbody>
            </table>
            <div class="col-md-12">
                <hr />
                {{ lang._('After adding or changing trunks, press Apply on the General tab to reload the service.') }}
            </div>
        </div>
    </div>

    <div id="routes" class="tab-pane fade in">
        <div class="col-md-12">
            <table id="grid-routes" class="table table-condensed" data-editDialog="dialogEditRoute">
                <thead>
                    <tr>
                        <th data-column-id="enabled" data-formatter="rowtoggle" data-sortable="false">{{ lang._('Enabled') }}</th>
                        <th data-column-id="name" data-type="string">{{ lang._('Name') }}</th>
                        <th data-column-id="priority" data-type="number">{{ lang._('Priority') }}</th>
                        <th data-column-id="match_pattern" data-type="string">{{ lang._('Match') }}</th>
                        <th data-column-id="dest_trunk" data-type="string">{{ lang._('Trunk') }}</th>
                        <th data-column-id="uuid" data-type="string" data-identifier="true" data-visible="false">{{ lang._('ID') }}</th>
                        <th data-column-id="commands" data-formatter="commands" data-sortable="false">{{ lang._('Commands') }}</th>
                    </tr>
                </thead>
                <tbody></tbody>
            </table>
            <div class="col-md-12">
                <hr />
                {{ lang._('Routes forward calls matching the pattern to a trunk. Lower priority numbers match first. Press Apply on the General tab to reload the service.') }}
            </div>
        </div>
    </div>

    <div id="calls" class="tab-pane fade in">
        <div class="col-md-12">
            <button class="btn btn-default" id="refreshCallsAct" type="button"><b><i class="fa fa-refresh fa-fw"></i> {{ lang._('Refresh calls') }}</b></button>
            <hr />
            <pre id="callscmd"></pre>
        </div>
    </div>

    <div id="logs" class="tab-pane fade in">
        <div class="col-md-12">
            <button class="btn btn-default" id="refreshLogAct" type="button"><b><i class="fa fa-refresh fa-fw"></i> {{ lang._('Refresh log') }}</b></button>
            <hr />
            <pre id="logcmd"></pre>
        </div>
    </div>
</div>

{{ partial("layout_partials/base_dialog",['fields':formDialogEditExtension,'id':'dialogEditExtension','label':lang._('Edit Extension')])}}
{{ partial("layout_partials/base_dialog",['fields':formDialogEditTrunk,'id':'dialogEditTrunk','label':lang._('Edit Trunk')])}}
{{ partial("layout_partials/base_dialog",['fields':formDialogEditRoute,'id':'dialogEditRoute','label':lang._('Edit Route')])}}

<script>
    'use strict';

    function updateRustpbxStatusUI(status)
    {
        $('#statusLabel').removeClass('label-success label-danger label-default');
        if (status === 'running') {
            $('#statusLabel').addClass('label-success').text('{{ lang._('Running') }}');
        } else if (status === 'stopped') {
            $('#statusLabel').addClass('label-danger').text('{{ lang._('Stopped') }}');
        } else if (status === 'disabled') {
            $('#statusLabel').addClass('label-default').text('{{ lang._('Disabled') }}');
        } else if (status === 'binary-missing') {
            $('#statusLabel').addClass('label-danger').text('{{ lang._('No rustpbx binary') }}');
        } else {
            $('#statusLabel').text('{{ lang._('Unknown') }}');
        }

        // prominent banner for states that need action
        if (status === 'binary-missing') {
            $('#warnBanner').removeClass('hidden').html(
                '{{ lang._('The rustpbx binary is not installed. Download it with:') }} <code>fetch -o - https://raw.githubusercontent.com/hongkongkiwi-selfhosted/opnsense-os-rustpbx/main/install-binary.sh | sh -</code>'
            );
        } else {
            $('#warnBanner').addClass('hidden');
        }
    }

    function showRustpbxWarning(message)
    {
        $('#warnBanner').removeClass('hidden').html('<strong>{{ lang._('Configuration invalid, service left stopped:') }}</strong><pre style="margin-top: 8px;">' + $('<div>').text(message).html() + '</pre>');
    }

    function updateConnInfo(data)
    {
        try {
            var g = data['frm_general_settings'].general;
            var host = '{{ hostname }}' || window.location.hostname;
            var transport = null;
            if (parseInt(g['udp-port'], 10) > 0) {
                transport = 'UDP :' + g['udp-port'];
            } else if (parseInt(g['tcp-port'], 10) > 0) {
                transport = 'TCP :' + g['tcp-port'];
            } else if (parseInt(g['tls-port'], 10) > 0) {
                transport = 'TLS :' + g['tls-port'];
            } else if (parseInt(g['ws-port'], 10) > 0) {
                transport = 'WebSocket :' + g['ws-port'];
            }
            if (transport) {
                $('#connSip').html('{{ lang._('SIP server') }} <code>' + host + '</code> (' + transport + ')');
                $('#connConsole').html('<a href="http://' + host + ':' + (g['http-addr'] || '8080').split(':').pop() + '/console/">http://' + host + ':' + (g['http-addr'] || '8080').split(':').pop() + '/console/</a>');
                $('#connInfo').removeClass('hidden');
            }
        } catch (e) { /* form data not ready */ }
    }

    function renderCalls(text)
    {
        var el = $("#callscmd");
        try {
            var data = JSON.parse(text);
            var rows = Array.isArray(data) ? data : (data.calls || data.dialogs || []);
            if (rows.length && typeof rows[0] === 'object') {
                var cols = Object.keys(rows[0]);
                var html = '<table class="table table-condensed"><thead><tr>';
                cols.forEach(function(c){ html += '<th>' + c + '</th>'; });
                html += '</tr></thead><tbody>';
                rows.forEach(function(r) {
                    html += '<tr>' + cols.map(function(c) {
                        var v = (typeof r[c] === 'object') ? JSON.stringify(r[c]) : r[c];
                        return '<td>' + $('<div>').text(String(v)).html() + '</td>';
                    }).join('') + '</tr>';
                });
                html += '</tbody></table>';
                el.html(html);
                return;
            }
            el.html('<em>{{ lang._('No active calls') }}</em>');
            return;
        } catch (e) {
            el.text(text);
        }
    }

    function refreshRustpbxStatus()
    {
        ajaxCall(url="/api/rustpbx/service/status", sendData={}, callback=function(data,status) {
            updateRustpbxStatusUI(data['status']);
        });
    }

    $( document ).ready(function() {
        var data_get_map = {'frm_general_settings':"/api/rustpbx/general/get"};
        mapDataToFormUI(data_get_map).done(function(data){
            formatTokenizersUI();
            $('.selectpicker').selectpicker();
            updateConnInfo(data);
        });
        refreshRustpbxStatus();
        ajaxCall(url="/api/rustpbx/service/showversion", sendData={}, callback=function(data,status) {
            $("#versionLabel").text((data['response'] || '').trim());
        });

        $('#grid-extensions').UIBootgrid({
            search:'/api/rustpbx/extensions/search/',
            get:'/api/rustpbx/extensions/get/',
            set:'/api/rustpbx/extensions/set/',
            add:'/api/rustpbx/extensions/add/',
            del:'/api/rustpbx/extensions/del/',
            toggle:'/api/rustpbx/extensions/toggle/'
        });

        $('#grid-trunks').UIBootgrid({
            search:'/api/rustpbx/trunks/search/',
            get:'/api/rustpbx/trunks/get/',
            set:'/api/rustpbx/trunks/set/',
            add:'/api/rustpbx/trunks/add/',
            del:'/api/rustpbx/trunks/del/',
            toggle:'/api/rustpbx/trunks/toggle/'
        });

        $('#grid-routes').UIBootgrid({
            search:'/api/rustpbx/routes/search/',
            get:'/api/rustpbx/routes/get/',
            set:'/api/rustpbx/routes/set/',
            add:'/api/rustpbx/routes/add/',
            del:'/api/rustpbx/routes/del/',
            toggle:'/api/rustpbx/routes/toggle/'
        });

        // save settings and reconfigure the service
        $('#applyAct').click(function() {
            saveFormToEndpoint(url="/api/rustpbx/general/set", formid='frm_general_settings',callback_ok=function(){
                ajaxCall(url="/api/rustpbx/service/reconfigure", sendData={}, callback=function(data,status) {
                    if (data['status'] === 'config-invalid') {
                        showRustpbxWarning(data['response'] || '');
                    }
                    refreshRustpbxStatus();
                });
            });
        });

        $('#startAct').click(function() {
            ajaxCall(url="/api/rustpbx/service/start", sendData={}, callback=function(data,status) {
                refreshRustpbxStatus();
            });
        });

        $('#stopAct').click(function() {
            ajaxCall(url="/api/rustpbx/service/stop", sendData={}, callback=function(data,status) {
                refreshRustpbxStatus();
            });
        });

        $('#restartAct').click(function() {
            ajaxCall(url="/api/rustpbx/service/restart", sendData={}, callback=function(data,status) {
                refreshRustpbxStatus();
            });
        });

        $('#refreshLogAct').click(function() {
            ajaxCall(url="/api/rustpbx/service/showlog", sendData={}, callback=function(data,status) {
                $("#logcmd").text(data['response']);
            });
        });

        $('#refreshCallsAct').click(function() {
            ajaxCall(url="/api/rustpbx/service/showcalls", sendData={}, callback=function(data,status) {
                renderCalls(data['response'] || '');
            });
        });
    });
</script>
