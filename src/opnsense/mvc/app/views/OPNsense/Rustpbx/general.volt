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
                        alert('{{ lang._('Configuration invalid, service left stopped:') }}\n' + (data['response'] || ''));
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
                $("#callscmd").text(data['response']);
            });
        });
    });
</script>
