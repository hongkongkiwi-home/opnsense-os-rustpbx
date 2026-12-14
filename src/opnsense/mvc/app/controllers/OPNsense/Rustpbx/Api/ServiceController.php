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

namespace OPNsense\Rustpbx\Api;

use OPNsense\Base\ApiControllerBase;
use OPNsense\Core\Backend;
use OPNsense\Rustpbx\General;

class ServiceController extends ApiControllerBase
{
    /**
     * start rustpbx service
     * @return array
     */
    public function startAction()
    {
        if ($this->request->isPost()) {
            $backend = new Backend();
            $response = $backend->configdRun("rustpbx start");
            return array("response" => $response);
        }
        return array("response" => array());
    }

    /**
     * stop rustpbx service
     * @return array
     */
    public function stopAction()
    {
        if ($this->request->isPost()) {
            $backend = new Backend();
            $response = $backend->configdRun("rustpbx stop");
            return array("response" => $response);
        }
        return array("response" => array());
    }

    /**
     * restart rustpbx service
     * @return array
     */
    public function restartAction()
    {
        if ($this->request->isPost()) {
            $backend = new Backend();
            $response = $backend->configdRun("rustpbx restart");
            return array("response" => $response);
        }
        return array("response" => array());
    }

    /**
     * retrieve status of rustpbx
     * @return array
     * @throws \Exception
     */
    public function statusAction()
    {
        $backend = new Backend();
        $mdlGeneral = new General();
        $response = $backend->configdRun("rustpbx status");

        if (strpos($response, "not running") > 0) {
            if ((string)$mdlGeneral->enabled == "1") {
                $status = "stopped";
            } else {
                $status = "disabled";
            }
        } elseif (strpos($response, "is running") > 0) {
            $status = "running";
        } elseif ((string)$mdlGeneral->enabled == "0") {
            $status = "disabled";
        } else {
            $status = "unknown";
        }

        // surface a missing binary explicitly instead of a generic failure
        if (!is_file("/usr/local/bin/rustpbx")) {
            $status = "binary-missing";
        }

        return array("status" => $status);
    }

    /**
     * reconfigure rustpbx, generate config and reload
     * @return array
     * @throws \Exception
     */
    public function reconfigureAction()
    {
        if ($this->request->isPost()) {
            $mdlGeneral = new General();
            $backend = new Backend();

            // stop the daemon while reconfiguring
            $this->stopAction();

            // generate config.toml and rc.conf.d from templates
            $backend->configdRun('template reload OPNsense/Rustpbx');

            // refuse to boot with a broken config; keep the service stopped
            // and report the validation output instead. A lingering socket
            // from the just-stopped daemon is not a config problem.
            $check = (string)$backend->configdRun('rustpbx configtest');
            if (strpos($check, 'Configuration is valid') === false &&
                strpos($check, 'validation failed') !== false &&
                strpos($check, 'in use') === false &&
                strpos($check, 'socket') === false &&
                strpos($check, 'bind') === false) {
                return array("status" => "config-invalid", "response" => $check);
            }

            // keep the plugin-generated firewall rules in sync
            if ((string)$mdlGeneral->manage_firewall == "1") {
                $backend->configdRun('rustpbx fw.sync');
            }

            // (re)start daemon when enabled
            if ((string)$mdlGeneral->enabled == "1") {
                $this->startAction();
            }

            return array("status" => "ok");
        }
        return array("status" => "failed");
    }

    /**
     * show last 200 lines of the rustpbx log
     * @return array
     */
    public function showlogAction()
    {
        $backend = new Backend();
        $response = $backend->configdRun("rustpbx log");
        return array("response" => $response);
    }

    /**
     * query active calls from the rustpbx AMI
     * @return array
     */
    public function showcallsAction()
    {
        $backend = new Backend();
        $response = $backend->configdRun("rustpbx calls");
        return array("response" => $response);
    }

    /**
     * report the installed rustpbx version
     * @return array
     */
    public function showversionAction()
    {
        $backend = new Backend();
        $response = $backend->configdRun("rustpbx version");
        return array("response" => $response);
    }
}
