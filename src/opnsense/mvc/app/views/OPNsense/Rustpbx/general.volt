{#
 # OPNsense® is Copyright © 2026 by Deciso B.V.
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
            </div>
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

        // save settings and reconfigure the service
        $('#applyAct').click(function() {
            saveFormToEndpoint(url="/api/rustpbx/general/set", formid='frm_general_settings',callback_ok=function(){
                ajaxCall(url="/api/rustpbx/service/reconfigure", sendData={}, callback=function(data,status) {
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
    });
</script>
